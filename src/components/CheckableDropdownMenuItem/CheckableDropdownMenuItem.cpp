#include "CheckableDropdownMenuItem.h"
#include "../Button/ButtonStyle.h"
#include "../MenuDefaults/MenuDefaults.h"

namespace md3e {
CheckableDropdownMenuItem::CheckableDropdownMenuItem(QQuickItem *parent) : MenuItemBase(parent)
{
    setColors(button::adopt(button::defaults<MenuDefaults>().selectableItemColors(), this));
}

void CheckableDropdownMenuItem::setColors(SelectableMenuItemColors *value)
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

void CheckableDropdownMenuItem::setShapes(MenuItemShapes *value)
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

void CheckableDropdownMenuItem::arrange()
{
    const auto shape = m_shapes ? m_shapes->property(m_checked ? "selectedShape" : "shape") : QVariant();
    layout(QAccessible::CheckBox, m_checked, m_colors, shape, m_checkedLeadingIcon, trailingContent());
}

void CheckableDropdownMenuItem::activate()
{
    if (m_onCheckedChange.isCallable())
        m_onCheckedChange.call({!m_checked});
}
} // namespace md3e
