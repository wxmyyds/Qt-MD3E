#include "LoadingIndicatorBase.h"

#include "Appearance.h"
#include "LoadingShapes.h"
#include "../LinearProgressIndicator/IndicatorClock_p.h"

#include <QAccessible>
#include <QPainter>
#include <QQmlContext>
#include <QQmlProperty>
#include <QQuickPaintedItem>
#include <QQuickWindow>
#include <cmath>

namespace md3e {

class LoadingContainer final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(qreal radius READ radius NOTIFY radiusChanged)
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged)
  public:
    explicit LoadingContainer(QQuickItem *parent) : QQuickPaintedItem(parent)
    {
        setObjectName(QStringLiteral("loadingContainer"));
        setAntialiasing(true);
    }
    qreal radius() const { return m_radius; }
    QColor color() const { return m_fill; }
    void configure(qreal radius, QColor fill)
    {
        if (radius != m_radius) {
            m_radius = radius;
            emit radiusChanged();
            update();
        }
        if (fill != m_fill) {
            m_fill = fill;
            emit colorChanged();
            update();
        }
    }
    void paint(QPainter *painter) override
    {
        painter->setRenderHint(QPainter::Antialiasing);
        painter->setPen(Qt::NoPen);
        painter->setBrush(m_fill);
        painter->drawRoundedRect(boundingRect(), m_radius, m_radius);
    }
  signals:
    void radiusChanged();
    void colorChanged();
  private:
    qreal m_radius = 0;
    QColor m_fill;
};

// Snapshot the frame on the GUI thread; paint() never accesses the theme or
// any script values from the scene graph render thread.
class LoadingFrame final : public QObject {
  public:
    using QObject::QObject;
    QPainterPath path;
    int index = -1;
    qreal fraction = 0;
    qreal scale = 0;
    bool fixed = false;
    QColor color;
    qreal angle = 0;
};

class LoadingCanvas final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QObject *context READ context CONSTANT)
  public:
    explicit LoadingCanvas(QQuickItem *parent) : QQuickPaintedItem(parent)
    {
        setObjectName(QStringLiteral("loadingCanvas"));
        setAntialiasing(true);
    }
    QObject *context() { return &frame; }
    void paint(QPainter *painter) override
    {
        painter->setRenderHint(QPainter::Antialiasing);
        painter->translate(boundingRect().center());
        painter->rotate(frame.angle);
        painter->fillPath(frame.path, frame.color);
    }
    LoadingFrame frame{this};
};

LoadingIndicatorBase::LoadingIndicatorBase(bool contained, QQuickItem *parent)
    : QQuickItem(parent), m_contained(contained), m_spec(Appearance::instance()->loadingIndicator()),
      m_viewport(new QQuickItem(this)), m_background(new LoadingContainer(m_viewport)),
      m_canvas(new LoadingCanvas(m_viewport)), m_clock(new IndicatorClock(this))
{
    m_viewport->setObjectName(QStringLiteral("loadingViewport"));
    m_background->setVisible(contained);
    resolve();
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &LoadingIndicatorBase::resolve);
    connect(this, &QQuickItem::visibleChanged, this, &LoadingIndicatorBase::syncClock);
    const auto watch = [this](QQuickWindow *window) {
        disconnect(m_windowVisible);
        if (window)
            m_windowVisible = connect(window, &QWindow::visibleChanged, this, &LoadingIndicatorBase::syncClock);
        syncClock();
    };
    connect(this, &QQuickItem::windowChanged, this, watch);
    watch(window());
}

LoadingIndicatorBase::~LoadingIndicatorBase()
{
    // QQuickItem detaches from the window after the derived members are gone.
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_windowVisible);
    m_clock->stop();
}

void LoadingIndicatorBase::componentComplete()
{
    QQuickItem::componentComplete();
    if (auto *context = qmlContext(this)) {
        QQmlProperty role(this, QStringLiteral("Accessible.role"), context);
        if (role.read().toInt() == QAccessible::NoRole)
            role.write(int(QAccessible::ProgressBar));
    }
    syncClock();
}

QObject *LoadingIndicatorBase::shapes() const
{
    return LoadingShapes::shared(this);
}

void LoadingIndicatorBase::setProgress(qreal value)
{
    if (m_progress == value || (qIsNaN(value) && qIsNaN(m_progress)))
        return;
    const bool previousDeterminate = determinate(), previousValid = valid();
    const qreal previous = clampedProgress(), previousValue = this->value();
    m_progress = value;
    if (previousValid != valid()) {
        if (!valid() && isVisible()) {
            m_hiddenInvalid = true;
            setVisible(false);
        } else if (valid() && m_hiddenInvalid) {
            m_hiddenInvalid = false;
            setVisible(true);
        }
        m_viewport->setVisible(valid() && m_viewport->width() > 0);
        emit validChanged();
    }
    if (previousDeterminate != determinate()) {
        resetAnimation();
        emit determinateChanged();
    } else {
        updateFrame();
    }
    if (previous != clampedProgress())
        emit clampedProgressChanged();
    if (previousValue != this->value())
        emit valueChanged();
    emit progressChanged();
    syncClock();
}

void LoadingIndicatorBase::setIndicatorColor(const QColor &value)
{
    m_indicatorOverride = value;
    resolve();
}

void LoadingIndicatorBase::setContainerColor(const QColor &value)
{
    m_containerOverride = value;
    resolve();
}

void LoadingIndicatorBase::setContainerShape(qreal value)
{
    m_shapeOverride = value;
    resolve();
}

void LoadingIndicatorBase::setPolygons(const QVariant &value)
{
    if (m_polygons.assign(this, value, &LoadingIndicatorBase::polygonsChanged))
        emit polygonsChanged();
}

void LoadingIndicatorBase::resolve()
{
    bool changed = false;
    const auto assign = [this, &changed](auto &field, const auto &value, auto signal) {
        if (field != value) {
            field = value;
            changed = true;
            emit (this->*signal)();
        }
    };
    const auto ink = m_spec->property(m_contained ? "containedIndicatorColor" : "indicatorColor").value<QColor>();
    assign(m_ink, m_indicatorOverride.value_or(ink), &LoadingIndicatorBase::indicatorColorChanged);
    assign(m_fill, m_containerOverride.value_or(m_spec->property("containedContainerColor").value<QColor>()),
           &LoadingIndicatorBase::containerColorChanged);
    assign(m_radius, m_shapeOverride.value_or(Appearance::token("shapes.full").toReal()),
           &LoadingIndicatorBase::containerShapeChanged);
    const qreal size = m_spec->property("containerSize").toReal();
    const qreal ratio = qMax<qreal>(0, m_spec->property("indicatorSize").toReal()) / qMax<qreal>(1, size);
    if (size != implicitWidth() || size != implicitHeight())
        setImplicitSize(size, size);
    if (changed || ratio != m_ratio) {
        m_ratio = ratio;
        layout();
    }
}

void LoadingIndicatorBase::geometryChange(const QRectF &geometry, const QRectF &old)
{
    QQuickItem::geometryChange(geometry, old);
    if (geometry.size() != old.size())
        layout();
}

void LoadingIndicatorBase::layout()
{
    const qreal side = qMax<qreal>(0, qMin(width(), height()));
    m_viewport->setPosition({(width() - side) / 2, (height() - side) / 2});
    m_viewport->setSize({side, side});
    m_viewport->setVisible(side > 0 && valid());
    m_background->setSize(m_viewport->size());
    m_background->configure(qBound<qreal>(0, m_radius, side / 2), m_fill);
    m_canvas->setSize(m_viewport->size());
    updateFrame();
    syncClock();
}

void LoadingIndicatorBase::syncClock()
{
    const bool play = valid() && !determinate() && isVisible() && isComponentComplete()
        && width() > 0 && height() > 0 && window() && window()->isVisible();
    if (play && m_clock->state() == QAbstractAnimation::Stopped)
        m_clock->start();
    else if (!play)
        m_clock->stop();
}

void LoadingIndicatorBase::resetAnimation()
{
    m_elapsed = m_fraction = m_angle = 0;
    m_quarter = 90;
    m_index = 0;
    updateFrame();
    emit frameChanged();
}

void LoadingIndicatorBase::advance(qreal ms)
{
    if (!(ms > 0) || !qIsFinite(m_elapsed + ms))
        return;
    m_elapsed += ms;
    const qreal interval = qMax<qreal>(1, m_spec->property("morphInterval").toReal());
    const qreal period = qMax<qreal>(1, m_spec->property("rotationDuration").toReal());
    const qreal step = std::floor(m_elapsed / interval);
    const qreal seconds = std::fmod(m_elapsed, interval) / 1000;
    m_index = int(std::fmod(step, LoadingShapes::count));
    m_quarter = std::fmod(1 + std::fmod(step, 4), 4) * 90;
    m_angle = std::fmod(m_elapsed, period) / period * 360;
    m_fraction = 1;
    if (seconds < 0.298) {
        const qreal stiffness = qMax<qreal>(0, m_spec->property("morphStiffness").toReal());
        const qreal decay = m_spec->property("morphDamping").toReal() * std::sqrt(stiffness);
        const qreal frequency = std::sqrt(qMax<qreal>(0, stiffness - decay * decay));
        const qreal sine = frequency > 0 ? std::sin(frequency * seconds) / frequency : seconds;
        m_fraction -= std::exp(-decay * seconds) * (std::cos(frequency * seconds) + decay * sine);
    }
    updateFrame();
    emit frameChanged();
}

void LoadingIndicatorBase::updateFrame()
{
    const bool fixed = determinate();
    const qreal scale = m_canvas->width() * m_ratio
        * (fixed ? LoadingShapes::determinateScale() : LoadingShapes::indeterminateScale());
    auto &frame = m_canvas->frame;
    frame.color = m_ink;
    frame.angle = fixed ? -clampedProgress() * 180 : m_fraction * 90 + m_quarter + m_angle;
    const int index = valid() && scale > 0 ? (fixed ? 0 : m_index) : -1;
    const qreal fraction = fixed ? clampedProgress() : m_fraction;
    // Rotation continues after each morph settles; the cubic path does not change.
    if (frame.index != index || frame.fixed != fixed || frame.fraction != fraction || frame.scale != scale) {
        frame.index = index;
        frame.fixed = fixed;
        frame.fraction = fraction;
        frame.scale = scale;
        frame.path = index < 0 ? QPainterPath{} : LoadingShapes::path(fixed, index, fraction, scale);
    }
    m_canvas->update();
}

} // namespace md3e

#include "LoadingIndicatorBase.moc"
