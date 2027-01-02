#include "RichTooltipColors.h"

namespace md3e {

RichTooltipColors::RichTooltipColors(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &RichTooltipColors::refresh);
    refresh();
}

void RichTooltipColors::refresh()
{
    if (m_containerColor.followsTheme() && m_containerColor.update(ThemeController::instance()->colors()->surfaceContainer()))
        emit containerColorChanged();
    if (m_contentColor.followsTheme() && m_contentColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit contentColorChanged();
    if (m_titleContentColor.followsTheme() && m_titleContentColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit titleContentColorChanged();
    if (m_actionContentColor.followsTheme() && m_actionContentColor.update(ThemeController::instance()->colors()->primary()))
        emit actionContentColorChanged();
}

void RichTooltipColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void RichTooltipColors::setContentColor(QColor value)
{
    if (!m_contentColor.assign(value))
        return;
    emit contentColorChanged();
}

void RichTooltipColors::setTitleContentColor(QColor value)
{
    if (!m_titleContentColor.assign(value))
        return;
    emit titleContentColorChanged();
}

void RichTooltipColors::setActionContentColor(QColor value)
{
    if (!m_actionContentColor.assign(value))
        return;
    emit actionContentColorChanged();
}

RichTooltipColors *RichTooltipColors::copy(const QVariantMap &overrides) const
{
    auto *result = new RichTooltipColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
