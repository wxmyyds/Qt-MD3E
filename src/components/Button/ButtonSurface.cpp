#include "ButtonSurface.h"

#include "Appearance.h"
#include "ButtonDrawing.h"
#include "ButtonInput.h"
#include "ButtonStyle.h"
#include "RippleEffect.h"
#include "StateLayer.h"
#include "ThemeController.h"

#include <QPainter>
#include <QQmlProperty>

namespace md3e {

namespace {

void paintContainer(QPainter *painter, const QRectF &bounds, const button::Corners &corners,
                    const QColor &fill, qreal width, const QColor &stroke)
{
    if (bounds.isEmpty())
        return;
    painter->setRenderHint(QPainter::Antialiasing);
    if (fill.alpha())
        painter->fillPath(button::outline(bounds, corners), fill);
    if (width > 0 && stroke.alpha()) {
        const auto inside = bounds.adjusted(width, width, -width, -width);
        auto path = button::outline(bounds, corners);
        path.addPath(button::outline(inside, corners, -width));
        painter->fillPath(path, stroke);
    }
}

} // namespace

class ButtonFocusRing final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QVariantMap border READ border NOTIFY borderChanged)

  public:
    explicit ButtonFocusRing(ButtonSurface *surface) : QQuickPaintedItem(surface), m_surface(surface)
    {
        setVisible(false);
        connect(surface, &ButtonSurface::cornersChanged, this, [this] { update(); });
    }

    void setStroke(qreal width, const QColor &color)
    {
        if (m_width == width && m_color == color)
            return;
        m_width = width;
        m_color = color;
        update();
        emit borderChanged();
    }

    QVariantMap border() const { return {{QStringLiteral("width"), m_width}, {QStringLiteral("color"), m_color}}; }

    void paint(QPainter *painter) override
    {
        auto radii = m_surface->corners();
        for (auto &radius : radii)
            radius += m_surface->focusOutset();
        paintContainer(painter, boundingRect(), radii, Qt::transparent, m_width, m_color);
    }

  signals:
    void borderChanged();

  private:
    ButtonSurface *const m_surface;
    qreal m_width = 0;
    QColor m_color;
};

ButtonSurface::ButtonSurface(ButtonInput *control)
    : QQuickPaintedItem(control), m_control(control), m_focus(new ButtonFocusRing(this)),
      m_state(new StateLayer(this)), m_ripple(new RippleEffect(this))
{
    setZ(-1);
    m_focus->setZ(1);
    m_state->setZ(1);
    m_ripple->setZ(1);
    connect(this, &QObject::objectNameChanged, this, [this] {
        m_focus->setObjectName(objectName() + QStringLiteral("Focus"));
        m_state->setObjectName(objectName() + QStringLiteral("State"));
        m_ripple->setObjectName(objectName() + QStringLiteral("Ripple"));
    });
    setObjectName(QStringLiteral("buttonSurface"));
    connect(&m_cornerMotion, &QVariantAnimation::valueChanged, this,
            [this](const QVariant &value) { applyCorners(value.toReal()); });
    connect(&m_colorMotion, &QVariantAnimation::valueChanged, this,
            [this](const QVariant &value) { applyColor(value.value<QColor>()); });
    // QVariantAnimation interpolates QColor channels at 8-bit precision. The
    // terminal value must preserve the original token's full alpha precision.
    connect(&m_colorMotion, &QVariantAnimation::finished, this, [this] { applyColor(m_targetColor); });
    connect(&m_borderColorMotion, &QVariantAnimation::finished, this,
            [this] { applyBorder(m_borderWidth, m_targetBorderColor); });
    connect(&m_borderColorMotion, &QVariantAnimation::valueChanged, this,
            [this](const QVariant &v) { applyBorder(m_borderWidth, v.value<QColor>()); });
    connect(&m_borderWidthMotion, &QVariantAnimation::valueChanged, this,
            [this](const QVariant &v) { applyBorder(qMax<qreal>(0, v.toReal()), m_borderColor); });
    connect(control, &ButtonInput::mirroredChanged, this, &ButtonSurface::mirroredChanged);
    connect(this, &ButtonSurface::mirroredChanged, this, &ButtonSurface::resolveCorners);
    connect(control, &ButtonInput::downChanged, this, &ButtonSurface::updateRipple);
    connect(control, &ButtonInput::hoveredChanged, this, &ButtonSurface::updateInteraction);
    connect(control, &ButtonInput::visualFocusChanged, this, &ButtonSurface::updateInteraction);
    connect(control, &QQuickItem::enabledChanged, this, &ButtonSurface::updateInteraction);
    connect(control, &QQuickItem::visibleChanged, this, &ButtonSurface::updateInteraction);
    connect(m_state, &StateLayer::colorChanged, this, &ButtonSurface::stateLayerColorChanged);
    connect(m_ripple, &RippleEffect::colorChanged, this, &ButtonSurface::rippleColorChanged);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ButtonSurface::updateFocusRing);
}

void ButtonSurface::setReady(bool value)
{
    m_ready = value;
    if (value)
        updateInteraction();
}

void ButtonSurface::setTokens(QObject *tokens)
{
    if (m_tokens == tokens)
        return;
    if (m_tokens)
        disconnect(m_tokens, nullptr, this, SLOT(updateFocusRing()));
    m_tokens = tokens;
    if (tokens) {
        for (const auto &key : {QStringLiteral("focusOffset"), QStringLiteral("focusThickness")})
            QQmlProperty(tokens, key).connectNotifySignal(this, SLOT(updateFocusRing()));
    }
    updateFocusRing();
    emit tokensChanged();
}

void ButtonSurface::setShapeMotion(QObject *motion) { m_motion = motion; }

bool ButtonSurface::canAnimate() const { return m_ready && m_animate && window(); }

bool ButtonSurface::mirrored() const { return m_control->mirrored(); }

void ButtonSurface::setValid(bool value)
{
    if (m_valid == value)
        return;
    m_valid = value;
    updateInteraction();
    emit validChanged();
}

void ButtonSurface::setAnimateSurface(bool value)
{
    if (m_animate == value)
        return;
    m_animate = value;
    if (!value) {
        m_colorMotion.stop();
        m_cornerMotion.stop();
        m_borderColorMotion.stop();
        m_borderWidthMotion.stop();
        applyBorder(m_targetBorderWidth, m_targetBorderColor);
        applyColor(m_targetColor);
        applyCorners(1);
    }
    emit animateSurfaceChanged();
}

void ButtonSurface::setColor(const QColor &value)
{
    if (m_targetColor == value)
        return;
    m_targetColor = value;
    m_colorMotion.stop();
    auto *motion = Appearance::token("animation.expressiveEffects").value<QObject *>();
    if (canAnimate() && motion && m_color != value)
        button::animate(m_colorMotion, motion, m_color, value);
    else
        applyColor(value);
}

void ButtonSurface::applyColor(const QColor &color)
{
    if (m_color == color)
        return;
    m_color = color;
    update();
    emit colorChanged();
}

QVariantMap ButtonSurface::border() const
{
    return {{QStringLiteral("width"), m_borderWidth}, {QStringLiteral("color"), m_borderColor}};
}

void ButtonSurface::setBorderSpec(const QVariant &value, bool animate)
{
    if (m_borderSpec.get() == value && m_animateBorder == animate)
        return;
    button::observe(m_borderSpec.object(), value.value<QObject *>(), {"width", "color"},
                    this, SLOT(resolveBorder()));
    m_borderSpec.set(m_control, value);
    if (auto *object = m_borderSpec.object())
        connect(object, SIGNAL(destroyed(QObject*)), this, SLOT(resolveBorder()));
    m_animateBorder = animate;
    resolveBorder();
}

void ButtonSurface::resolveBorder()
{
    const auto color = button::field(m_borderSpec.get(), "color").value<QColor>();
    setBorder(button::field(m_borderSpec.get(), "width").toReal(), color.isValid() ? color : Qt::transparent);
}

void ButtonSurface::setBorder(qreal width, const QColor &color)
{
    if (m_targetBorderWidth != width) {
        m_targetBorderWidth = width;
        m_borderWidthMotion.stop();
        auto *motion = Appearance::token("animation.expressiveFastSpatial").value<QObject *>();
        if (m_animateBorder && canAnimate() && motion && width != m_borderWidth)
            button::animate(m_borderWidthMotion, motion, m_borderWidth, width);
        else
            applyBorder(width, m_borderColor);
    }
    if (m_targetBorderColor != color) {
        m_targetBorderColor = color;
        m_borderColorMotion.stop();
        auto *motion = Appearance::token("animation.expressiveEffects").value<QObject *>();
        if (m_animateBorder && canAnimate() && motion && color != m_borderColor)
            button::animate(m_borderColorMotion, motion, m_borderColor, color);
        else
            applyBorder(m_borderWidth, color);
    }
}

void ButtonSurface::applyBorder(qreal width, const QColor &color)
{
    if (m_borderWidth == width && m_borderColor == color)
        return;
    m_borderWidth = width;
    m_borderColor = color;
    update();
    emit borderChanged();
}

void ButtonSurface::paint(QPainter *painter)
{
    paintContainer(painter, boundingRect(), m_corners, m_color, m_borderWidth, m_borderColor);
}

QColor ButtonSurface::stateLayerColor() const { return m_state->color(); }
void ButtonSurface::setStateLayerColor(const QColor &color) { m_state->setColor(color); }
QColor ButtonSurface::rippleColor() const { return m_ripple->color(); }
void ButtonSurface::setRippleColor(const QColor &color) { m_ripple->setColor(color); }

QColor ButtonSurface::focusIndicatorColor() const
{
    return m_focusColor.isValid() ? m_focusColor : ThemeController::instance()->colors()->secondary();
}

void ButtonSurface::setFocusIndicatorColor(const QColor &color)
{
    if (m_focusColor == color)
        return;
    m_focusColor = color;
    updateFocusRing();
}

void ButtonSurface::updateFocusRing()
{
    const qreal thickness = m_tokens ? m_tokens->property("focusThickness").toReal() : 0;
    const qreal offset = m_tokens ? m_tokens->property("focusOffset").toReal() : 0;
    const bool focused = m_control->visualFocus();
    const qreal outset = focused ? offset + thickness : 0;
    if (m_outset != outset) {
        m_outset = outset;
        emit focusOutsetChanged();
    }
    m_focus->setVisible(m_control->isEnabled() && focused && thickness > 0);
    const auto resolved = focusIndicatorColor();
    if (m_resolvedFocusColor != resolved) {
        m_resolvedFocusColor = resolved;
        emit focusIndicatorColorChanged();
    }
    m_focus->setStroke(thickness, resolved);
    m_focus->setPosition({-outset, -outset});
    m_focus->setSize(size() + QSizeF(2 * outset, 2 * outset));
}

void ButtonSurface::updateInteraction()
{
    updateFocusRing();
    m_state->setEnabled(m_control->isEnabled());
    m_state->setHovered(m_control->hovered());
    m_state->setFocused(m_control->visualFocus());
    const bool active = m_valid && m_control->isEnabled() && m_control->isVisible();
    m_ripple->setEnabled(active);
    if (!active)
        m_ripple->clear();
}

void ButtonSurface::updateRipple()
{
    if (!m_control->down()) {
        m_ripple->finish();
        return;
    }
    if (m_ripple->isEnabled()) {
        m_ripple->startAt(qBound<qreal>(0, m_control->pressX() - x(), qMax<qreal>(0, width())),
                          qBound<qreal>(0, m_control->pressY() - y(), qMax<qreal>(0, height())));
    }
}

void ButtonSurface::setTargetShape(const QVariant &spec)
{
    const auto value = button::value(spec);
    if (m_shape.get() == value)
        return;
    if (m_shape.object())
        disconnect(m_shape.object(), nullptr, this, SLOT(resolveCorners()));
    m_shape.set(m_control, value);
    if (auto *object = m_shape.object()) {
        connect(object, SIGNAL(destroyed(QObject*)), this, SLOT(resolveCorners()));
        for (const auto *key : {"radius", "topStart", "topEnd", "bottomStart", "bottomEnd",
                                "topLeft", "topRight", "bottomLeft", "bottomRight"})
            QQmlProperty(object, QString::fromLatin1(key)).connectNotifySignal(this, SLOT(resolveCorners()));
    }
    resolveCorners();
    emit targetShapeChanged();
}

void ButtonSurface::resolveCorners()
{
    const qreal limit = qMax<qreal>(0, qMin(width(), height()) / 2);
    const auto shape = m_shape.get().toMap();
    const auto property = [&](const char *name) {
        return m_shape.object() ? m_shape.object()->property(name) : shape.value(QString::fromLatin1(name));
    };
    const auto corner = [&](const char *logical, const char *absolute) {
        QVariant v = property(logical);
        if (!v.isValid())
            v = property(absolute);
        if (!v.isValid())
            v = property("radius");
        const qreal r = v.isValid() ? v.toReal() : m_shape.get().toReal();
        return r >= 9000 ? limit : qBound<qreal>(0, r, limit);
    };
    const bool rtl = mirrored();
    const button::Corners target{corner(rtl ? "topEnd" : "topStart", "topLeft"),
                                  corner(rtl ? "topStart" : "topEnd", "topRight"),
                                  corner(rtl ? "bottomStart" : "bottomEnd", "bottomRight"),
                                  corner(rtl ? "bottomEnd" : "bottomStart", "bottomLeft")};
    if (m_to != target) {
        m_cornerMotion.stop();
        m_from = m_corners;
        m_to = target;
        if (canAnimate() && m_motion && m_from != target) {
            applyCorners(0);
            button::animate(m_cornerMotion, m_motion, 0.0, 1.0);
            return;
        }
    }
    applyCorners(m_cornerMotion.state() == QAbstractAnimation::Running ? m_cornerMotion.currentValue().toReal() : 1);
}

void ButtonSurface::applyCorners(qreal progress)
{
    const qreal limit = qMax<qreal>(0, qMin(width(), height()) / 2);
    button::Corners current;
    for (size_t i = 0; i < current.size(); ++i) {
        const qreal r = progress == 1 ? m_to[i] : m_from[i] + progress * (m_to[i] - m_from[i]);
        current[i] = qBound<qreal>(0, r, limit);
    }
    if (m_corners == current)
        return;
    m_corners = current;
    const auto sync = [this](auto *overlay) {
        overlay->setTopLeftRadius(topLeftRadius());
        overlay->setTopRightRadius(topRightRadius());
        overlay->setBottomRightRadius(bottomRightRadius());
        overlay->setBottomLeftRadius(bottomLeftRadius());
    };
    sync(m_state);
    sync(m_ripple);
    update();
    emit cornersChanged();
}

qreal ButtonSurface::radius() const { return *std::max_element(m_corners.begin(), m_corners.end()); }

void ButtonSurface::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickPaintedItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() == oldGeometry.size())
        return;
    m_state->setSize(size());
    m_ripple->setSize(size());
    updateFocusRing();
    if (qMin(geometry.width(), geometry.height()) != qMin(oldGeometry.width(), oldGeometry.height()))
        resolveCorners();
}

} // namespace md3e

#include "ButtonSurface.moc"
