#include "RippleEffect.h"

#include "Appearance.h"
#include "ThemeController.h"

#include <QEasingCurve>
#include <QMetaMethod>
#include <QPainter>
#include <QPainterPath>
#include <QQmlContext>
#include <QQmlProperty>
#include <QQuickPaintedItem>
#include <QVariantAnimation>

#include <cmath>
#include <utility>

namespace md3e {
namespace {

QEasingCurve expansionCurve()
{
    const auto points = Appearance::token("curves.fastOutSlowIn").toList();
    QEasingCurve curve(QEasingCurve::BezierSpline);
    for (qsizetype i = 0; i + 5 < points.size(); i += 6) {
        curve.addCubicBezierSegment({points[i].toReal(), points[i + 1].toReal()},
                                    {points[i + 2].toReal(), points[i + 3].toReal()},
                                    {points[i + 4].toReal(), points[i + 5].toReal()});
    }
    return curve;
}

// Keep the render-thread paint operation independent of the live item tree.
// The clip is constant throughout an expansion unless the host changes shape.
class RipplePaintContext final : public QObject {
  public:
    using QObject::QObject;

    void sync(const RippleEffect &effect, const QPointF &offset)
    {
        m_center = QPointF(effect.centerX(), effect.centerY()) - offset;
        m_radius = effect.currentRadius();
        m_color = effect.color();
        const auto size = effect.bounded() ? effect.size() : QSizeF();
        const std::array corners{effect.topRightRadius(), effect.bottomRightRadius(),
                                 effect.bottomLeftRadius(), effect.topLeftRadius()};
        if (size == m_size && corners == m_corners)
            return;
        m_size = size;
        m_corners = corners;
        m_clip.clear();
        if (size.isEmpty())
            return;

        const qreal w = size.width();
        const qreal h = size.height();
        const qreal limit = qMin(w, h) / 2;
        m_clip.moveTo(w / 2, 0);
        for (int i = 0; i < 4; ++i) {
            const qreal r = qBound<qreal>(0, corners[i], limit);
            const qreal x = i < 2 ? w - 2 * r : 0;
            const qreal y = (i == 1 || i == 2) ? h - 2 * r : 0;
            if (r > 0)
                m_clip.arcTo(x, y, 2 * r, 2 * r, 90 - 90 * i, -90);
            else
                m_clip.lineTo(x, y);
        }
        m_clip.closeSubpath();
    }

    void paint(QPainter *painter) const
    {
        if (!(m_radius > 0) || !m_color.alpha())
            return;
        painter->setRenderHint(QPainter::Antialiasing);
        if (!m_clip.isEmpty())
            painter->setClipPath(m_clip, Qt::IntersectClip);
        painter->setPen(Qt::NoPen);
        painter->setBrush(m_color);
        painter->drawEllipse(m_center, m_radius, m_radius);
    }

  private:
    QPointF m_center;
    qreal m_radius = 0;
    QColor m_color;
    QSizeF m_size;
    std::array<qreal, 4> m_corners{};
    QPainterPath m_clip;
};

} // namespace

// Live only between startAt() and clear(). Opacity is composited separately
// from the paint surface, so neither a hold nor a fade rerasterizes the ink.
class RippleInk final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QObject *context READ context CONSTANT)

  public:
    RippleInk(RippleEffect *effect, QQuickItem *parent)
        : QQuickPaintedItem(parent), m_effect(effect), m_context(this)
    {
        setAntialiasing(true);
        setOpacity(0);
        connect(this, &QQuickItem::visibleChanged, this, [this] {
            if (isVisible())
                update();
        });
        for (auto *track : {&m_expansion, &m_fade}) {
            track->setStartValue(0.0);
            track->setEndValue(1.0);
        }
        connect(&m_expansion, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
            if (m_expansion.state() == QAbstractAnimation::Running) {
                const qreal t = value.toReal();
                m_effect->setExpansion(t, m_curve.valueForProgress(t));
            }
        });
        connect(&m_expansion, &QVariantAnimation::finished, this, [this] {
            if (m_released)
                fadeOut();
        });
        connect(&m_fade, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
            if (m_fade.state() == QAbstractAnimation::Running) {
                const qreal t = value.toReal();
                m_effect->setAlpha(m_fadingOut ? m_peak * (1 - t) : t);
            }
        });
        connect(&m_fade, &QVariantAnimation::finished, this, [this] {
            if (m_fadingOut)
                m_effect->clear();
        });
    }

    QObject *context() { return &m_context; }

    void sync()
    {
        m_context.sync(*m_effect, parentItem()->position());
        update();
    }

    void paint(QPainter *painter) override
    {
        m_context.paint(painter);
        static const auto signal = QMetaMethod::fromSignal(&RippleInk::painted);
        if (isSignalConnected(signal))
            QMetaObject::invokeMethod(this, &RippleInk::painted, Qt::QueuedConnection);
    }

    void begin()
    {
        if (m_effect->fadeInDuration() > 0) {
            m_fade.setDuration(m_effect->fadeInDuration());
            m_fade.start();
        } else {
            m_effect->setAlpha(1);
        }
        if (!parentItem())
            return;
        if (m_effect->expandDuration() > 0) {
            m_curve = expansionCurve();
            m_expansion.setDuration(m_effect->expandDuration());
            m_expansion.start();
        } else {
            m_effect->setExpansion(1, 1);
            if (m_released)
                fadeOut();
        }
    }

    void release()
    {
        if (m_released)
            return;
        m_released = true;
        if (m_effect->progress() == 1 && m_expansion.state() == QAbstractAnimation::Stopped)
            fadeOut();
    }

    void stop()
    {
        m_released = false;
        m_fadingOut = false;
        m_expansion.stop();
        m_fade.stop();
    }

  signals:
    void painted();

  private:
    void fadeOut()
    {
        if (m_fadingOut)
            return;
        m_fade.stop();
        m_fadingOut = true;
        m_peak = m_effect->alpha();
        if (m_effect->fadeOutDuration() <= 0) {
            m_effect->clear();
            return;
        }
        m_fade.setDuration(m_effect->fadeOutDuration());
        m_fade.start();
    }

    RippleEffect *const m_effect;
    RipplePaintContext m_context;
    QVariantAnimation m_expansion;
    QVariantAnimation m_fade;
    QEasingCurve m_curve;
    qreal m_peak = 0;
    bool m_released = false;
    bool m_fadingOut = false;
};

// Center the paint surface independently of the host's hit area. Unbounded
// ripples can therefore grow outside the public item without resizing it.
class RippleHost final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QQuickItem *item READ item NOTIFY itemChanged)

  public:
    explicit RippleHost(RippleEffect *effect) : QQuickItem(effect), m_effect(effect) {}

    RippleInk *item() const { return m_item; }

    RippleInk *acquire()
    {
        if (!m_item) {
            m_item = new RippleInk(m_effect, this);
            emit itemChanged();
        }
        return m_item;
    }

    void clear()
    {
        auto *ink = std::exchange(m_item, nullptr);
        ink->stop();
        ink->setParentItem(nullptr);
        ink->deleteLater();
        emit itemChanged();
    }

    void sync()
    {
        const qreal d = std::ceil(m_effect->targetDiameter());
        const QSizeF extent = !m_item ? QSizeF(0, 0) : m_effect->bounded() ? m_effect->size() : QSizeF(d, d);
        setSize(extent);
        setPosition({(m_effect->width() - width()) / 2, (m_effect->height() - height()) / 2});
        if (m_item) {
            m_item->setSize(extent);
            m_item->sync();
        }
    }

  signals:
    void itemChanged();

  private:
    RippleEffect *const m_effect;
    RippleInk *m_item = nullptr;
};

RippleEffect::RippleEffect(QQuickItem *parent)
    : QQuickItem(parent), m_host(new RippleHost(this)), m_effectOpacity(InteractionTokens::rippleOpacity()),
      m_fadeInDuration(InteractionTokens::rippleFadeInDuration()),
      m_expandDuration(InteractionTokens::rippleExpandDuration()),
      m_fadeOutDuration(InteractionTokens::rippleFadeOutDuration()),
      m_startRadiusFactor(InteractionTokens::rippleStartRadiusFactor()),
      m_radius(InteractionTokens::rippleRadiusPadding())
{
    auto *palette = ThemeController::instance()->colors();
    m_color = palette->onSurface();
    m_paletteConnection = connect(palette, &ColorPalette::roleValueChanged, this, [this, palette] {
        updateColor(palette->onSurface());
    });
    connect(this, &QQuickItem::enabledChanged, this, [this] {
        if (!isEnabled())
            clear();
    });
}

void RippleEffect::componentComplete()
{
    QQuickItem::componentComplete();
    QQmlProperty::write(this, QStringLiteral("Accessible.ignored"), true, qmlContext(this));
}

void RippleEffect::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        updateGeometry();
}

void RippleEffect::setColor(const QColor &value)
{
    if (m_paletteConnection)
        disconnect(m_paletteConnection);
    updateColor(value);
}

void RippleEffect::updateColor(const QColor &value)
{
    if (m_color == value)
        return;
    m_color = value;
    if (auto *ink = m_host->item())
        ink->sync();
    emit colorChanged();
}

void RippleEffect::setEffectOpacity(qreal value)
{
    if (m_effectOpacity == value)
        return;
    m_effectOpacity = value;
    if (auto *ink = m_host->item())
        ink->setOpacity(m_alpha * value);
    emit effectOpacityChanged();
}

void RippleEffect::setFadeInDuration(int value)
{
    if (std::exchange(m_fadeInDuration, value) != value)
        emit fadeInDurationChanged();
}

void RippleEffect::setExpandDuration(int value)
{
    if (std::exchange(m_expandDuration, value) != value)
        emit expandDurationChanged();
}

void RippleEffect::setFadeOutDuration(int value)
{
    if (std::exchange(m_fadeOutDuration, value) != value)
        emit fadeOutDurationChanged();
}

void RippleEffect::setStartRadiusFactor(qreal value)
{
    if (m_startRadiusFactor == value)
        return;
    m_startRadiusFactor = value;
    updateGeometry();
    emit startRadiusFactorChanged();
}

void RippleEffect::setBounded(bool value)
{
    if (m_bounded == value)
        return;
    m_bounded = value;
    updateGeometry();
    emit boundedChanged();
}

void RippleEffect::setRadius(qreal value)
{
    m_explicitRadius = true;
    if (m_radius == value || (std::isnan(m_radius) && std::isnan(value)))
        return;
    m_radius = value;
    updateGeometry();
    emit radiusChanged();
}

void RippleEffect::setCorner(Corner which, qreal value)
{
    if (m_radii[which] == value)
        return;
    const auto effective = [this] {
        return std::array{shapeRadius(), leftRadius(), rightRadius(), topLeftRadius(),
                          bottomLeftRadius(), topRightRadius(), bottomRightRadius()};
    };
    const auto before = effective();
    m_radii[which] = value;
    const auto after = effective();
    if (before == after)
        return;
    if (bounded() && active())
        m_host->item()->sync();
    static constexpr auto changed = std::array{&RippleEffect::shapeRadiusChanged, &RippleEffect::leftRadiusChanged,
        &RippleEffect::rightRadiusChanged, &RippleEffect::topLeftRadiusChanged, &RippleEffect::bottomLeftRadiusChanged,
        &RippleEffect::topRightRadiusChanged, &RippleEffect::bottomRightRadiusChanged};
    for (int i = which; i < CornerCount; ++i) {
        if (before[i] != after[i])
            emit (this->*changed[i])();
    }
}

bool RippleEffect::active() const
{
    return m_host->item() != nullptr;
}

void RippleEffect::updateGeometry()
{
    const auto previousCenter = m_center;
    const auto previousDiameter = m_targetDiameter;
    const auto previousRadius = m_currentRadius;
    const auto previousTarget = m_radius;
    if (!m_explicitRadius)
        m_radius = std::hypot(width(), height()) / 2 + (bounded() ? InteractionTokens::rippleRadiusPadding() : 0);
    m_center = {width() / 2, height() / 2};
    if (active() && bounded())
        m_center = m_origin + (m_center - m_origin) * m_progress;
    const qreal target = active() && std::isfinite(m_radius) ? qMax<qreal>(0, m_radius) : 0;
    m_targetDiameter = 2 * target;
    const qreal start = qMin(target, qMax(width(), height()) * m_startRadiusFactor);
    m_currentRadius = active() ? (1 - m_growth) * start + m_growth * target : 0;
    m_host->sync();
    if (!m_explicitRadius && previousTarget != m_radius)
        emit radiusChanged();
    if (previousCenter.x() != m_center.x())
        emit centerXChanged();
    if (previousCenter.y() != m_center.y())
        emit centerYChanged();
    if (previousDiameter != m_targetDiameter)
        emit targetDiameterChanged();
    if (previousRadius != m_currentRadius)
        emit currentRadiusChanged();
}

void RippleEffect::setExpansion(qreal progress, qreal growth)
{
    const auto previous = m_progress;
    m_progress = progress;
    m_growth = growth;
    updateGeometry();
    if (previous != m_progress)
        emit progressChanged();
}

void RippleEffect::setAlpha(qreal value)
{
    if (m_alpha == value)
        return;
    m_alpha = value;
    if (auto *ink = m_host->item())
        ink->setOpacity(m_effectOpacity * value);
    emit alphaChanged();
}

void RippleEffect::startAt(qreal x, qreal y)
{
    if (!isEnabled())
        return;
    const bool starting = !active();
    auto *ink = m_host->acquire();
    if (!ink)
        return;
    ink->stop();
    m_origin = {x, y};
    setExpansion(0, 0);
    setAlpha(0);
    if (starting)
        emit activeChanged();
    if (m_host->item() == ink)
        ink->begin();
}

void RippleEffect::finish()
{
    if (auto *ink = m_host->item())
        ink->release();
}

void RippleEffect::clear()
{
    if (!active())
        return;
    m_host->clear();
    setExpansion(0, 0);
    setAlpha(0);
    emit activeChanged();
}

} // namespace md3e

#include "RippleEffect.moc"
