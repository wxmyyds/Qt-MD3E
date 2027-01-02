#include "NavigationItemColors.h"

namespace md3e {

NavigationItemColors::NavigationItemColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &NavigationItemColors::refresh);
    refresh();
}

void NavigationItemColors::refresh()
{
    if (m__disabledInk.followsTheme() && m__disabledInk.update(ColorPalette::applyAlpha(ThemeController::instance()->colors()->onSurfaceVariant(), 0.38)))
        emit _disabledInkChanged();
    if (m_selectedIconColor.followsTheme() && m_selectedIconColor.update(ThemeController::instance()->colors()->onSecondaryContainer()))
        emit selectedIconColorChanged();
    if (m_selectedTextColor.followsTheme() && m_selectedTextColor.update(ThemeController::instance()->colors()->secondary()))
        emit selectedTextColorChanged();
    if (m_selectedTextColorStartIconPosition.followsTheme() && m_selectedTextColorStartIconPosition.update(ThemeController::instance()->colors()->onSecondaryContainer()))
        emit selectedTextColorStartIconPositionChanged();
    if (m_selectedIndicatorColor.followsTheme() && m_selectedIndicatorColor.update(ThemeController::instance()->colors()->secondaryContainer()))
        emit selectedIndicatorColorChanged();
    if (m_unselectedIconColor.followsTheme() && m_unselectedIconColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit unselectedIconColorChanged();
    if (m_unselectedTextColor.followsTheme() && m_unselectedTextColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit unselectedTextColorChanged();
    if (m_disabledIconColor.followsTheme() && m_disabledIconColor.update(_disabledInk()))
        emit disabledIconColorChanged();
    if (m_disabledTextColor.followsTheme() && m_disabledTextColor.update(_disabledInk()))
        emit disabledTextColorChanged();
}

void NavigationItemColors::setSelectedIconColor(QColor value)
{
    if (!m_selectedIconColor.assign(value))
        return;
    emit selectedIconColorChanged();
}

void NavigationItemColors::setSelectedTextColor(QColor value)
{
    if (!m_selectedTextColor.assign(value))
        return;
    emit selectedTextColorChanged();
}

void NavigationItemColors::setSelectedTextColorStartIconPosition(QColor value)
{
    if (!m_selectedTextColorStartIconPosition.assign(value))
        return;
    emit selectedTextColorStartIconPositionChanged();
}

void NavigationItemColors::setSelectedIndicatorColor(QColor value)
{
    if (!m_selectedIndicatorColor.assign(value))
        return;
    emit selectedIndicatorColorChanged();
}

void NavigationItemColors::setUnselectedIconColor(QColor value)
{
    if (!m_unselectedIconColor.assign(value))
        return;
    emit unselectedIconColorChanged();
}

void NavigationItemColors::setUnselectedTextColor(QColor value)
{
    if (!m_unselectedTextColor.assign(value))
        return;
    emit unselectedTextColorChanged();
}

void NavigationItemColors::setDisabledIconColor(QColor value)
{
    if (!m_disabledIconColor.assign(value))
        return;
    emit disabledIconColorChanged();
}

void NavigationItemColors::setDisabledTextColor(QColor value)
{
    if (!m_disabledTextColor.assign(value))
        return;
    emit disabledTextColorChanged();
}

QColor NavigationItemColors::resolveIcon(bool enabled, bool selected) const
{
    if (!enabled) return disabledIconColor();
    return selected ? selectedIconColor() : unselectedIconColor();
}

QColor NavigationItemColors::resolveText(bool enabled, bool selected, bool startPosition) const
{
    if (!enabled) return disabledTextColor();
    if (selected) return startPosition ? selectedTextColorStartIconPosition() : selectedTextColor();
    return unselectedTextColor();
}

NavigationItemColors *NavigationItemColors::copy(const QVariantMap &overrides) const
{
    auto *result = new NavigationItemColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
