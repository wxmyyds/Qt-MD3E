#include "WideNavigationRailColors.h"

namespace md3e {

WideNavigationRailColors::WideNavigationRailColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &WideNavigationRailColors::refresh);
    refresh();
}

void WideNavigationRailColors::refresh()
{
    if (m_containerColor.followsTheme() && m_containerColor.update(ThemeController::instance()->colors()->surface()))
        emit containerColorChanged();
    if (m_contentColor.followsTheme() && m_contentColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit contentColorChanged();
    if (m_modalContainerColor.followsTheme() && m_modalContainerColor.update(ThemeController::instance()->colors()->surfaceContainer()))
        emit modalContainerColorChanged();
    if (m_modalScrimColor.followsTheme() && m_modalScrimColor.update(ColorPalette::applyAlpha(ThemeController::instance()->colors()->scrim(), 0.32)))
        emit modalScrimColorChanged();
    if (m_modalContentColor.followsTheme() && m_modalContentColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit modalContentColorChanged();
}

void WideNavigationRailColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void WideNavigationRailColors::setContentColor(QColor value)
{
    if (!m_contentColor.assign(value))
        return;
    emit contentColorChanged();
}

void WideNavigationRailColors::setModalContainerColor(QColor value)
{
    if (!m_modalContainerColor.assign(value))
        return;
    emit modalContainerColorChanged();
}

void WideNavigationRailColors::setModalScrimColor(QColor value)
{
    if (!m_modalScrimColor.assign(value))
        return;
    emit modalScrimColorChanged();
}

void WideNavigationRailColors::setModalContentColor(QColor value)
{
    if (!m_modalContentColor.assign(value))
        return;
    emit modalContentColorChanged();
}

WideNavigationRailColors *WideNavigationRailColors::copy(const QVariantMap &overrides) const
{
    auto *result = new WideNavigationRailColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
