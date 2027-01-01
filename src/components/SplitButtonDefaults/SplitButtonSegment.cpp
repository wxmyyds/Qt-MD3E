#include "SplitButtonSegment.h"

#include "SplitButtonDefaults.h"
#include "SplitButtonStyle.h"
#include "../Button/ButtonDrawing.h"
#include "../Button/ButtonInput.h"
#include "../Button/ButtonRow.h"
#include "../Button/ButtonStyle.h"
#include "../Button/ButtonSurface.h"
#include "../Button/SurfaceShadow.h"
#include "../ButtonDefaults/ButtonDefaults.h"
#include "InteractionTokens.h"

#include <QPainter>
#include <QQmlContext>
#include <QScopedPointer>

namespace md3e {
namespace {

class ActiveOverlay final : public QQuickPaintedItem {
  public:
    explicit ActiveOverlay(ButtonSurface *surface) : QQuickPaintedItem(surface), m_surface(surface)
    {
        setObjectName(surface->objectName() + QStringLiteral("ActiveOverlay"));
        setVisible(false);
        setOpacity(InteractionTokens::pressedStateLayerOpacity());
        const auto resize = [this] { setSize(m_surface->size()); };
        connect(surface, &QQuickItem::widthChanged, this, resize);
        connect(surface, &QQuickItem::heightChanged, this, resize);
        connect(surface, &ButtonSurface::cornersChanged, this, [this] { update(); });
        connect(surface, &ButtonSurface::stateLayerColorChanged, this, [this] { update(); });
        resize();
    }

    void paint(QPainter *painter) override
    {
        painter->setRenderHint(QPainter::Antialiasing);
        painter->fillPath(button::outline(boundingRect(), m_surface->corners()), m_surface->stateLayerColor());
    }

  private:
    ButtonSurface *const m_surface;
};

ButtonColors *segmentColors(ButtonColors *(ButtonDefaults::*factory)(const QVariantMap &) const)
{
    const auto make = [factory] { return (ButtonDefaults::instance()->*factory)({}); };
    const auto palette = [](const ButtonColors *colors) {
        return QVariantMap{{QStringLiteral("containerColor"), colors->containerColor()},
                           {QStringLiteral("contentColor"), colors->contentColor()},
                           {QStringLiteral("disabledContainerColor"), colors->disabledContainerColor()},
                           {QStringLiteral("disabledContentColor"), colors->disabledContentColor()}};
    };
    auto *result = make();
    splitbutton::followDefaults(result, palette(result), [make, palette] {
        const QScopedPointer<ButtonColors> current(make());
        return palette(current.data());
    });
    return result;
}

} // namespace

// ButtonInput owns keyboard, touch, hover, ripple and focus handling. Its
// parser hooks run with the scope's context only when the scope came from QML.
class SplitButtonSegment::Input final : public ButtonInput {
  public:
    using ButtonInput::ButtonInput;
    using ButtonInput::classBegin;
    using ButtonInput::componentComplete;
    using ButtonInput::setAccessibleName;
    using ButtonInput::setAccessibleRole;
    using ButtonInput::setBackgroundInsets;
};

SplitButtonSegment::SplitButtonSegment(Variant variant, bool trailing, QQuickItem *parent)
    : QQuickItem(parent), m_variant(variant), m_trailing(trailing)
{
    setFlag(ItemIsFocusScope);
    m_input = new Input(this);
    m_input->setFocus(true);
    m_input->setEnabled(isVisible());
    background()->setReady(false);
    const auto prefix = trailing ? QStringLiteral("splitTrailing") : QStringLiteral("splitLeading");
    m_input->setObjectName(prefix + QStringLiteral("Input"));
    background()->setObjectName(prefix + QStringLiteral("Surface"));
    m_row = new ButtonRow(m_input);
    m_shadow = new SurfaceShadow(background());
    m_shadow->setObjectName(prefix + QStringLiteral("Shadow"));
    if (trailing) {
        m_overlay = new ActiveOverlay(background());
        connect(background(), &ButtonSurface::cornersChanged, this, &SplitButtonSegment::positionRow);
    }

    connect(m_input, &ButtonInput::interactionSourceChanged, this, &SplitButtonSegment::interactionSourceChanged);
    connect(m_input, &ButtonInput::hoveredChanged, this, &SplitButtonSegment::hoveredChanged);
    connect(m_input, &ButtonInput::visualFocusChanged, this, &SplitButtonSegment::visualFocusChanged);
    connect(m_input, &ButtonInput::downChanged, this, &SplitButtonSegment::downChanged);
    connect(m_input, &ButtonInput::mirroredChanged, this, [this] {
        m_row->setMirrored(m_input->mirrored());
        positionRow();
    });
    connect(m_input, &ButtonInput::clicked, this, [this] {
        if (m_onCheckedChange.isCallable())
            button::invoke(this, m_onCheckedChange, {QJSValue(!m_checked)});
        else
            button::invoke(this, m_onClick);
    });
    connect(this, &SplitButtonSegment::hoveredChanged, this, &SplitButtonSegment::updateElevation);
    connect(this, &SplitButtonSegment::visualFocusChanged, this, &SplitButtonSegment::updateElevation);
    connect(this, &SplitButtonSegment::downChanged, this, &SplitButtonSegment::updateElevation);
    connect(this, &SplitButtonSegment::downChanged, this, &SplitButtonSegment::updateShape);
    connect(this, &QQuickItem::visibleChanged, this, [this] { m_input->setEnabled(isVisible()); });
    connect(this, &QQuickItem::enabledChanged, this, [this] {
        updateColors();
        updateSelection();
        updateElevation();
        updateBorder();
    });
    connect(m_row, &ButtonRow::accessibleNameChanged, this, &SplitButtonSegment::updateAccessibleName);
    connect(m_row, &QQuickItem::implicitWidthChanged, this, &SplitButtonSegment::updateLayout);
    connect(m_row, &QQuickItem::implicitHeightChanged, this, &SplitButtonSegment::updateLayout);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SplitButtonSegment::refresh);

    auto &buttons = button::defaults<ButtonDefaults>();
    switch (variant) {
    case Variant::Filled:
        setColors(button::adopt(segmentColors(&ButtonDefaults::buttonColors), this));
        setElevation(button::adopt(buttons.buttonElevation(), this));
        break;
    case Variant::Tonal:
        setColors(button::adopt(segmentColors(&ButtonDefaults::filledTonalButtonColors), this));
        setElevation(button::adopt(buttons.filledTonalButtonElevation(), this));
        break;
    case Variant::Outlined:
        setColors(button::adopt(segmentColors(&ButtonDefaults::outlinedButtonColors), this));
        break;
    case Variant::Elevated:
        setColors(button::adopt(segmentColors(&ButtonDefaults::elevatedButtonColors), this));
        setElevation(button::adopt(buttons.elevatedButtonElevation(), this));
        break;
    }
    refresh();
    background()->setReady(true);
}

SplitButtonSegment::~SplitButtonSegment()
{
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_input, nullptr, this, nullptr);
    disconnect(m_row, nullptr, this, nullptr);
    disconnect(background(), nullptr, this, nullptr);
}

void SplitButtonSegment::classBegin()
{
    QQuickItem::classBegin();
    m_input->classBegin();
    m_row->setReady(false);
}

void SplitButtonSegment::componentComplete()
{
    QQuickItem::componentComplete();
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlEngine::setContextForObject(m_input, context);
        QQmlProperty::write(this, QStringLiteral("Accessible.ignored"), true, context);
        QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
        QQmlProperty(this, QStringLiteral("Accessible.name"), context)
            .connectNotifySignal(this, SLOT(updateAccessibleName()));
    }
    m_row->setReady(true);
    updateAccessibleName();
    updateSelection();
    updateLayout();
    m_input->componentComplete();
}

QObject *SplitButtonSegment::interactionSource() const { return m_input->interactionSource(); }
void SplitButtonSegment::setInteractionSource(QObject *value) { m_input->setInteractionSource(value); }
QQmlListProperty<QObject> SplitButtonSegment::content() { return m_row->content(); }
bool SplitButtonSegment::hovered() const { return m_input->hovered(); }
QQuickItem *SplitButtonSegment::backgroundItem() const { return m_input->backgroundItem(); }
ButtonSurface *SplitButtonSegment::background() const { return m_input->background(); }
bool SplitButtonSegment::down() const { return m_input->down(); }
bool SplitButtonSegment::visualFocus() const { return m_input->visualFocus(); }

void SplitButtonSegment::setOnClick(const QJSValue &value)
{
    if (m_onClick.strictlyEquals(value))
        return;
    m_onClick = value;
    emit onClickChanged();
}

void SplitButtonSegment::setChecked(bool value)
{
    if (m_checked == value)
        return;
    m_checked = value;
    updateSelection();
    emit checkedChanged();
}

void SplitButtonSegment::setOnCheckedChange(const QJSValue &value)
{
    if (m_onCheckedChange.strictlyEquals(value))
        return;
    m_onCheckedChange = value;
    updateSelection();
    emit onCheckedChangeChanged();
}

void SplitButtonSegment::updateAccessibleName()
{
    QString name;
    if (auto *context = qmlContext(this); context && context->isValid())
        name = QQmlProperty::read(this, QStringLiteral("Accessible.name"), context).toString();
    m_input->setAccessibleName(name.isEmpty() ? m_row->accessibleName() : name);
}

void SplitButtonSegment::updateSelection()
{
    const bool toggle = m_onCheckedChange.isCallable();
    m_input->setAccessibleRole(toggle ? QAccessible::CheckBox : QAccessible::Button);
    if (auto *context = qmlContext(m_input); context && context->isValid()) {
        QQmlProperty::write(m_input, QStringLiteral("Accessible.checkable"), toggle, context);
        QQmlProperty::write(m_input, QStringLiteral("Accessible.checked"), toggle && m_checked, context);
    }
    if (m_overlay)
        m_overlay->setVisible(toggle && m_checked && isEnabled());
    updateShape();
}

void SplitButtonSegment::setShapes(SplitButtonShapes *value)
{
    m_explicitShapes = true;
    applyShapes(value);
}

void SplitButtonSegment::applyShapes(SplitButtonShapes *value)
{
    if (m_shapes == value)
        return;
    button::observe(m_shapes, value, {"shape", "pressedShape", "checkedShape"}, this, SLOT(updateShape()));
    m_shapes.set(this, value);
    updateShape();
    emit shapesChanged();
}

void SplitButtonSegment::updateShape()
{
    QVariant shape;
    if (m_shapes) {
        if (isEnabled() && down())
            shape = m_shapes->pressedShape();
        if (shape.isNull() && m_onCheckedChange.isCallable() && m_checked)
            shape = m_shapes->checkedShape();
        if (shape.isNull())
            shape = m_shapes->shape();
    }
    background()->setTargetShape(shape);
}

void SplitButtonSegment::setColors(ButtonColors *value)
{
    if (m_colors == value)
        return;
    button::observe(m_colors, value, {"containerColor", "contentColor", "disabledContainerColor", "disabledContentColor"},
                    this, SLOT(updateColors()));
    m_colors.set(this, value);
    updateColors();
    emit colorsChanged();
}

void SplitButtonSegment::updateColors()
{
    if (!m_colors)
        return;
    const auto color = isEnabled() ? m_colors->contentColor() : m_colors->disabledContentColor();
    background()->setStateLayerColor(color);
    background()->setRippleColor(color);
    background()->setColor(isEnabled() ? m_colors->containerColor() : m_colors->disabledContainerColor());
    m_row->setContentColor(color);
}

void SplitButtonSegment::setElevation(ButtonElevation *value)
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

void SplitButtonSegment::updateElevation()
{
    m_shadow->setSnapWhenDisabled(!isEnabled());
    m_shadow->setTargetElevation(m_elevation ? m_elevation->resolve(isEnabled(), hovered(), visualFocus(), down()) : 0);
}

void SplitButtonSegment::setBorder(const QVariant &value)
{
    m_explicitBorder = true;
    applyBorder(button::value(value));
}

void SplitButtonSegment::applyBorder(const QVariant &value)
{
    if (m_border.get() == value)
        return;
    m_border.set(this, value);
    background()->setBorderSpec(value);
    emit borderChanged();
}

void SplitButtonSegment::updateBorder()
{
    if (!m_explicitBorder && m_variant == Variant::Outlined)
        applyBorder(ButtonDefaults::instance()->outlinedButtonBorder(isEnabled(), qMax(m_minHeight, height())));
}

void SplitButtonSegment::setContentPadding(const QVariant &value)
{
    m_explicitPadding = true;
    applyPadding(button::value(value));
}

void SplitButtonSegment::applyPadding(const QVariant &value)
{
    if (m_padding.get() == value)
        return;
    button::observe(m_padding.object(), value.value<QObject *>(), {"start", "top", "end", "bottom"},
                    this, SLOT(resolvePadding()));
    m_padding.set(this, value);
    resolvePadding();
}

void SplitButtonSegment::resolvePadding()
{
    m_pads = button::padding(m_padding.get());
    updateLayout();
    emit contentPaddingChanged();
}

void SplitButtonSegment::setMinContainerHeight(qreal value)
{
    m_explicitHeight = true;
    applyHeight(value);
}

void SplitButtonSegment::applyHeight(qreal value)
{
    if (m_minHeight == value && (m_explicitShapes || m_shapes))
        return;
    m_minHeight = value;
    if (!m_explicitShapes) {
        auto &d = button::defaults<SplitButtonDefaults>();
        auto *previous = shapes();
        applyShapes(button::adopt(m_trailing ? d.trailingButtonShapesFor(value) : d.leadingButtonShapesFor(value), this));
        if (previous)
            previous->deleteLater();
    }
    updateMetrics();
    emit minContainerHeightChanged();
}

void SplitButtonSegment::refresh()
{
    m_shadow->setTint(ThemeController::instance()->colors()->shadow());
    const qreal defaultHeight = SplitButtonDefaults::smallContainerHeight();
    if (!m_explicitHeight && (m_minHeight != defaultHeight || (!m_explicitShapes && !m_shapes)))
        applyHeight(defaultHeight);
    else
        updateMetrics();
}

void SplitButtonSegment::updateMetrics()
{
    auto &d = button::defaults<SplitButtonDefaults>();
    auto &buttons = button::defaults<ButtonDefaults>();
    const qreal icon = m_trailing ? d.trailingButtonIconSizeFor(m_minHeight) : d.leadingButtonIconSizeFor(m_minHeight);
    m_row->setMetrics(buttons.textStyleFor(m_minHeight), icon, buttons.iconSpacingFor(m_minHeight));
    if (!m_explicitPadding)
        applyPadding(m_trailing ? d.trailingButtonContentPaddingFor(m_minHeight)
                                : d.leadingButtonContentPaddingFor(m_minHeight));
    updateLayout();
    updateBorder();
}

void SplitButtonSegment::updateLayout()
{
    const qreal target = Appearance::token("button.minimumTarget").toReal();
    const qreal minWidth = m_trailing ? SplitButtonDefaults::instance()->trailingButtonWidthFor(m_minHeight) : target;
    m_containerHeight = qMax(m_minHeight, m_row->implicitHeight() + m_pads.top() + m_pads.bottom());
    setImplicitSize(qMax(qMax(target, minWidth), m_row->implicitWidth() + m_pads.left() + m_pads.right()),
                    qMax(target, m_containerHeight));
    if (auto *context = qmlContext(this); isComponentComplete() && context && context->isValid()) {
        QQmlProperty::write(this, QStringLiteral("Layout.minimumWidth"), implicitWidth(), context);
        QQmlProperty::write(this, QStringLiteral("Layout.minimumHeight"), implicitHeight(), context);
    }
    positionContent();
}

void SplitButtonSegment::positionContent()
{
    const qreal inset = qMax<qreal>(0, (height() - m_containerHeight) / 2);
    m_input->setSize(size());
    m_input->setBackgroundInsets({0, inset, 0, inset});
    positionRow();
}

void SplitButtonSegment::positionRow()
{
    auto padding = m_pads;
    if (m_trailing) {
        // Transfer padding between the two sides, keeping available space
        // constant. The offset tracks the animated corners and vanishes when
        // the selected button is round. Position the row only once per frame.
        const auto [tl, tr, br, bl] = background()->corners();
        const qreal shift = 0.11 * ((tl + bl) - (tr + br)) / 2;
        const qreal logicalShift = m_input->mirrored() ? -shift : shift;
        padding.setLeft(padding.left() + logicalShift);
        padding.setRight(padding.right() - logicalShift);
    }
    button::positionRow(m_row, size(), padding, m_input->mirrored());
}

void SplitButtonSegment::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() == oldGeometry.size())
        return;
    positionContent();
    if (geometry.height() != oldGeometry.height())
        updateBorder();
}

} // namespace md3e
