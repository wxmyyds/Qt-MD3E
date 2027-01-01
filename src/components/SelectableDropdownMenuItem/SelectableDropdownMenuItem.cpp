#include "SelectableDropdownMenuItem.h"
#include "../Button/ButtonStyle.h"
#include "../MenuDefaults/MenuDefaults.h"

namespace md3e {
SelectableDropdownMenuItem::SelectableDropdownMenuItem(QQuickItem *parent) : MenuItemBase(parent)
{
    setColors(button::adopt(button::defaults<MenuDefaults>().selectableItemColors(), this));
}

void SelectableDropdownMenuItem::setColors(SelectableMenuItemColors *value)
{
    if (m_colors == value)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, value);
    message::observe(value, this, "refresh()");
    refresh();
    emit colorsChanged();
}

void SelectableDropdownMenuItem::setShapes(MenuItemShapes *value)
{
    if (m_shapes == value)
        return;
    if (m_shapes)
        disconnect(m_shapes, nullptr, this, nullptr);
    m_shapes.set(this, value);
    message::observe(value, this, "refresh()");
    refresh();
    emit shapesChanged();
}

void SelectableDropdownMenuItem::arrange()
{
    const auto shape = m_shapes ? m_shapes->property(m_selected ? "selectedShape" : "shape") : QVariant();
    layout(QAccessible::RadioButton, m_selected, m_colors, shape, m_selectedLeadingIcon, trailingContent());
}

void SelectableDropdownMenuItem::activate()
{
    if (m_onClick.isCallable())
        m_onClick.call();
}
} // namespace md3e
