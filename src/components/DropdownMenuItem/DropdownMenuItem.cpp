#include "DropdownMenuItem.h"
#include "../Button/ButtonStyle.h"
#include "../MenuDefaults/MenuDefaults.h"

namespace md3e {
DropdownMenuItem::DropdownMenuItem(QQuickItem *parent) : MenuItemBase(parent)
{
    m_shape.update({});
    connect(this, &DropdownMenuItem::shapeChanged, this, &DropdownMenuItem::refresh);
    setColors(button::adopt(button::defaults<MenuDefaults>().itemColors(), this));
}

void DropdownMenuItem::setColors(MenuItemColors *value)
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

void DropdownMenuItem::arrange()
{
    const auto current = shape();
    const bool expressive = current.isValid() && !current.isNull();
    layout(expressive ? QAccessible::Button : QAccessible::MenuItem, false, m_colors,
           expressive ? current : QVariant(0), nullptr, expressive ? trailingContent() : m_trailingIcon.data());
}

void DropdownMenuItem::activate()
{
    if (m_onClick.isCallable())
        m_onClick.call();
}
} // namespace md3e
