#include "MenuDefaults.h"

namespace md3e {

QVariantMap MenuDefaults::corners(qreal top, qreal bottom)
{
    return {{"topStart", top}, {"topEnd", top}, {"bottomStart", bottom}, {"bottomEnd", bottom}};
}

QVariantMap MenuDefaults::arrangement()
{
    const auto gap = Appearance::token("menu.spacing");
    return {{"spacing", gap}, {"leadingSpacing", gap}, {"trailingSpacing", gap}};
}

DropdownMenuPopupPositionProvider *MenuDefaults::rememberDropdownMenuPopupPositionProvider(
    const QVariant &position, QPointF offset) const
{
    auto *provider = new DropdownMenuPopupPositionProvider;
    provider->setPosition(position);
    provider->setOffset(offset);
    return provider;
}

MenuGroupShapes *MenuDefaults::groupShapes(const QVariantMap &overrides) const
{
    auto *result = new MenuGroupShapes;
    const auto shape = overrides.value("shape");
    const auto other = overrides.value("inactiveShape");
    result->setShape(shape.isNull() ? standaloneGroupShape() : shape);
    result->setInactiveShape(other.isNull() ? inactiveGroupShape() : other);
    return result;
}

MenuGroupShapes *MenuDefaults::groupShape(int index, int count) const
{
    if (count == 1)
        return groupShapes();
    if (index == 0)
        return groupShapes({{"shape", leadingGroupShape()}});
    if (index == count - 1)
        return groupShapes({{"shape", trailingGroupShape()}});
    return groupShapes({{"shape", middleGroupShape()}});
}

MenuItemShapes *MenuDefaults::itemShapes(const QVariantMap &overrides) const
{
    auto *result = new MenuItemShapes;
    const auto shape = overrides.value("shape");
    const auto other = overrides.value("selectedShape");
    result->setShape(shape.isNull() ? standaloneItemShape() : shape);
    result->setSelectedShape(other.isNull() ? selectedItemShape() : other);
    return result;
}

MenuItemShapes *MenuDefaults::itemShape(int index, int count) const
{
    if (count == 1)
        return itemShapes();
    if (index == 0)
        return itemShapes({{"shape", leadingItemShape()}});
    if (index == count - 1)
        return itemShapes({{"shape", trailingItemShape()}});
    return itemShapes({{"shape", middleItemShape()}});
}

MenuItemColors *MenuDefaults::itemColors(const QVariantMap &overrides) const
{
    auto *result = new MenuItemColors;
    style::apply(result, overrides);
    return result;
}

MenuItemColors *MenuDefaults::itemVibrantColors(const QVariantMap &overrides) const
{
    auto *result = new MenuItemColors;
    result->m_vibrant = true;
    result->refresh();
    style::apply(result, overrides);
    return result;
}

SelectableMenuItemColors *MenuDefaults::selectableItemColors(const QVariantMap &overrides) const
{
    auto *result = new SelectableMenuItemColors;
    style::apply(result, overrides);
    return result;
}

SelectableMenuItemColors *MenuDefaults::selectableItemVibrantColors(const QVariantMap &overrides) const
{
    auto *result = new SelectableMenuItemColors;
    result->m_vibrant = true;
    result->refresh();
    style::apply(result, overrides);
    return result;
}

} // namespace md3e
