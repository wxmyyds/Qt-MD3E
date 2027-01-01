#include "ToggleButtonBase.h"

#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonRow.h"
#include "../Button/ButtonStyle.h"
#include "../Button/ButtonSurface.h"
#include "../Button/SurfaceShadow.h"
#include "../ElevatedToggleButtonDefaults/ElevatedToggleButtonDefaults.h"
#include "../FilledTonalToggleButtonDefaults/FilledTonalToggleButtonDefaults.h"
#include "../OutlinedToggleButtonDefaults/OutlinedToggleButtonDefaults.h"
#include "../ToggleButtonDefaults/ToggleButtonDefaults.h"
#include "Appearance.h"
#include "ThemeController.h"
#include "Typography.h"

namespace md3e {

class ButtonIconSlot final : public ComponentSlot {
    Q_OBJECT
    Q_PROPERTY(qreal iconSize READ iconSize NOTIFY iconSizeChanged FINAL)

  public:
    using ComponentSlot::ComponentSlot;
    qreal iconSize() const { return m_size; }
    void setIconSize(qreal value)
    {
        if (m_size == value)
            return;
        m_size = value;
        emit iconSizeChanged();
    }

  signals:
    void iconSizeChanged();

  private:
    qreal m_size = 0;
};

ToggleButtonBase::ToggleButtonBase(Variant variant, QQuickItem *parent)
    : ButtonToggle(QStringLiteral("toggleButtonInput"), parent), m_variant(variant),
      m_body(new ButtonRow(input())), m_slot(new ButtonIconSlot(m_body)), m_row(new ButtonRow(m_body)),
      m_shadow(new SurfaceShadow(background()))
{
    background()->setReady(false);
    background()->setObjectName(QStringLiteral("toggleButtonSurface"));
    background()->setShapeMotion(Appearance::token("animation.expressiveFastSpatial").value<QObject *>());
    m_shadow->setObjectName(QStringLiteral("toggleButtonShadow"));
    m_slot->setVisible(false);
    connect(m_slot, &ComponentSlot::itemChanged, this, [this] { m_row->setLeadingItem(m_slot->item()); });
    connect(m_body, &QQuickItem::implicitWidthChanged, this, &ToggleButtonBase::updateLayout);
    connect(m_body, &QQuickItem::implicitHeightChanged, this, &ToggleButtonBase::updateLayout);
    connect(m_row, &ButtonRow::iconSizeChanged, this, &ToggleButtonBase::defaultIconSizeChanged);
    connect(m_row, &ButtonRow::styledItemsChanged, this, &ToggleButtonBase::styledItemsChanged);
    connect(m_row, &ButtonRow::accessibleNameChanged, this, [this] {
        setInferredName(inferredAccessibleName());
        emit inferredAccessibleNameChanged();
    });
    connect(background(), &ButtonSurface::targetShapeChanged, this, &ToggleButtonBase::targetShapeChanged);
    connect(m_shadow, &SurfaceShadow::targetElevationChanged, this, &ToggleButtonBase::targetElevationChanged);
    connect(this, &QQuickItem::parentChanged, this, &ToggleButtonBase::updateElevation);
    connect(this, &ButtonToggle::hoveredChanged, this, &ToggleButtonBase::updateElevation);
    connect(this, &ButtonToggle::visualFocusChanged, this, &ToggleButtonBase::updateElevation);
    connect(this, &ButtonToggle::downChanged, this, &ToggleButtonBase::updateElevation);
    connect(this, &ButtonToggle::downChanged, this, &ToggleButtonBase::updateShape);
    connect(this, &ButtonToggle::mirroredChanged, this, [this] {
        m_body->setMirrored(mirrored());
        m_row->setMirrored(mirrored());
        positionContent();
    });
    const auto updateState = [this] {
        updateShape();
        updateColors();
        updateBorder();
        updateElevation();
    };
    connect(this, &QQuickItem::enabledChanged, this, updateState);
    connect(this, &ButtonToggle::checkedChanged, this, updateState);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ToggleButtonBase::refresh);

    switch (m_variant) {
    case Variant::Filled:
        setColors(button::adopt(button::defaults<ToggleButtonDefaults>().colors(), this));
        setElevation(button::adopt(button::defaults<ToggleButtonDefaults>().elevation(), this));
        break;
    case Variant::Elevated:
        setColors(button::adopt(button::defaults<ElevatedToggleButtonDefaults>().colors(), this));
        setElevation(button::adopt(button::defaults<ElevatedToggleButtonDefaults>().elevation(), this));
        break;
    case Variant::Tonal:
        setColors(button::adopt(button::defaults<FilledTonalToggleButtonDefaults>().colors(), this));
        setElevation(button::adopt(button::defaults<FilledTonalToggleButtonDefaults>().elevation(), this));
        break;
    case Variant::Outlined:
        setColors(button::adopt(button::defaults<OutlinedToggleButtonDefaults>().colors(), this));
        break;
    }
    refresh();
    background()->setReady(true);
}

void ToggleButtonBase::classBegin()
{
    ButtonToggle::classBegin();
    m_row->setReady(false);
    m_body->setReady(false);
}

void ToggleButtonBase::componentComplete()
{
    m_row->setReady(true);
    loadIcon();
    m_body->setReady(true);
    ButtonToggle::componentComplete();
}

QQmlListProperty<QObject> ToggleButtonBase::content() { return m_row->content(); }
QVariantList ToggleButtonBase::styledItems() const { return m_row->styledItems(); }
QString ToggleButtonBase::inferredAccessibleName() const { return m_row->accessibleName(); }
qreal ToggleButtonBase::defaultIconSize() const { return m_row->iconSize(); }
QVariant ToggleButtonBase::targetShape() const { return background()->targetShape(); }
qreal ToggleButtonBase::targetElevation() const { return m_shadow->targetElevation(); }

void ToggleButtonBase::setIcon(QQmlComponent *value)
{
    if (m_icon == value)
        return;
    disconnect(m_iconDestroyed);
    m_icon.set(this, value);
    if (value) {
        m_iconDestroyed = connect(value, &QObject::destroyed, this, [this] {
            m_icon.set(this, nullptr);
            m_slot->setVisible(false);
            updatePadding();
            emit iconChanged();
        });
    }
    if (isComponentComplete())
        loadIcon();
    updatePadding();
    emit iconChanged();
}

void ToggleButtonBase::loadIcon()
{
    m_slot->setVisible(m_icon != nullptr);
    m_slot->setSource(m_icon);
}

void ToggleButtonBase::setColors(ToggleButtonColors *value)
{
    if (m_colors == value)
        return;
    button::observe(m_colors, value, {"containerColor", "contentColor", "disabledContainerColor", "disabledContentColor",
                                      "checkedContainerColor", "checkedContentColor"}, this, SLOT(updateColors()));
    m_colors.set(this, value);
    updateColors();
    emit colorsChanged();
}

void ToggleButtonBase::updateColors()
{
    if (!m_colors)
        return;
    const auto content = !isEnabled() ? m_colors->disabledContentColor()
        : checked() ? m_colors->checkedContentColor() : m_colors->contentColor();
    if (m_contentColor != content) {
        m_contentColor = content;
        background()->setStateLayerColor(content);
        background()->setRippleColor(content);
        m_slot->setContentColor(content);
        m_row->setContentColor(content);
        emit resolvedContentColorChanged();
    }
    const auto container = !isEnabled() ? m_colors->disabledContainerColor()
        : checked() ? m_colors->checkedContainerColor() : m_colors->containerColor();
    if (m_containerColor != container) {
        m_containerColor = container;
        background()->setColor(container);
        emit resolvedContainerColorChanged();
    }
}

void ToggleButtonBase::setShapes(ToggleButtonShapes *value)
{
    m_explicitShapes = true;
    applyShapes(value);
}

void ToggleButtonBase::applyShapes(ToggleButtonShapes *value)
{
    if (m_shapes == value)
        return;
    button::observe(m_shapes, value, {"shape", "pressedShape", "checkedShape"}, this, SLOT(updateShape()));
    m_shapes.set(this, value);
    updateShape();
    emit shapesChanged();
}

void ToggleButtonBase::updateShape()
{
    if (m_shapes) {
        background()->setTargetShape(isEnabled() && down() ? m_shapes->pressedShape()
                                     : checked() ? m_shapes->checkedShape() : m_shapes->shape());
    }
}

void ToggleButtonBase::setElevation(ToggleButtonElevation *value)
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

void ToggleButtonBase::updateElevation()
{
    const bool grouped = parentItem() && parentItem()->property("_isButtonGroup").isValid();
    m_shadow->setSnapWhenDisabled(!isEnabled());
    m_shadow->setTargetElevation(m_elevation && !grouped
        ? m_elevation->resolve(isEnabled(), hovered(), visualFocus(), down()) : 0);
}

void ToggleButtonBase::setBorder(const QVariant &value)
{
    m_explicitBorder = true;
    applyBorder(button::value(value));
}

void ToggleButtonBase::updateBorder()
{
    if (!m_explicitBorder && m_variant == Variant::Outlined)
        applyBorder(button::defaults<OutlinedToggleButtonDefaults>().border(isEnabled(), checked(), m_size));
}

void ToggleButtonBase::applyBorder(const QVariant &value)
{
    if (m_border.get() == value)
        return;
    m_border.set(this, value);
    background()->setBorderSpec(value, true);
    emit borderChanged();
}

void ToggleButtonBase::setContentPadding(const QVariant &value)
{
    m_explicitPadding = true;
    applyPadding(button::value(value));
}

void ToggleButtonBase::updatePadding()
{
    if (!m_explicitPadding)
        applyPadding(button::defaults<ToggleButtonDefaults>().contentPaddingFor(m_size, m_icon != nullptr));
}

void ToggleButtonBase::applyPadding(const QVariant &value)
{
    if (m_padding.get() == value)
        return;
    button::observe(m_padding.object(), value.value<QObject *>(), {"start", "top", "end", "bottom"},
                    this, SLOT(resolvePadding()));
    m_padding.set(this, value);
    resolvePadding();
}

void ToggleButtonBase::resolvePadding()
{
    m_pads = button::padding(m_padding.get());
    updateLayout();
    emit contentPaddingChanged();
}

void ToggleButtonBase::setButtonSize(qreal value)
{
    m_explicitSize = true;
    if (m_size == value)
        return;
    m_size = value;
    updateMetrics();
    emit buttonSizeChanged();
}

void ToggleButtonBase::refresh()
{
    auto &d = button::defaults<ToggleButtonDefaults>();
    if (!m_explicitSize && m_size != d.size()) {
        m_size = d.size();
        emit buttonSizeChanged();
    }
    m_shadow->setTint(ThemeController::instance()->colors()->shadow());
    updateMetrics();
    updateColors();
    updateElevation();
}

void ToggleButtonBase::updateMetrics()
{
    auto &d = button::defaults<ToggleButtonDefaults>();
    const QVariantList inputs{m_size, Appearance::token("button.sizes"), Appearance::token("shapes.full")};
    if (!m_explicitShapes && m_shapeInputs != inputs) {
        m_shapeInputs = inputs;
        auto *next = d.shapesFor(m_size);
        if (m_shapes && next->shape() == m_shapes->shape() && next->checkedShape() == m_shapes->checkedShape()
            && next->pressedShape() == m_shapes->pressedShape()) {
            delete next;
        } else {
            if (m_shapes)
                m_shapes->deleteLater();
            applyShapes(button::adopt(next, this));
        }
    }
    if (m_font != d.textStyleFor(m_size)) {
        m_font = d.textStyleFor(m_size);
        emit defaultFontChanged();
    }
    const qreal icon = d.iconSizeFor(m_size), gap = d.iconSpacingFor(m_size);
    m_slot->setIconSize(icon);
    m_body->setMetrics(nullptr, 0, gap);
    m_row->setMetrics(m_font, icon, gap);
    updateBorder();
    updatePadding();
    updateLayout();
}

void ToggleButtonBase::updateLayout()
{
    const qreal w = m_body->implicitWidth(), h = m_body->implicitHeight();
    const qreal container = qMax(m_size, h + padTop() + padBottom());
    if (m_containerHeight != container) {
        m_containerHeight = container;
        emit containerHeightChanged();
    }
    const qreal minimum = Appearance::token("button.minimumTarget").toReal();
    setImplicitSize(qMax(minimum, w + padStart() + padEnd()), qMax(minimum, container));
    updateMinimum();
    positionContent();
}

void ToggleButtonBase::positionContent()
{
    const qreal inset = qMax<qreal>(0, (height() - m_containerHeight) / 2);
    setBackgroundInsets({0, inset, 0, inset});
    button::positionRow(m_body, size(), m_pads, mirrored());
}

void ToggleButtonBase::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    ButtonToggle::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        positionContent();
}

} // namespace md3e

#include "ToggleButtonBase.moc"
