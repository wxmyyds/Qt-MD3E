#include "InkSurface.h"
#include "../Button/ButtonStyle.h"
#include "../Button/SurfaceShadow.h"
#include "../RippleEffect/RippleEffect.h"
#include "../StateLayer/StateLayer.h"
#include "Appearance.h"
#include "ThemeController.h"

namespace md3e {

InkSurface::InkSurface(bool list, QQuickItem *parent)
    : InkControl(list ? QStringLiteral("listItem") : QStringLiteral("card"), parent),
      m_surface(new InkRect(this, list ? QStringLiteral("listItemSurface") : QStringLiteral("cardSurface"))),
      m_list(list), m_shadow(new SurfaceShadow(m_surface)),
      m_focus(new InkRect(this, list ? QStringLiteral("listItemFocusRing") : QStringLiteral("cardFocusRing")))
{
    m_surface->stackBefore(m_input);
    m_shadow->setObjectName(list ? QStringLiteral("listItemShadow") : QStringLiteral("cardShadow"));
    if (!list)
        m_layer->setObjectName(QStringLiteral("cardStateLayer"));
    m_layer->setParentItem(m_surface);
    m_ripple->setParentItem(m_surface);
    m_ripple->setEnabled(false);
    m_focus->setZ(1);
    connect(m_shadow, &SurfaceShadow::targetElevationChanged, this, &InkSurface::targetElevationChanged);
    connect(&m_fill, &InkMotion::valueChanged, this, [this](const QVariant &v) { m_surface->setColor(v.value<QColor>()); });
    for (auto &motion : m_rounding)
        connect(&motion, &InkMotion::valueChanged, this, &InkSurface::updateCorners);
    connect(this, &QQuickItem::clipChanged, this, &InkSurface::updateCorners);
}

void InkSurface::setOnClick(const QJSValue &value)
{
    if (m_click.strictlyEquals(value))
        return;
    m_click = value;
    updateAction();
    emit onClickChanged();
}

void InkSurface::updateAction() { setInteractive(m_click.isCallable()); }
void InkSurface::activate() { invoke(m_click); }
qreal InkSurface::targetElevation() const { return m_shadow->targetElevation(); }

void InkSurface::updateSurface(const QVariant &shape, const QColor &container, const QColor &ink, qreal elevation)
{
    const auto spec = button::value(shape);
    auto *object = spec.value<QObject *>();
    if (m_shapeObject != object) {
        unobserve(m_shapeObject);
        m_shapeObject = object;
        observe(object);
    }
    const bool animate = m_list && isComponentComplete();
    const qreal limit = qMax<qreal>(0, qMin(width(), height()) / 2);
    const auto corner = [&](const char *logical, const char *physical) {
        QVariant value = spec;
        if (object || spec.canConvert<QVariantMap>()) {
            value = button::field(spec, logical);
            if (!value.isValid())
                value = button::field(spec, physical);
            if (!value.isValid())
                value = button::field(spec, "radius");
        }
        const qreal r = value.toReal();
        return r >= 9000 ? limit : qBound<qreal>(0, r, limit);
    };
    const bool rtl = mirrored();
    const InkRect::Corners corners{corner(rtl ? "topEnd" : "topStart", "topLeft"),
        corner(rtl ? "topStart" : "topEnd", "topRight"), corner(rtl ? "bottomStart" : "bottomEnd", "bottomRight"),
        corner(rtl ? "bottomEnd" : "bottomStart", "bottomLeft")};
    m_surface->setSize(size());
    m_shadow->setTint(ThemeController::instance()->colors()->shadow());
    m_shadow->setSnapWhenDisabled(!isEnabled() || !isComponentComplete());
    m_shadow->setTargetElevation(elevation);
    m_layer->setVisible(interactive() || interactionSource());
    m_layer->setSize(size());
    m_layer->setColor(ink);
    m_ripple->setSize(size());
    m_ripple->setColor(ink);
    m_focus->setVisible(interactive() && focused());
    for (size_t i = 0; i < corners.size(); ++i)
        m_rounding[i].move(corners[i], animate, Appearance::instance()->fastSpatial());
    updateCorners();
    m_fill.move(container, animate, Appearance::token("animation.expressiveEffects").value<QObject *>());
}

void InkSurface::updateCorners()
{
    InkRect::Corners corners, focusCorners;
    const qreal limit = qMax<qreal>(0, qMin(width(), height()) / 2);
    const qreal thickness = Appearance::token(m_list ? "list.focusThickness" : "card.focusThickness").toReal();
    const qreal offset = m_list ? 2 : Appearance::token("card.focusOffset").toReal();
    const qreal margin = m_list || clip() ? offset : -(offset + thickness);
    for (size_t i = 0; i < corners.size(); ++i) {
        corners[i] = qBound<qreal>(0, m_rounding[i].currentValue().toReal(), limit);
        focusCorners[i] = qMax<qreal>(0, corners[i] - margin);
    }
    m_surface->setCorners(corners);
    m_shadow->setCorners(corners);
    m_layer->setTopLeftRadius(corners[0]);
    m_layer->setTopRightRadius(corners[1]);
    m_layer->setBottomRightRadius(corners[2]);
    m_layer->setBottomLeftRadius(corners[3]);
    m_ripple->setTopLeftRadius(corners[0]);
    m_ripple->setTopRightRadius(corners[1]);
    m_ripple->setBottomRightRadius(corners[2]);
    m_ripple->setBottomLeftRadius(corners[3]);
    m_focus->setPosition({margin, margin});
    m_focus->setSize({qMax<qreal>(0, width() - 2 * margin), qMax<qreal>(0, height() - 2 * margin)});
    m_focus->setCorners(focusCorners);
    m_focus->border()->set(thickness, ThemeController::instance()->colors()->secondary());
}

} // namespace md3e
