#include "TimePickerColors.h"

namespace md3e {

TimePickerColors::TimePickerColors(QObject *parent) : TimePickerColors(Variant::Standard, parent) {}

TimePickerColors::TimePickerColors(Variant variant, QObject *parent) : QObject(parent), m_variant(variant)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TimePickerColors::refresh);
    refresh();
}

void TimePickerColors::refresh()
{
    const auto *palette = ThemeController::instance()->colors();
    const bool vibrant = m_variant == Variant::Vibrant;
    const auto clockDial = vibrant ? palette->surfaceContainerLowest()
        : palette->surfaceContainerHighest();
    if (m_clockDialColor.followsTheme() && m_clockDialColor.update(clockDial))
        emit clockDialColorChanged();
    if (m_selectorColor.followsTheme() && m_selectorColor.update(palette->primary()))
        emit selectorColorChanged();
    if (m_containerColor.followsTheme() && m_containerColor.update(vibrant ? palette->surfaceContainer()
        : palette->surfaceContainerHigh()))
        emit containerColorChanged();
    if (m_periodSelectorBorderColor.followsTheme() && m_periodSelectorBorderColor.update(vibrant ? QColor(Qt::transparent)
        : palette->outline()))
        emit periodSelectorBorderColorChanged();
    if (m_clockDialSelectedContentColor.followsTheme() && m_clockDialSelectedContentColor.update(palette->onPrimary()))
        emit clockDialSelectedContentColorChanged();
    if (m_clockDialUnselectedContentColor.followsTheme() && m_clockDialUnselectedContentColor.update(palette->onSurface()))
        emit clockDialUnselectedContentColorChanged();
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
    const auto timeSelectorSelectedContainer = vibrant ? palette->surfaceContainerLowest()
        : palette->primaryContainer();
    if (m_timeSelectorSelectedContainerColor.followsTheme() && m_timeSelectorSelectedContainerColor.update(timeSelectorSelectedContainer))
        emit timeSelectorSelectedContainerColorChanged();
    const auto timeSelectorUnselectedContainer = vibrant ? palette->surfaceContainerLowest()
        : palette->surfaceContainerHighest();
    if (m_timeSelectorUnselectedContainerColor.followsTheme() && m_timeSelectorUnselectedContainerColor.update(timeSelectorUnselectedContainer))
        emit timeSelectorUnselectedContainerColorChanged();
    if (m_timeSelectorSelectedContentColor.followsTheme() && m_timeSelectorSelectedContentColor.update(vibrant ? palette->primary()
        : palette->onPrimaryContainer()))
        emit timeSelectorSelectedContentColorChanged();
    if (m_timeSelectorUnselectedContentColor.followsTheme() && m_timeSelectorUnselectedContentColor.update(palette->onSurface()))
        emit timeSelectorUnselectedContentColorChanged();
}

void TimePickerColors::setClockDialColor(QColor value)
{
    if (!m_clockDialColor.assign(value))
        return;
    emit clockDialColorChanged();
}

void TimePickerColors::setSelectorColor(QColor value)
{
    if (!m_selectorColor.assign(value))
        return;
    emit selectorColorChanged();
}

void TimePickerColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void TimePickerColors::setPeriodSelectorBorderColor(QColor value)
{
    if (!m_periodSelectorBorderColor.assign(value))
        return;
    emit periodSelectorBorderColorChanged();
}

void TimePickerColors::setClockDialSelectedContentColor(QColor value)
{
    if (!m_clockDialSelectedContentColor.assign(value))
        return;
    emit clockDialSelectedContentColorChanged();
}

void TimePickerColors::setClockDialUnselectedContentColor(QColor value)
{
    if (!m_clockDialUnselectedContentColor.assign(value))
        return;
    emit clockDialUnselectedContentColorChanged();
}

void TimePickerColors::setPeriodSelectorSelectedContainerColor(QColor value)
{
    if (!m_periodSelectorSelectedContainerColor.assign(value))
        return;
    emit periodSelectorSelectedContainerColorChanged();
}

void TimePickerColors::setPeriodSelectorUnselectedContainerColor(QColor value)
{
    if (!m_periodSelectorUnselectedContainerColor.assign(value))
        return;
    emit periodSelectorUnselectedContainerColorChanged();
}

void TimePickerColors::setPeriodSelectorSelectedContentColor(QColor value)
{
    if (!m_periodSelectorSelectedContentColor.assign(value))
        return;
    emit periodSelectorSelectedContentColorChanged();
}

void TimePickerColors::setPeriodSelectorUnselectedContentColor(QColor value)
{
    if (!m_periodSelectorUnselectedContentColor.assign(value))
        return;
    emit periodSelectorUnselectedContentColorChanged();
}

void TimePickerColors::setTimeSelectorSelectedContainerColor(QColor value)
{
    if (!m_timeSelectorSelectedContainerColor.assign(value))
        return;
    emit timeSelectorSelectedContainerColorChanged();
}

void TimePickerColors::setTimeSelectorUnselectedContainerColor(QColor value)
{
    if (!m_timeSelectorUnselectedContainerColor.assign(value))
        return;
    emit timeSelectorUnselectedContainerColorChanged();
}

void TimePickerColors::setTimeSelectorSelectedContentColor(QColor value)
{
    if (!m_timeSelectorSelectedContentColor.assign(value))
        return;
    emit timeSelectorSelectedContentColorChanged();
}

void TimePickerColors::setTimeSelectorUnselectedContentColor(QColor value)
{
    if (!m_timeSelectorUnselectedContentColor.assign(value))
        return;
    emit timeSelectorUnselectedContentColorChanged();
}

TimePickerColors *TimePickerColors::copy(const QVariantMap &overrides) const
{
    auto *result = new TimePickerColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
