#include "ButtonBase.h"

#include "../ButtonDefaults/ButtonDefaults.h"
#include "Appearance.h"
#include "ButtonRow.h"
#include "ButtonStyle.h"
#include "ButtonSurface.h"
#include "SurfaceShadow.h"
#include "ThemeController.h"
#include "Typography.h"

namespace md3e {

ButtonBase::ButtonBase(Variant variant, QQuickItem *parent)
    : ButtonInput(parent), m_variant(variant), m_content(new QQuickItem(this)),
      m_row(new ButtonRow(m_content)), m_shadow(new SurfaceShadow(background()))
{
    background()->setReady(false);
    m_shadow->setObjectName(QStringLiteral("buttonShadow"));
    connect(this, &ButtonInput::clicked, this, [this] { button::invoke(this, m_callback); });
    connect(this, &ButtonInput::hoveredChanged, this, &ButtonBase::updateElevation);
    connect(this, &ButtonInput::visualFocusChanged, this, &ButtonBase::updateElevation);
    connect(this, &ButtonInput::downChanged, this, &ButtonBase::updateShape);
    connect(this, &ButtonInput::downChanged, this, &ButtonBase::updateElevation);
    connect(this, &ButtonInput::mirroredChanged, this, [this] {
        m_row->setMirrored(mirrored());
        positionContent();
    });
    connect(this, &QQuickItem::parentChanged, this, &ButtonBase::updateAncestors);
    connect(this, &QQuickItem::enabledChanged, this, [this] {
        updateColors();
        updateElevation();
        updateShape();
        updateBorder();
    });
    connect(background(), &ButtonSurface::targetShapeChanged, this, &ButtonBase::targetShapeChanged);
    connect(m_shadow, &SurfaceShadow::targetElevationChanged, this, &ButtonBase::targetElevationChanged);
    connect(m_row, &ButtonRow::styledItemsChanged, this, &ButtonBase::styledItemsChanged);
    connect(m_row, &ButtonRow::iconSizeChanged, this, &ButtonBase::defaultIconSizeChanged);
    connect(m_row, &ButtonRow::accessibleNameChanged, this, [this] {
        setAccessibleName(inferredAccessibleName());
        emit inferredAccessibleNameChanged();
    });
    connect(m_row, &QQuickItem::implicitWidthChanged, this, &ButtonBase::updateLayout);
    connect(m_row, &QQuickItem::implicitHeightChanged, this, &ButtonBase::updateLayout);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ButtonBase::refresh);

    auto &d = button::defaults<ButtonDefaults>();
    switch (m_variant) {
    case Variant::Filled:
        setColors(button::adopt(d.buttonColors(), this));
        setElevation(button::adopt(d.buttonElevation(), this));
        break;
    case Variant::Elevated:
        setColors(button::adopt(d.elevatedButtonColors(), this));
        setElevation(button::adopt(d.elevatedButtonElevation(), this));
        break;
    case Variant::Tonal:
        setColors(button::adopt(d.filledTonalButtonColors(), this));
        setElevation(button::adopt(d.filledTonalButtonElevation(), this));
        break;
    case Variant::Outlined:
        setColors(button::adopt(d.outlinedButtonColors(), this));
        break;
    case Variant::Text:
        m_toolbar = true;
        setColors(button::adopt(d.textButtonColors(), this));
        break;
    }
    refresh();
    updateAncestors();
    background()->setReady(true);
}

void ButtonBase::classBegin()
{
    ButtonInput::classBegin();
    m_row->setReady(false);
}

void ButtonBase::componentComplete()
{
    updateAncestors();
    m_row->setReady(true);
    ButtonInput::componentComplete();
}

void ButtonBase::refresh()
{
    auto &d = button::defaults<ButtonDefaults>();
    if (!m_explicitWidth && m_minWidth != d.minWidth()) {
        m_minWidth = d.minWidth();
        emit minContainerWidthChanged();
    }
    if (!m_explicitHeight && m_minHeight != d.minHeight()) {
        m_minHeight = d.minHeight();
        emit minContainerHeightChanged();
    }
    if (!m_explicitShape) {
        switch (m_variant) {
        case Variant::Filled: applyShape(d.shape()); break;
        case Variant::Elevated: applyShape(d.elevatedShape()); break;
        case Variant::Tonal: applyShape(d.filledTonalShape()); break;
        case Variant::Outlined: applyShape(d.outlinedShape()); break;
        case Variant::Text: applyShape(d.textShape()); break;
        }
    }
    m_shadow->setTint(ThemeController::instance()->colors()->shadow());
    updateMetrics();
    updateBorder();
    updateColors();
    updateElevation();
}

void ButtonBase::setOnClick(const QJSValue &value)
{
    if (m_callback.strictlyEquals(value))
        return;
    m_callback = value;
    emit onClickChanged();
}

QQmlListProperty<QObject> ButtonBase::content() { return m_row->content(); }
QVariantList ButtonBase::styledItems() const { return m_row->styledItems(); }
QString ButtonBase::inferredAccessibleName() const { return m_row->accessibleName(); }
qreal ButtonBase::defaultIconSize() const { return m_row->iconSize(); }
QVariant ButtonBase::targetShape() const { return background()->targetShape(); }
qreal ButtonBase::targetElevation() const { return m_shadow->targetElevation(); }
ButtonShapes *ButtonBase::shapes() const { return m_shapes; }
ButtonColors *ButtonBase::colors() const { return m_colors; }
ButtonElevation *ButtonBase::elevation() const { return m_elevation; }

void ButtonBase::setShape(const QVariant &value)
{
    m_explicitShape = true;
    applyShape(button::value(value));
}

void ButtonBase::applyShape(const QVariant &value)
{
    if (m_shape.get() == value)
        return;
    m_shape.set(this, value);
    updateShape();
    emit shapeChanged();
}

void ButtonBase::setShapes(ButtonShapes *value)
{
    if (m_shapes == value)
        return;
    button::observe(m_shapes, value, {"shape", "pressedShape"}, this, SLOT(updateShape()));
    m_shapes.set(this, value);
    updateShape();
    updateMetrics();
    emit shapesChanged();
}

void ButtonBase::updateShape()
{
    background()->setTargetShape(m_shapes ? (isEnabled() && down() ? m_shapes->pressedShape() : m_shapes->shape())
                                          : m_shape.get());
}

void ButtonBase::setColors(ButtonColors *value)
{
    if (m_colors == value)
        return;
    button::observe(m_colors, value, {"containerColor", "contentColor", "disabledContainerColor", "disabledContentColor"},
                    this, SLOT(updateColors()));
    m_colors.set(this, value);
    updateColors();
    emit colorsChanged();
}

void ButtonBase::setUseToolbarContentColor(bool value)
{
    if (value == m_toolbar)
        return;
    m_toolbar = value;
    updateAncestors();
    emit useToolbarContentColorChanged();
}

void ButtonBase::updateAncestors()
{
    m_palette = button::colorHost(m_toolbar ? parentItem() : nullptr, false, m_ancestors, this,
                                  "updateAncestors()", "updateColors()");
    updateColors();
    updateElevation();
}

void ButtonBase::updateColors()
{
    if (!m_colors)
        return;
    const auto content = !isEnabled() ? m_colors->disabledContentColor()
        : m_palette ? m_palette->property("contentColor").value<QColor>() : m_colors->contentColor();
    if (m_contentColor != content) {
        m_contentColor = content;
        background()->setStateLayerColor(content);
        background()->setRippleColor(content);
        m_row->setContentColor(content);
        emit resolvedContentColorChanged();
    }
    const auto container = isEnabled() ? m_colors->containerColor() : m_colors->disabledContainerColor();
    if (m_containerColor != container) {
        m_containerColor = container;
        background()->setColor(container);
        emit resolvedContainerColorChanged();
    }
}

void ButtonBase::setElevation(ButtonElevation *value)
{
    if (m_elevation == value)
        return;
    button::observe(m_elevation, value,
                    {"defaultElevation", "hoveredElevation", "focusedElevation", "pressedElevation", "disabledElevation"},
                    this, SLOT(updateElevation()));
    m_elevation.set(this, value);
    updateElevation();
    emit elevationChanged();
}

void ButtonBase::updateElevation()
{
    const bool grouped = parentItem() && parentItem()->property("_isButtonGroup").isValid();
    m_shadow->setSnapWhenDisabled(!isEnabled());
    m_shadow->setTargetElevation(m_elevation && !grouped
        ? m_elevation->resolve(isEnabled(), hovered(), visualFocus(), down()) : 0);
}

void ButtonBase::setBorder(const QVariant &value)
{
    m_explicitBorder = true;
    applyBorder(button::value(value));
}

void ButtonBase::updateBorder()
{
    if (!m_explicitBorder && m_variant == Variant::Outlined)
        applyBorder(button::defaults<ButtonDefaults>().outlinedButtonBorder(isEnabled(), qMax(m_minHeight, height())));
}

void ButtonBase::applyBorder(const QVariant &value)
{
    if (m_border.get() == value)
        return;
    m_border.set(this, value);
    background()->setBorderSpec(value);
    emit borderChanged();
}

void ButtonBase::setContentPadding(const QVariant &value)
{
    m_explicitPadding = true;
    applyPadding(button::value(value));
}

void ButtonBase::updatePadding()
{
    if (m_explicitPadding)
        return;
    auto &d = button::defaults<ButtonDefaults>();
    if (m_shapes)
        applyPadding(d.contentPaddingFor(m_minHeight));
    else
        applyPadding(m_variant == Variant::Text ? d.textButtonContentPadding() : d.contentPadding());
}

void ButtonBase::applyPadding(const QVariant &value)
{
    if (m_padding.get() == value)
        return;
    button::observe(m_padding.object(), value.value<QObject *>(), {"start", "top", "end", "bottom"},
                    this, SLOT(resolvePadding()));
    m_padding.set(this, value);
    resolvePadding();
}

void ButtonBase::resolvePadding()
{
    m_pads = button::padding(m_padding.get());
    updateLayout();
    emit contentPaddingChanged();
}

void ButtonBase::setMinContainerWidth(qreal value)
{
    m_explicitWidth = true;
    if (m_minWidth == value)
        return;
    m_minWidth = value;
    updateLayout();
    emit minContainerWidthChanged();
}

void ButtonBase::setMinContainerHeight(qreal value)
{
    m_explicitHeight = true;
    if (m_minHeight == value)
        return;
    m_minHeight = value;
    updateMetrics();
    updateBorder();
    emit minContainerHeightChanged();
}

void ButtonBase::updateMetrics()
{
    auto &d = button::defaults<ButtonDefaults>();
    QObject *font = m_shapes ? d.textStyleFor(m_minHeight) : Typography::instance()->labelLarge();
    if (m_font != font) {
        m_font = font;
        emit defaultFontChanged();
    }
    m_row->setMetrics(font, m_shapes ? d.iconSizeFor(m_minHeight) : d.iconSize(),
                      m_shapes ? d.iconSpacingFor(m_minHeight) : d.iconSpacing());
    updatePadding();
    updateLayout();
}

void ButtonBase::updateLayout()
{
    const qreal w = m_row->implicitWidth(), h = m_row->implicitHeight();
    m_content->setImplicitWidth(w);
    m_content->setImplicitHeight(h);
    const qreal container = qMax(m_minHeight, h + padTop() + padBottom());
    if (m_containerHeight != container) {
        m_containerHeight = container;
        emit containerHeightChanged();
    }
    const qreal minimum = Appearance::token("button.minimumTarget").toReal();
    setImplicitSize(qMax(minimum, qMax(m_minWidth, w + padStart() + padEnd())), qMax(minimum, container));
    setLayoutMinimum({implicitWidth(), implicitHeight()});
    positionContent();
}

void ButtonBase::positionContent()
{
    const qreal inset = qMax<qreal>(0, (height() - m_containerHeight) / 2);
    setBackgroundInsets({0, inset, 0, inset});
    m_content->setSize(size());
    button::positionRow(m_row, size(), m_pads, mirrored());
}

void ButtonBase::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    ButtonInput::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size()) {
        positionContent();
        if (geometry.height() != oldGeometry.height())
            updateBorder();
    }
}

} // namespace md3e
