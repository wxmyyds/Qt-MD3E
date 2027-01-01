#include "IconButtonContent.h"

#include "../Button/ButtonStyle.h"
#include "../Button/ButtonSurface.h"
#include "../Button/ButtonToggle.h"
#include "../IconButtonColors/IconButtonColors.h"
#include "../IconButtonDefaults/IconButtonDefaults.h"
#include "../IconToggleButtonColors/IconToggleButtonColors.h"
#include "Appearance.h"

namespace md3e {

IconButtonContent::IconButtonContent(ButtonInput *input, ButtonToggle *toggle, Variant variant)
    : ButtonRow(input, Layout::Centered), m_input(input), m_toggle(toggle),
      m_owner(toggle ? static_cast<QQuickItem *>(toggle) : input), m_variant(variant)
{
    auto *surface = m_input->background();
    surface->setTokens(Appearance::instance()->iconButton());
    surface->setObjectName(toggle ? QStringLiteral("iconToggleButtonSurface") : QStringLiteral("iconButtonSurface"));
    connect(surface, &ButtonSurface::targetShapeChanged, this, &IconButtonContent::targetShapeChanged);
    connect(m_owner, &QQuickItem::parentChanged, this, &IconButtonContent::updateAncestors);
    connect(m_owner, &QQuickItem::enabledChanged, this, &IconButtonContent::updateState);
    connect(m_input, &QQuickItem::widthChanged, this, &IconButtonContent::layoutSurface);
    connect(m_input, &QQuickItem::heightChanged, this, &IconButtonContent::layoutSurface);
    connect(m_input, &ButtonInput::downChanged, this, &IconButtonContent::updateShape);
    if (m_toggle)
        connect(m_toggle, &ButtonToggle::checkedChanged, this, &IconButtonContent::updateState);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &IconButtonContent::refresh);
}

void IconButtonContent::initialize()
{
    m_input->background()->setReady(false);
    setDefaultColors();
    refresh();
    m_input->background()->setReady(true);
}

void IconButtonContent::refresh()
{
    auto &d = button::defaults<IconButtonDefaults>();
    if (!m_explicitShape) {
        switch (m_variant) {
        case Variant::Standard: applyShape(d.standardShape()); break;
        case Variant::Filled: applyShape(d.filledShape()); break;
        case Variant::Tonal: applyShape(d.filledTonalShape()); break;
        case Variant::Outlined: applyShape(d.outlinedShape()); break;
        }
    }
    if (!m_explicitSize && m_size != d.smallContainerSize()) {
        m_size = d.smallContainerSize();
        emit containerSizeChanged();
    }
    updateMetrics();
    updateColors();
}

void IconButtonContent::setContainerSize(const QSizeF &size)
{
    m_explicitSize = true;
    if (m_size == size)
        return;
    m_size = size;
    updateMetrics();
    emit containerSizeChanged();
}

void IconButtonContent::updateMetrics()
{
    setMetrics(nullptr, button::defaults<IconButtonDefaults>().iconSizeFor(m_size.height()), 0);
    const qreal target = Appearance::token("iconButton.minimumTarget").toReal();
    const QSizeF minimum = m_size.expandedTo({target, target});
    if (m_minimum != minimum) {
        m_minimum = minimum;
        emit minimumChanged(minimum);
    }
    layoutSurface();
    updateBorder();
}

void IconButtonContent::layoutSurface()
{
    const auto size = m_input->size();
    setSize(size);
    const auto x = qMax<qreal>(0, (size.width() - m_size.width()) / 2);
    const auto y = qMax<qreal>(0, (size.height() - m_size.height()) / 2);
    m_input->setBackgroundInsets({x, y, x, y});
}

void IconButtonContent::setShape(const QVariant &value)
{
    m_explicitShape = true;
    applyShape(button::value(value));
}

void IconButtonContent::applyShape(const QVariant &value)
{
    if (m_shape.get() == value)
        return;
    m_shape.set(m_owner, value);
    updateShape();
    emit shapeChanged();
}

void IconButtonContent::setShapes(QObject *value)
{
    if (m_shapes == value)
        return;
    const bool overloadChanged = bool(m_shapes) != bool(value);
    button::observe(m_shapes, value, {"shape", "pressedShape", "checkedShape"}, this, SLOT(updateShape()));
    m_shapes.set(m_owner, value);
    if (overloadChanged && m_toggle && (m_variant == Variant::Standard || m_variant == Variant::Outlined)) {
        if (!m_explicitColors)
            setDefaultColors();
        updateBorder();
    }
    updateShape();
    emit shapesChanged();
}

QVariant IconButtonContent::targetShape() const { return m_input->background()->targetShape(); }

void IconButtonContent::updateShape()
{
    const char *field = m_owner->isEnabled() && m_input->down() ? "pressedShape"
        : m_toggle && m_toggle->checked() ? "checkedShape" : "shape";
    m_input->background()->setTargetShape(m_shapes ? m_shapes->property(field) : m_shape.get());
}

void IconButtonContent::setDefaultColors()
{
    auto &d = button::defaults<IconButtonDefaults>();
    QObject *next = nullptr;
    if (m_toggle) {
        switch (m_variant) {
        case Variant::Standard:
            next = m_shapes ? d.iconToggleButtonVibrantColors() : d.iconToggleButtonColors();
            break;
        case Variant::Filled: next = d.filledIconToggleButtonColors(); break;
        case Variant::Tonal: next = d.filledTonalIconToggleButtonColors(); break;
        case Variant::Outlined:
            next = m_shapes ? d.outlinedIconToggleButtonVibrantColors() : d.outlinedIconToggleButtonColors();
            break;
        }
    } else {
        switch (m_variant) {
        case Variant::Standard: next = d.iconButtonColors(); break;
        case Variant::Filled: next = d.filledIconButtonColors(); break;
        case Variant::Tonal: next = d.filledTonalIconButtonColors(); break;
        case Variant::Outlined: next = d.outlinedIconButtonColors(); break;
        }
    }
    if (m_colors)
        m_colors->deleteLater();
    applyColors(button::adopt(next, m_owner));
}

void IconButtonContent::setColors(QObject *value)
{
    m_explicitColors = true;
    applyColors(value);
}

void IconButtonContent::applyColors(QObject *value)
{
    if (m_colors == value)
        return;
    button::observe(m_colors, value, {"contentColor", "containerColor", "disabledContentColor", "disabledContainerColor",
                                      "checkedContentColor", "checkedContainerColor"}, this, SLOT(updateColors()));
    button::observe(m_colors, value, {m_toggle ? "_followToolbarColors" : "_followHostContentColor"},
                    this, SLOT(updateAncestors()));
    m_colors.set(m_owner, value);
    updateAncestors();
    emit colorsChanged();
}

void IconButtonContent::updateAncestors()
{
    const bool inherit = m_colors && m_colors->property(m_toggle ? "_followToolbarColors" : "_followHostContentColor").toBool();
    auto *palette = button::colorHost(inherit ? m_owner->parentItem() : nullptr, !m_toggle, m_ancestors, this,
                                      "updateAncestors()", "updateColors()");
    if (m_palette != palette) {
        m_palette = palette;
        emit toolbarChanged();
    }
    updateColors();
}

void IconButtonContent::updateColors()
{
    if (!m_colors)
        return;
    const bool enabled = m_owner->isEnabled();
    const bool checked = m_toggle && m_toggle->checked();
    QColor content, container;
    if (!enabled) {
        content = m_colors->property("disabledContentColor").value<QColor>();
        container = m_colors->property("disabledContainerColor").value<QColor>();
    } else {
        content = m_palette ? m_palette->property(checked ? "selectedContentColor" : "contentColor").value<QColor>()
                            : m_colors->property(checked ? "checkedContentColor" : "contentColor").value<QColor>();
        if (m_toggle && m_palette)
            container = checked ? m_palette->property("selectedContainerColor").value<QColor>() : Qt::transparent;
        else
            container = m_colors->property(checked ? "checkedContainerColor" : "containerColor").value<QColor>();
    }
    if (contentColor() != content) {
        m_input->background()->setStateLayerColor(content);
        m_input->background()->setRippleColor(content);
        setContentColor(content);
    }
    if (m_containerColor != container) {
        m_containerColor = container;
        m_input->background()->setColor(container);
        emit containerColorChanged();
    }
}

void IconButtonContent::setBorder(const QVariant &value)
{
    m_explicitBorder = true;
    applyBorder(button::value(value));
}

void IconButtonContent::applyBorder(const QVariant &value)
{
    if (m_border.get() == value)
        return;
    m_border.set(m_owner, value);
    m_input->background()->setBorderSpec(value);
    emit borderChanged();
}

void IconButtonContent::updateBorder()
{
    if (m_explicitBorder || m_variant != Variant::Outlined)
        return;
    auto &d = button::defaults<IconButtonDefaults>();
    const bool enabled = m_owner->isEnabled();
    if (!m_toggle)
        applyBorder(d.outlinedIconButtonBorder(enabled, m_size.height()));
    else if (m_shapes)
        applyBorder(d.outlinedIconToggleButtonVibrantBorder(enabled, m_toggle->checked(), m_size.height()));
    else
        applyBorder(d.outlinedIconToggleButtonBorder(enabled, m_toggle->checked(), m_size.height()));
}

void IconButtonContent::updateState()
{
    updateShape();
    updateColors();
    updateBorder();
}

} // namespace md3e
