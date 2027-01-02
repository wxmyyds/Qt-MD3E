#include "CardBase.h"
#include "CardColumn.h"
#include "CardDefaults.h"
#include "../Button/ButtonStyle.h"
#include "Appearance.h"

namespace md3e {

CardBase::CardBase(Variant variant, QQuickItem *parent)
    : InkSurface(false, parent), m_variant(variant), m_column(new CardColumn(this))
{
    auto &defaults = *CardDefaults::instance();
    m_colors.set(this, button::adopt(createColors(), this));
    m_elevation.set(this, button::adopt(variant == Elevated ? defaults.elevatedCardElevation()
        : variant == Outlined ? defaults.outlinedCardElevation() : defaults.cardElevation(), this));
    observe(m_colors);
    observe(m_elevation);
    connect(m_column, &QQuickItem::implicitWidthChanged, this, &CardBase::refresh);
    connect(m_column, &QQuickItem::implicitHeightChanged, this, &CardBase::refresh);
    connect(m_column, &CardColumn::labelChanged, this, &CardBase::refresh);
    refresh();
}

void CardBase::classBegin()
{
    InkSurface::classBegin();
    m_column->apply(m_contentColor, mirrored(), false);
}

QQmlListProperty<QObject> CardBase::content() { return m_column->content(); }

void CardBase::setShape(const QVariant &value)
{
    m_explicitShape = true;
    const auto spec = button::value(value);
    if (shape() != spec) {
        disconnect(m_shapeDestroyed);
        m_shape.set(this, spec);
        if (auto *object = m_shape.object()) {
            m_shapeDestroyed = connect(object, &QObject::destroyed, this, [this] {
                refresh();
                emit shapeChanged();
            });
        }
        refresh();
        emit shapeChanged();
    }
}

void CardBase::setBorder(const QVariant &value)
{
    m_explicitBorder = true;
    const auto spec = button::value(value);
    if (border() != spec) {
        disconnect(m_borderDestroyed);
        unobserve(m_border.object());
        m_border.set(this, spec);
        observe(m_border.object());
        if (auto *object = m_border.object()) {
            m_borderDestroyed = connect(object, &QObject::destroyed, this, [this] {
                refresh();
                emit borderChanged();
            });
        }
        refresh();
        emit borderChanged();
    }
}

CardColors *CardBase::createColors() const
{
    auto *defaults = CardDefaults::instance();
    return m_variant == Elevated ? defaults->elevatedCardColors()
        : m_variant == Outlined ? defaults->outlinedCardColors() : defaults->cardColors();
}

void CardBase::setColors(CardColors *value)
{
    if (m_colors == value)
        return;
    unobserve(m_colors);
    m_colors.set(this, value);
    observe(m_colors);
    refresh();
    emit colorsChanged();
}

void CardBase::setElevation(CardElevation *value)
{
    if (m_elevation == value)
        return;
    unobserve(m_elevation);
    m_elevation.set(this, value);
    observe(m_elevation);
    refresh();
    emit elevationChanged();
}

void CardBase::updateVisuals()
{
    if (!m_colors)
        return;
    const auto container = isEnabled() ? m_colors->containerColor() : m_colors->disabledContainerColor();
    const auto content = isEnabled() ? m_colors->contentColor() : m_colors->disabledContentColor();
    if (m_contentColor != content || m_containerColor != container) {
        m_contentColor = content;
        m_containerColor = container;
        emit resolvedColorsChanged();
    }
    const auto radius = Appearance::token("card.radius");
    if (!m_explicitShape && radius != shape()) {
        m_shape.set(this, radius);
        emit shapeChanged();
    }
    if (!m_explicitBorder && m_variant == Outlined) {
        const QVariant stroke = CardDefaults::instance()->outlinedCardBorder(isEnabled());
        if (border() != stroke) {
            m_border.set(this, stroke);
            emit borderChanged();
        }
    }
    const auto spec = border();
    const auto stroke = button::field(spec, "color").value<QColor>();
    m_surface->border()->set(button::field(spec, "width").toReal(), stroke.isValid() ? stroke : QColor(Qt::transparent));
    m_column->apply(content, mirrored(), isComponentComplete());
    const qreal target = interactive() ? Appearance::token("card.minimumTarget").toReal() : 0;
    const QSizeF minimum(target, target);
    setMetrics(minimum.expandedTo({m_column->implicitWidth(), m_column->implicitHeight()}), minimum);
    m_column->setSize(size());
    setSemantics(QAccessible::Button, false, false, QAccessible::Grouping, m_column->label());
    const qreal elevation = m_elevation ? m_elevation->resolve(interactive() || interactionSource(), isEnabled(),
                                                               hovered(), focused(), pressed(), dragged()) : 0;
    updateSurface(shape(), container, content, elevation);
}

} // namespace md3e
