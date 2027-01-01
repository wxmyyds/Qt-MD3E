#include "ProgressIndicatorBase.h"

#include "../WavyProgressIndicatorDefaults/WavyProgressIndicatorDefaults.h"
#include "Appearance.h"

#include <QAbstractAnimation>
#include <QAccessible>
#include <QQmlContext>
#include <QQmlProperty>
#include <QQuickWindow>

#include <cmath>

namespace md3e {
namespace {

class ProgressClock final : public QAbstractAnimation {
  public:
    explicit ProgressClock(ProgressIndicatorBase *item) : QAbstractAnimation(item), m_item(item) {}
    int duration() const override { return -1; }

  private:
    void updateCurrentTime(int now) override
    {
        const int delta = now - m_previous;
        m_previous = now;
        if (delta > 0)
            m_item->advance(delta);
    }

    ProgressIndicatorBase *const m_item;
    int m_previous = 0;
};

bool sameReal(qreal a, qreal b)
{
    return a == b || (qIsNaN(a) && qIsNaN(b));
}

} // namespace

ProgressIndicatorBase::ProgressIndicatorBase(Shape shape, Wave wave, QQuickItem *parent)
    : QQuickPaintedItem(parent), m_shape(shape), m_wave(wave),
      m_spec(Appearance::token("progressIndicator").value<QObject *>())
{
    setAntialiasing(true);
    resolveStyle();
    syncAmplitude(true);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ProgressIndicatorBase::resolveStyle);
    connect(this, &QQuickItem::visibleChanged, this, &ProgressIndicatorBase::updateAnimation);
    const auto watchWindow = [this](QQuickWindow *view) {
        disconnect(m_windowVisibility);
        if (view)
            m_windowVisibility = connect(view, &QWindow::visibleChanged, this, &ProgressIndicatorBase::updateAnimation);
        updateAnimation();
    };
    connect(this, &QQuickItem::windowChanged, this, watchWindow);
    watchWindow(window());
}

void ProgressIndicatorBase::componentComplete()
{
    QQuickPaintedItem::componentComplete();
    if (auto *context = qmlContext(this)) {
        QQmlProperty role(this, QStringLiteral("Accessible.role"), context);
        if (role.read().toInt() == QAccessible::NoRole)
            role.write(int(QAccessible::ProgressBar));
        if (!isCircular()) {
            QQmlProperty mirror(this, QStringLiteral("LayoutMirroring.enabled"), context);
            mirror.connectNotifySignal(this, SLOT(updateMirroring()));
            updateMirroring();
        }
    }
    m_ready = true;
    syncAmplitude(true);
    updateAnimation();
    update();
}

void ProgressIndicatorBase::updateMirroring()
{
    const bool mirrored = QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), qmlContext(this)).toBool();
    if (m_mirrored == mirrored)
        return;
    m_mirrored = mirrored;
    update();
}

void ProgressIndicatorBase::geometryChange(const QRectF &newGeometry, const QRectF &oldGeometry)
{
    QQuickPaintedItem::geometryChange(newGeometry, oldGeometry);
    if (newGeometry.size() != oldGeometry.size()) {
        updateAnimation();
        update();
    }
}

void ProgressIndicatorBase::resolveStyle()
{
    const auto token = [this](const char *name) { return m_spec->property(name).toReal(); };
    const Style old = m_style;
    const qreal oldMax = maxStroke();
    const qreal activeThickness = token("activeThickness");
    auto &s = m_style;
    s.color = m_overrides.color.value_or(m_spec->property("indicatorColor").value<QColor>());
    s.trackColor = m_overrides.trackColor.value_or(isCircular() && !isWavy() && !determinate()
        ? QColor(Qt::transparent) : m_spec->property("trackColor").value<QColor>());
    s.strokeWidth = m_overrides.strokeWidth.value_or(activeThickness);
    s.trackStrokeWidth = m_overrides.trackStrokeWidth.value_or(token("trackThickness"));
    s.gapSize = m_overrides.gapSize.value_or(token("gapSize"));
    s.stopSize = m_overrides.stopSize.value_or(token("stopSize"));
    const qreal defaultWavelength = isCircular() ? qMax(token("circularWavelength"), strokeWidth() * 3)
        : playingIndeterminate() ? qMax(token("linearIndeterminateWavelength"), strokeWidth() * 3.5)
                                 : token("linearWavelength");
    s.wavelength = m_overrides.wavelength.value_or(defaultWavelength);
    s.waveSpeed = m_overrides.waveSpeed.value_or(s.wavelength);
    s.peakWavePx = token(isCircular() ? "circularWaveAmplitude" : "linearWaveAmplitude");
    const qreal diameter = isWavy() ? token("circularWavyBaseDiameter")
        : token("circularBaseDiameter") + qMax<qreal>(0, maxStroke() - activeThickness);
    const qreal thickness = maxStroke() + (isWavy() ? 2 * peakWavePx() : 0);
    s.circularNominalSize = qMax(token("minimumCircularSize"), diameter + thickness);
    s.cycleDuration = token(isCircular() ? "circularCycleDuration" : "linearCycleDuration");
    s.amplitudeDuration = token("amplitudeDuration");
    s.progressDuration = token("progressDuration");
    s.valid = (determinate() || qIsNaN(progress()))
        && qIsFinite(strokeWidth()) && strokeWidth() > 0
        && qIsFinite(trackStrokeWidth()) && trackStrokeWidth() >= 0
        && qIsFinite(gapSize()) && gapSize() >= 0 && qIsFinite(stopSize()) && stopSize() >= 0
        && qIsFinite(wavelength()) && wavelength() > 0 && qIsFinite(waveSpeed()) && waveSpeed() >= 0;

    if (old.valid != valid()) {
        if (!valid() && isVisible()) {
            m_hiddenForInvalid = true;
            setVisible(false);
        } else if (valid() && m_hiddenForInvalid) {
            m_hiddenForInvalid = false;
            setVisible(true);
        }
    }
    const qreal w = isCircular() ? circularNominalSize() : token("linearDefaultWidth");
    const qreal h = isCircular() ? circularNominalSize() : thickness;
    if (qIsFinite(w) && qIsFinite(h) && (implicitWidth() != w || implicitHeight() != h))
        setImplicitSize(w, h);

    bool dirty = false;
    const auto notify = [this, &dirty](bool changed, auto signal) {
        if (changed) {
            dirty = true;
            emit (this->*signal)();
        }
    };
    notify(old.color != color(), &ProgressIndicatorBase::colorChanged);
    notify(old.trackColor != trackColor(), &ProgressIndicatorBase::trackColorChanged);
    notify(!sameReal(old.strokeWidth, strokeWidth()), &ProgressIndicatorBase::strokeWidthChanged);
    notify(!sameReal(old.trackStrokeWidth, trackStrokeWidth()), &ProgressIndicatorBase::trackStrokeWidthChanged);
    notify(!sameReal(oldMax, maxStroke()), &ProgressIndicatorBase::maxStrokeChanged);
    notify(!sameReal(old.gapSize, gapSize()), &ProgressIndicatorBase::gapSizeChanged);
    notify(!sameReal(old.stopSize, stopSize()), &ProgressIndicatorBase::stopSizeChanged);
    notify(!sameReal(old.wavelength, wavelength()), &ProgressIndicatorBase::wavelengthChanged);
    notify(!sameReal(old.waveSpeed, waveSpeed()), &ProgressIndicatorBase::waveSpeedChanged);
    notify(!sameReal(old.peakWavePx, peakWavePx()), &ProgressIndicatorBase::peakWavePxChanged);
    notify(!sameReal(old.circularNominalSize, circularNominalSize()), &ProgressIndicatorBase::circularNominalSizeChanged);
    notify(old.valid != valid(), &ProgressIndicatorBase::validChanged);
    if (dirty) {
        updateAnimation();
        update();
    }
}

void ProgressIndicatorBase::setProgress(qreal value)
{
    if (sameReal(m_progress, value))
        return;
    const bool wasDeterminate = determinate();
    const bool wasFiniteOrNaN = wasDeterminate || qIsNaN(progress());
    const qreal previous = clampedProgress();
    m_progress = value;
    const bool switched = determinate() != wasDeterminate;
    if (switched && m_ready) {
        if (determinate()) {
            startHandoff();
        } else {
            m_stage = Idle;
            m_fraction = 1;
            m_cycleMs = 0;
            m_drawSecondLine = true;
        }
    }
    if (switched || wasFiniteOrNaN != (determinate() || qIsNaN(value)))
        resolveStyle();
    syncAmplitude(!m_ready);
    m_ready = isComponentComplete();
    if (switched) {
        emit determinateChanged();
        if (isWavy() && !m_amplitude)
            emit amplitudeChanged();
    }
    if (previous != clampedProgress()) {
        emit clampedProgressChanged();
        emit valueChanged();
    }
    emit progressChanged();
    emit animationChanged();
    updateAnimation();
    update();
}

void ProgressIndicatorBase::setStrokeCap(int value)
{
    if (m_strokeCap == value)
        return;
    m_strokeCap = value;
    emit strokeCapChanged();
    update();
}

void ProgressIndicatorBase::setDrawStopIndicator(bool value)
{
    if (m_drawStopIndicator == value)
        return;
    m_drawStopIndicator = value;
    emit drawStopIndicatorChanged();
    update();
}

QJSValue ProgressIndicatorBase::amplitude() const
{
    if (m_amplitude)
        return *m_amplitude;
    if (!isWavy() || !determinate())
        return QJSValue(isWavy() ? 1 : 0);
    const auto callback = WavyProgressIndicatorDefaults::amplitudeCallback(this);
    return callback.isCallable() ? callback : QJSValue(evaluateAmplitude());
}

void ProgressIndicatorBase::setAmplitude(const QJSValue &value)
{
    if (m_amplitude && m_amplitude->strictlyEquals(value))
        return;
    m_amplitude = value;
    syncAmplitude(!m_ready);
    emit amplitudeChanged();
    emit animationChanged();
    updateAnimation();
    update();
}

qreal ProgressIndicatorBase::evaluateAmplitude() const
{
    if (!isWavy())
        return 0;
    const bool looping = playingIndeterminate();
    const qreal p = looping ? 0.5 : displayedProgress();
    if (!m_amplitude)
        return WavyProgressIndicatorDefaults::amplitudeForProgress(p);
    const bool callable = m_amplitude->isCallable();
    const qreal result = callable ? m_amplitude->call({QJSValue(p)}).toNumber() : m_amplitude->toNumber();
    if (qIsFinite(result))
        return qBound<qreal>(0, result, 1);
    if (looping)
        return 1;
    return callable ? 0 : WavyProgressIndicatorDefaults::amplitudeForProgress(p);
}

void ProgressIndicatorBase::syncAmplitude(bool immediate)
{
    const qreal target = evaluateAmplitude();
    if (immediate) {
        m_ampCurrent = m_ampFrom = m_ampTarget = target;
        m_ampElapsed = m_style.amplitudeDuration;
    } else if (qAbs(target - m_ampTarget) > 1e-4) {
        m_ampFrom = m_ampCurrent;
        m_ampTarget = target;
        m_ampElapsed = 0;
    }
}

void ProgressIndicatorBase::updateAnimation()
{
    const bool active = valid() && isVisible() && width() > 0 && height() > 0
        && (!determinate() || m_stage != Idle || qAbs(m_ampCurrent - m_ampTarget) > 1e-3
            || (m_ampCurrent > 1e-3 && waveSpeed() > 0));
    if (active != m_animating) {
        m_animating = active;
        emit animatingChanged();
    }
    if (active && window() && window()->isVisible() && isComponentComplete()) {
        if (!m_clock)
            m_clock = new ProgressClock(this);
        if (m_clock->state() != QAbstractAnimation::Running)
            m_clock->start();
    } else if (m_clock) {
        m_clock->stop();
    }
}

void ProgressIndicatorBase::startHandoff()
{
    m_handoffElapsed = 0;
    if (isCircular()) {
        m_startArc = ProgressMath::circularArc(m_cycleMs);
        if (m_startArc.rotation == 0)
            m_startArc.rotation = 360;
        m_handoffDuration = 300 + 300 * (360 - m_startArc.rotation) / 360;
        m_stage = EnterDeterminate;
        m_fraction = 0;
    } else {
        m_drawSecondLine = m_cycleMs > ProgressMath::secondHeadDelay;
        if (m_cycleMs < (m_drawSecondLine ? ProgressMath::linearDuration : ProgressMath::firstTailEnd))
            m_stage = ExitBars;
        else
            enterLinear();
    }
}

void ProgressIndicatorBase::enterLinear()
{
    m_stage = EnterDeterminate;
    m_handoffElapsed = 0;
    m_fraction = 0;
    m_handoffDuration = qMax<qreal>(1, m_style.progressDuration);
    resolveStyle();
    syncAmplitude(true);
}

void ProgressIndicatorBase::advance(qreal ms)
{
    if (!qIsFinite(ms) || ms <= 0 || !valid())
        return;
    m_ready = true;
    if (!determinate()) {
        m_cycleMs = std::fmod(m_cycleMs + ms, qMax<qreal>(1, m_style.cycleDuration));
    } else if (m_stage == ExitBars) {
        m_handoffElapsed += ms;
        const qreal speed = 1 + 1.5 * qMin<qreal>(1, m_handoffElapsed / 150);
        m_cycleMs += ms * speed;
        if (m_cycleMs >= (m_drawSecondLine ? ProgressMath::linearDuration : ProgressMath::firstTailEnd)) {
            m_cycleMs = 0;
            enterLinear();
        }
    } else if (m_stage == EnterDeterminate) {
        m_handoffElapsed += ms;
        const qreal t = qMin<qreal>(1, m_handoffElapsed / m_handoffDuration);
        m_fraction = isCircular() ? ProgressMath::emphasizedDecel(t) : t;
        if (t >= 1)
            m_stage = Idle;
        syncAmplitude(false);
    }

    if (m_ampCurrent > 1e-3 && waveSpeed() > 0)
        m_wavePhase = std::fmod(m_wavePhase + (ms / 1000) * (waveSpeed() / wavelength()), 1);
    if (qAbs(m_ampCurrent - m_ampTarget) > 1e-4) {
        const qreal duration = qMax<qreal>(1, m_style.amplitudeDuration);
        m_ampElapsed = qMin(duration, m_ampElapsed + ms);
        const qreal t = m_ampElapsed / duration;
        const qreal eased = m_ampTarget > m_ampFrom ? ProgressMath::standard(t) : ProgressMath::emphasizedAccel(t);
        m_ampCurrent = t >= 1 ? m_ampTarget : m_ampFrom + (m_ampTarget - m_ampFrom) * eased;
    }
    emit animationChanged();
    updateAnimation();
    update();
}

} // namespace md3e
