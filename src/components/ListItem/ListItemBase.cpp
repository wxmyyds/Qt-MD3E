#include "ListItemBase.h"
#include "ListSlot.h"
#include "../Button/ButtonStyle.h"
#include "Appearance.h"
#include "Typography.h"

namespace md3e {

ListItemBase::ListItemBase(bool segmented, QQuickItem *parent)
    : InkSurface(true, parent), m_slots{
          new ListSlot(this, QStringLiteral("listItemLeading"), nullptr),
          new ListSlot(this, QStringLiteral("listItemOverline"), Typography::instance()->labelSmall()),
          new ListSlot(this, QStringLiteral("listItemHeadline"), Typography::instance()->bodyLarge()),
          new ListSlot(this, QStringLiteral("listItemSupporting"), Typography::instance()->bodyMedium(), true),
          new ListSlot(this, QStringLiteral("listItemTrailing"), Typography::instance()->labelSmall())},
      m_colors(this, new ListItemColors(this)), m_elevation(this, new ListItemElevation(this)), m_explicitShapes(segmented)
{
    observe(m_colors);
    observe(m_elevation);
    for (auto *slot : m_slots)
        connect(slot, &ListSlot::metricsChanged, this, &ListItemBase::refresh);
    defaultShapes();
    refresh();
}

QQmlListProperty<QObject> ListItemBase::inlineData()
{
    return m_slots[Headline]->property("data").value<QQmlListProperty<QObject>>();
}

void ListItemBase::componentComplete()
{
    // A directly nested visual is the default headline. Named Component
    // declarations in the same delegate are nonvisual and stay in data.
    if (!content() && !headlineContent()) {
        const auto children = m_slots[Headline]->childItems();
        if (!children.isEmpty())
            m_slots[Headline]->setItem(children.first());
    }
    InkSurface::componentComplete();
    // A delegate can reference a sibling Component by id in onCompleted.
    // All inline declarations must exist before creating any slot.
    for (auto slot : {Leading, Overline, Headline, Supporting, Trailing}) {
        if (slot == Headline && content())
            reload(Content);
        else if (m_components[slot])
            reload(slot);
    }
}

void ListItemBase::setComponent(Slot slot, QQmlComponent *value)
{
    if (m_components[slot] == value)
        return;
    static constexpr std::array notify{&ListItemBase::leadingContentChanged, &ListItemBase::overlineContentChanged,
        &ListItemBase::headlineContentChanged, &ListItemBase::supportingContentChanged,
        &ListItemBase::trailingContentChanged, &ListItemBase::contentChanged};
    disconnect(m_status[slot]);
    disconnect(m_destroyed[slot]);
    m_components[slot] = value;
    if (value) {
        m_status[slot] = connect(value, &QQmlComponent::statusChanged, this, [this, slot] { reload(slot); });
        m_destroyed[slot] = connect(value, &QObject::destroyed, this, [this, slot] {
            m_components[slot] = nullptr;
            reload(slot);
            emit (this->*notify[slot])();
        });
    }
    reload(slot);
    emit (this->*notify[slot])();
}

void ListItemBase::reload(Slot slot)
{
    if (!isComponentComplete() || (slot == Headline && content()))
        return;
    auto *target = m_slots[slot == Content ? Headline : slot];
    const auto source = [this, slot] {
        return slot == Content || slot == Headline ? (content() ? content() : headlineContent())
                                                   : m_components[slot].data();
    };
    auto *component = source();
    auto *item = load(component, target);
    // Component.onCompleted may have already installed another source.
    if (component != source()) {
        if (item) {
            item->setParentItem(nullptr);
            item->deleteLater();
        }
        return;
    }
    target->setItem(item);
    refresh();
}

void ListItemBase::setOnLongClick(const QJSValue &value)
{
    if (!m_longClick.strictlyEquals(value)) {
        m_longClick = value;
        refresh();
        emit onLongClickChanged();
    }
}

void ListItemBase::setOnLongClickLabel(const QString &value)
{
    if (m_longLabel != value) {
        m_longLabel = value;
        refresh();
        emit onLongClickLabelChanged();
    }
}

void ListItemBase::setSelected(const QJSValue &value)
{
    if (!m_selected.strictlyEquals(value)) {
        m_selected = value;
        updateAction();
        emit selectedChanged();
    }
}

void ListItemBase::setChecked(const QJSValue &value)
{
    if (!m_checked.strictlyEquals(value)) {
        m_checked = value;
        updateAction();
        emit checkedChanged();
    }
}

void ListItemBase::setOnCheckedChange(const QJSValue &value)
{
    if (!m_onChecked.strictlyEquals(value)) {
        m_onChecked = value;
        updateAction();
        emit onCheckedChangeChanged();
    }
}

void ListItemBase::updateAction()
{
    defaultShapes();
    setInteractive(isToggle() || onClick().isCallable());
    refresh();
    emit actionChanged();
}

void ListItemBase::activate()
{
    if (isToggle())
        invoke(m_onChecked, {!m_checked.toBool()});
    else
        InkSurface::activate();
}

void ListItemBase::longPress() { invoke(m_longClick); }

void ListItemBase::setVerticalAlignment(const QVariant &value)
{
    // Alignment is a scalar ("auto" or a Qt alignment), not a live specification.
    if (value.metaType().flags().testFlag(QMetaType::PointerToQObject))
        return;
    if (m_alignment != value) {
        m_alignment = value;
        refresh();
        emit verticalAlignmentChanged();
    }
}

void ListItemBase::setColors(ListItemColors *value)
{
    if (m_colors == value)
        return;
    unobserve(m_colors);
    m_colors.set(this, value);
    observe(m_colors);
    refresh();
    emit colorsChanged();
}

void ListItemBase::setElevation(ListItemElevation *value)
{
    if (m_elevation == value)
        return;
    unobserve(m_elevation);
    m_elevation.set(this, value);
    observe(m_elevation);
    refresh();
    emit elevationChanged();
}

void ListItemBase::defaultShapes()
{
    const bool baseline = onClick().isNull() && checked().isUndefined() && selected().isUndefined();
    if (m_explicitShapes || (m_shapes && m_baseline == baseline))
        return;
    m_baseline = baseline;
    auto *shapes = new ListItemShapes(this);
    if (baseline) {
        for (auto key : {"shape", "selectedShape", "pressedShape", "focusedShape", "hoveredShape", "draggedShape"})
            shapes->setProperty(key, 0);
    }
    m_shapes.retireDefault(this, this);
    applyShapes(shapes);
}

void ListItemBase::setShapes(ListItemShapes *value)
{
    m_explicitShapes = true;
    applyShapes(value);
}

void ListItemBase::applyShapes(ListItemShapes *value)
{
    if (m_shapes == value)
        return;
    unobserve(m_shapes);
    m_shapes.set(this, value);
    observe(m_shapes);
    refresh();
    emit shapesChanged();
}

void ListItemBase::setContentPadding(const QVariant &value)
{
    m_explicitPadding = true;
    applyPadding(button::value(value));
}

void ListItemBase::applyPadding(const QVariant &value)
{
    if (m_padding.get() == value)
        return;
    unobserve(m_padding.object());
    disconnect(m_paddingDestroyed);
    m_padding.set(this, value);
    if (auto *object = m_padding.object()) {
        observe(object);
        m_paddingDestroyed = connect(object, &QObject::destroyed, this, [this] {
            refresh();
            emit contentPaddingChanged();
        });
    }
    refresh();
    emit contentPaddingChanged();
}

void ListItemBase::arrange()
{
    auto *spec = Appearance::instance()->list();
    const qreal horizontal = spec->property("horizontalPadding").toReal();
    const qreal vertical = spec->property("verticalPadding").toReal();
    if (!m_explicitPadding)
        applyPadding(QVariantMap{{"start", horizontal}, {"end", horizontal}, {"top", vertical}, {"bottom", vertical}});
    const auto pad = [padding = contentPadding()](const char *key, qreal fallback) {
        const auto v = button::field(padding, key);
        return v.isValid() && !v.isNull() ? v.toReal() : fallback;
    };
    const qreal start = pad("start", horizontal), end = pad("end", horizontal);
    const qreal top = pad("top", vertical), bottom = pad("bottom", vertical);
    const qreal gap = spec->property("gap").toReal();
    auto *leading = m_slots[Leading];
    auto *trailing = m_slots[Trailing];
    leading->measure();
    trailing->measure();
    const qreal before = leading->item() ? leading->width() + gap : 0;
    const qreal after = trailing->item() ? trailing->width() + gap : 0;
    const qreal fixed = start + before + after + end;
    qreal natural = 0;
    const std::array textSlots{m_slots[Overline], m_slots[Headline], m_slots[Supporting]};
    for (auto *slot : textSlots) {
        if (slot->item())
            natural = qMax(natural, slot->item()->implicitWidth());
    }
    const qreal implicit = qMax<qreal>(240, fixed + qMin<qreal>(200, natural));
    setImplicitWidth(implicit);
    const qreal textWidth = qMax<qreal>(0, width() - fixed);
    qreal textHeight = 0;
    for (auto *slot : textSlots) {
        slot->measure(textWidth);
        if (slot->item())
            textHeight += (textHeight > 0 ? 2 : 0) + slot->height();
    }
    const int extra = int(overlineContent() != nullptr) + int(supportingContent() != nullptr);
    auto *support = m_slots[Supporting]->item();
    const bool three = extra >= 2 || (support && support->implicitHeight() > 28);
    const qreal minimum = spec->property(three ? "threeLineHeight" : extra ? "twoLineHeight" : "oneLineHeight").toReal();
    const qreal inner = std::max({leading->height(), textHeight, trailing->height()});
    const qreal implicitH = qMax(minimum, top + inner + bottom);
    setMetrics({implicit, implicitH}, {0, implicitH}, true);
    const bool alignTop = m_alignment.toInt() == Qt::AlignTop
        || (m_alignment.toString() == QStringLiteral("auto") && (inner >= 60 || top + inner + bottom >= 80));
    const auto alignY = [&](qreal h) { return top + (alignTop ? 0 : (height() - top - bottom - h) / 2); };
    leading->setPosition({mirrored() ? width() - start - leading->width() : start, alignY(leading->height())});
    trailing->setPosition({mirrored() ? end : width() - end - trailing->width(), alignY(trailing->height())});
    qreal y = alignY(textHeight);
    for (auto *slot : textSlots) {
        if (slot->item()) {
            slot->setPosition({mirrored() ? end + after : start + before, y});
            y += slot->height() + 2;
        }
    }
}

void ListItemBase::updateVisuals()
{
    if (!m_colors || !m_elevation)
        return;
    const bool selected = selectedState();
    const qreal icon = Appearance::token("list.iconSize").toReal();
    static constexpr std::array roles{"leadingContent", "overlineContent", "content", "supportingContent", "trailingContent"};
    for (size_t i = 0; i < m_slots.size(); ++i) {
        const auto color = m_colors->resolveRole(QString::fromLatin1(roles[i]), isEnabled(), selected, dragged());
        m_slots[i]->style(color, i == Leading || i == Trailing ? icon : 0);
    }
    arrange();
    const auto role = isToggle() ? QAccessible::CheckBox : isSelect() ? QAccessible::RadioButton : QAccessible::Button;
    auto description = m_slots[Supporting]->label();
    if (description.isEmpty() && hasLongPress())
        description = m_longLabel;
    setSemantics(role, selected, false, QAccessible::ListItem, m_slots[Headline]->label(), description);
    const auto shape = m_shapes ? m_shapes->resolve(interactive() || interactionSource(), isEnabled(), selected,
                                                   hovered(), focused(), pressed(), dragged()) : QVariant();
    const qreal elevation = !isEnabled() ? 0 : dragged() ? m_elevation->draggedElevation() : m_elevation->elevation();
    const auto container = m_colors->resolveContainer(isEnabled(), selected, dragged());
    updateSurface(shape, container, m_slots[Headline]->contentColor(), elevation);
}

} // namespace md3e
