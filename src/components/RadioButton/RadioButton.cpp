#include "RadioButton.h"
#include "../RippleEffect/RippleEffect.h"
#include "../StateLayer/StateLayer.h"
#include "Appearance.h"

namespace md3e {

RadioButton::RadioButton(QQuickItem *parent)
    : InkControl(QStringLiteral("radio"), parent), m_colors(this, new RadioButtonColors(this)),
      m_focus(new InkRect(this, QStringLiteral("radioFocus"))),
      m_ring(new InkRect(this, QStringLiteral("radioRing"))),
      m_dot(new InkRect(m_ring, QStringLiteral("radioDot")))
{
    m_ripple->setBounded(false);
    observe(m_colors);
    connect(m_ripple, &RippleEffect::activeChanged, this, [this] { m_layer->setVisible(!m_ripple->active()); });
    connect(&m_color, &InkMotion::valueChanged, this, &RadioButton::updateInk);
    connect(&m_diameter, &InkMotion::valueChanged, this, [this](const QVariant &v) { setDotSize(v.toReal()); });
    for (auto signal : {&QQuickItem::enabledChanged, &QQuickItem::visibleChanged})
        connect(this, signal, this, &RadioButton::updateGroup);
    connect(this, &RadioButton::interactiveChanged, this, &RadioButton::updateGroup);
    connect(m_input, &QQuickItem::activeFocusChanged, this, &RadioButton::updateGroup);
    const auto reparent = [this] {
        disconnect(m_siblings);
        if (parentItem())
            m_siblings = connect(parentItem(), &QQuickItem::childrenChanged, this, &RadioButton::updateGroup);
        updateGroup();
    };
    connect(this, &QQuickItem::parentChanged, this, reparent);
    reparent();
    refresh();
}

void RadioButton::setSelected(bool value)
{
    if (m_selected == value)
        return;
    m_selected = value;
    updateGroup();
    refresh();
    emit selectedChanged();
}

void RadioButton::setOnClick(const QJSValue &value)
{
    if (m_callback.strictlyEquals(value))
        return;
    m_callback = value;
    setInteractive(value.isCallable());
    emit onClickChanged();
}

void RadioButton::setColors(RadioButtonColors *value)
{
    if (m_colors == value)
        return;
    unobserve(m_colors);
    m_colors.set(this, value);
    observe(m_colors);
    refresh();
    emit colorsChanged();
}

QList<RadioButton *> RadioButton::options() const
{
    QList<RadioButton *> group;
    if (parentItem()) {
        const auto siblings = parentItem()->childItems();
        for (auto *child : siblings) {
            auto *option = qobject_cast<RadioButton *>(child);
            if (option && option->interactive() && option->isEnabled() && option->isVisible())
                group.append(option);
        }
    }
    return group;
}

void RadioButton::updateGroup()
{
    const auto group = options();
    const bool selected = std::any_of(group.cbegin(), group.cend(), [](auto *item) { return item->selected(); });
    for (auto *option : group) {
        auto *input = option->m_input;
        // Qt does not allow removing the tab stop from the active item.
        // An externally changed selection takes effect as soon as focus leaves.
        if (!selected || option->selected())
            input->setFocusPolicy(Qt::StrongFocus);
        else if (!input->hasActiveFocus())
            input->setFocusPolicy(Qt::ClickFocus);
    }
}

void RadioButton::activate()
{
    if (interactive() && isVisible() && isEnabled())
        invoke(m_callback);
}

bool RadioButton::handleKey(QKeyEvent *event)
{
    const int key = event->key();
    if (key == Qt::Key_Space)
        return selected();
    const auto group = options();
    if (group.isEmpty())
        return false;
    if (key == Qt::Key_Tab || key == Qt::Key_Backtab) {
        const bool forward = key == Qt::Key_Tab && !(event->modifiers() & Qt::ShiftModifier);
        auto *edge = forward ? group.last() : group.first();
        if (auto *target = edge->m_input->nextItemInFocusChain(forward))
            target->forceActiveFocus(forward ? Qt::TabFocusReason : Qt::BacktabFocusReason);
        return true;
    }
    if (key != Qt::Key_Left && key != Qt::Key_Right && key != Qt::Key_Up && key != Qt::Key_Down)
        return false;
    if (group.size() > 1) {
        const bool forward = key == Qt::Key_Down || (key != Qt::Key_Up && ((key == Qt::Key_Right) != mirrored()));
        auto *next = group.at((group.indexOf(this) + (forward ? 1 : -1) + group.size()) % group.size());
        next->m_input->forceActiveFocus(forward ? Qt::TabFocusReason : Qt::BacktabFocusReason);
        if (!next->selected())
            next->activate();
    }
    return true;
}

void RadioButton::updateInk()
{
    if (!m_colors)
        return;
    const QColor color = isEnabled() ? m_color.currentValue().value<QColor>()
        : selected() ? m_colors->disabledSelectedColor() : m_colors->disabledUnselectedColor();
    m_ring->border()->set(Appearance::token("radioButton.strokeWidth").toReal(), color);
    m_dot->setColor(color);
}

void RadioButton::setDotSize(qreal diameter)
{
    const qreal size = qMax<qreal>(0, diameter);
    // During the spring rebound the logical diameter can be subpixel. The
    // software paint device still needs a non-empty integral texture.
    const int pixels = qMax(1, qCeil(size));
    m_dot->setTextureSize({pixels, pixels});
    center(m_dot, m_ring, size);
    m_dot->setRadius(size / 2);
}

void RadioButton::updateVisuals()
{
    auto *spec = Appearance::instance()->radioButton();
    const qreal side = spec->property("iconSize").toReal();
    const qreal target = interactive() ? spec->property("minimumTarget").toReal()
                                       : side + 2 * spec->property("iconPadding").toReal();
    setMetrics({target, target}, {target, target});
    setSemantics(QAccessible::RadioButton, selected());
    if (!m_colors)
        return;
    const QColor ink = spec->property("interactionColor").value<QColor>();
    const qreal layerSize = spec->property("stateLayerSize").toReal();
    center(m_layer, this, layerSize);
    m_layer->setLayerRadius(layerSize / 2);
    m_layer->setColor(selected() ? m_colors->selectedColor() : ink);
    m_ripple->setSize(size());
    m_ripple->setRadius(layerSize / 2);
    if (pressed() && !m_wasPressed)
        m_ripple->setColor(selected() ? ink : m_colors->selectedColor());
    m_wasPressed = pressed();
    center(m_ring, this, side);
    m_ring->setRadius(side / 2);
    m_focus->focusFrame(m_ring, spec->property("focusOffset").toReal(), spec->property("focusThickness").toReal(),
                        side / 2, spec->property("focusIndicatorColor").value<QColor>());
    m_focus->setVisible(focused());
    const bool animate = isComponentComplete() && isVisible();
    m_color.move(selected() ? m_colors->selectedColor() : m_colors->unselectedColor(), animate && isEnabled(),
                 spec->property("colorMotion").value<QObject *>());
    m_diameter.move(selected() ? spec->property("dotSize").toReal() : 0.0, animate,
                    spec->property("dotMotion").value<QObject *>());
    setDotSize(m_diameter.currentValue().toReal());
    updateInk();
}

} // namespace md3e
