#include "TimeInputColors.h"

namespace md3e {

TimeInputColors::TimeInputColors(QObject *parent) : TimeInputColors(Variant::Standard, parent) {}

TimeInputColors::TimeInputColors(Variant variant, QObject *parent) : QObject(parent), m_variant(variant)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TimeInputColors::refresh);
    refresh();
}

void TimeInputColors::refresh()
{
    const auto *palette = ThemeController::instance()->colors();
    const bool vibrant = m_variant == Variant::Vibrant;
    const auto container = vibrant ? palette->surfaceContainerLowest()
        : palette->surfaceContainerHighest();
    if (m_containerColor.followsTheme() && m_containerColor.update(container))
        emit containerColorChanged();
    if (m_contentColor.followsTheme() && m_contentColor.update(palette->onSurface()))
        emit contentColorChanged();
    if (m_periodSelectorBorderColor.followsTheme() && m_periodSelectorBorderColor.update(vibrant ? QColor(Qt::transparent)
        : palette->outline()))
        emit periodSelectorBorderColorChanged();
    if (m_periodSelectorSelectedContainerColor.followsTheme() && m_periodSelectorSelectedContainerColor.update(vibrant ? palette->primaryContainer()
        : palette->tertiaryContainer()))
        emit periodSelectorSelectedContainerColorChanged();
    if (m_periodSelectorUnselectedContainerColor.followsTheme() && m_periodSelectorUnselectedContainerColor.update(vibrant ? palette->surfaceContainerLowest()
        : QColor(Qt::transparent)))
        emit periodSelectorUnselectedContainerColorChanged();
    if (m_periodSelectorSelectedContentColor.followsTheme() && m_periodSelectorSelectedContentColor.update(vibrant ? palette->onPrimaryContainer()
        : palette->onTertiaryContainer()))
        emit periodSelectorSelectedContentColorChanged();
    if (m_periodSelectorUnselectedContentColor.followsTheme() && m_periodSelectorUnselectedContentColor.update(palette->onSurfaceVariant()))
        emit periodSelectorUnselectedContentColorChanged();
}

void TimeInputColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void TimeInputColors::setContentColor(QColor value)
{
    if (!m_contentColor.assign(value))
        return;
    emit contentColorChanged();
}

void TimeInputColors::setPeriodSelectorBorderColor(QColor value)
{
    if (!m_periodSelectorBorderColor.assign(value))
        return;
    emit periodSelectorBorderColorChanged();
}

void TimeInputColors::setPeriodSelectorSelectedContainerColor(QColor value)
{
    if (!m_periodSelectorSelectedContainerColor.assign(value))
        return;
    emit periodSelectorSelectedContainerColorChanged();
}

void TimeInputColors::setPeriodSelectorUnselectedContainerColor(QColor value)
{
    if (!m_periodSelectorUnselectedContainerColor.assign(value))
        return;
    emit periodSelectorUnselectedContainerColorChanged();
}

void TimeInputColors::setPeriodSelectorSelectedContentColor(QColor value)
{
    if (!m_periodSelectorSelectedContentColor.assign(value))
        return;
    emit periodSelectorSelectedContentColorChanged();
}

void TimeInputColors::setPeriodSelectorUnselectedContentColor(QColor value)
{
    if (!m_periodSelectorUnselectedContentColor.assign(value))
        return;
    emit periodSelectorUnselectedContentColorChanged();
}

TimeInputColors *TimeInputColors::copy(const QVariantMap &overrides) const
{
    auto *result = new TimeInputColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
