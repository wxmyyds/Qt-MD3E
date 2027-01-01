#include "DatePickerColors.h"

namespace md3e {

DatePickerColors::DatePickerColors(QObject *parent) : QObject(parent)
{
    m_dateTextFieldColors.set(this, new TextFieldColors(this));
    m_dateTextFieldColors->set_outlined(true);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &DatePickerColors::refresh);
    refresh();
}

void DatePickerColors::refresh()
{
    if (m__disabledInk.followsTheme() && m__disabledInk.update(ColorPalette::applyAlpha(ThemeController::instance()->colors()->onSurface(), Appearance::token("datePicker.disabledOpacity").toReal())))
        emit _disabledInkChanged();
    if (m_containerColor.followsTheme() && m_containerColor.update(ThemeController::instance()->colors()->surfaceContainerHigh()))
        emit containerColorChanged();
    if (m_titleContentColor.followsTheme() && m_titleContentColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit titleContentColorChanged();
    if (m_headlineContentColor.followsTheme() && m_headlineContentColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit headlineContentColorChanged();
    if (m_weekdayContentColor.followsTheme() && m_weekdayContentColor.update(ThemeController::instance()->colors()->onSurface()))
        emit weekdayContentColorChanged();
    if (m_subheadContentColor.followsTheme() && m_subheadContentColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit subheadContentColorChanged();
    if (m_navigationContentColor.followsTheme() && m_navigationContentColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit navigationContentColorChanged();
    if (m_yearContentColor.followsTheme() && m_yearContentColor.update(ThemeController::instance()->colors()->onSurfaceVariant()))
        emit yearContentColorChanged();
    if (m_disabledYearContentColor.followsTheme() && m_disabledYearContentColor.update(_disabledInk()))
        emit disabledYearContentColorChanged();
    if (m_currentYearContentColor.followsTheme() && m_currentYearContentColor.update(ThemeController::instance()->colors()->primary()))
        emit currentYearContentColorChanged();
    if (m_selectedYearContentColor.followsTheme() && m_selectedYearContentColor.update(ThemeController::instance()->colors()->onPrimary()))
        emit selectedYearContentColorChanged();
    if (m_disabledSelectedYearContentColor.followsTheme() && m_disabledSelectedYearContentColor.update(_disabledInk()))
        emit disabledSelectedYearContentColorChanged();
    if (m_selectedYearContainerColor.followsTheme() && m_selectedYearContainerColor.update(ThemeController::instance()->colors()->primary()))
        emit selectedYearContainerColorChanged();
    if (m_disabledSelectedYearContainerColor.followsTheme() && m_disabledSelectedYearContainerColor.update(_disabledInk()))
        emit disabledSelectedYearContainerColorChanged();
    if (m_dayContentColor.followsTheme() && m_dayContentColor.update(ThemeController::instance()->colors()->onSurface()))
        emit dayContentColorChanged();
    if (m_disabledDayContentColor.followsTheme() && m_disabledDayContentColor.update(_disabledInk()))
        emit disabledDayContentColorChanged();
    if (m_selectedDayContentColor.followsTheme() && m_selectedDayContentColor.update(ThemeController::instance()->colors()->onPrimary()))
        emit selectedDayContentColorChanged();
    if (m_disabledSelectedDayContentColor.followsTheme() && m_disabledSelectedDayContentColor.update(_disabledInk()))
        emit disabledSelectedDayContentColorChanged();
    if (m_selectedDayContainerColor.followsTheme() && m_selectedDayContainerColor.update(ThemeController::instance()->colors()->primary()))
        emit selectedDayContainerColorChanged();
    if (m_disabledSelectedDayContainerColor.followsTheme() && m_disabledSelectedDayContainerColor.update(_disabledInk()))
        emit disabledSelectedDayContainerColorChanged();
    if (m_todayContentColor.followsTheme() && m_todayContentColor.update(ThemeController::instance()->colors()->primary()))
        emit todayContentColorChanged();
    if (m_todayDateBorderColor.followsTheme() && m_todayDateBorderColor.update(ThemeController::instance()->colors()->primary()))
        emit todayDateBorderColorChanged();
    if (m_dayInSelectionRangeContentColor.followsTheme() && m_dayInSelectionRangeContentColor.update(ThemeController::instance()->colors()->onSecondaryContainer()))
        emit dayInSelectionRangeContentColorChanged();
    if (m_dayInSelectionRangeContainerColor.followsTheme() && m_dayInSelectionRangeContainerColor.update(ThemeController::instance()->colors()->secondaryContainer()))
        emit dayInSelectionRangeContainerColorChanged();
    if (m_dividerColor.followsTheme() && m_dividerColor.update(Appearance::token("dividerColor").value<QColor>()))
        emit dividerColorChanged();
}

void DatePickerColors::setContainerColor(QColor value)
{
    if (!m_containerColor.assign(value))
        return;
    emit containerColorChanged();
}

void DatePickerColors::setTitleContentColor(QColor value)
{
    if (!m_titleContentColor.assign(value))
        return;
    emit titleContentColorChanged();
}

void DatePickerColors::setHeadlineContentColor(QColor value)
{
    if (!m_headlineContentColor.assign(value))
        return;
    emit headlineContentColorChanged();
}

void DatePickerColors::setWeekdayContentColor(QColor value)
{
    if (!m_weekdayContentColor.assign(value))
        return;
    emit weekdayContentColorChanged();
}

void DatePickerColors::setSubheadContentColor(QColor value)
{
    if (!m_subheadContentColor.assign(value))
        return;
    emit subheadContentColorChanged();
}

void DatePickerColors::setNavigationContentColor(QColor value)
{
    if (!m_navigationContentColor.assign(value))
        return;
    emit navigationContentColorChanged();
}

void DatePickerColors::setYearContentColor(QColor value)
{
    if (!m_yearContentColor.assign(value))
        return;
    emit yearContentColorChanged();
}

void DatePickerColors::setDisabledYearContentColor(QColor value)
{
    if (!m_disabledYearContentColor.assign(value))
        return;
    emit disabledYearContentColorChanged();
}

void DatePickerColors::setCurrentYearContentColor(QColor value)
{
    if (!m_currentYearContentColor.assign(value))
        return;
    emit currentYearContentColorChanged();
}

void DatePickerColors::setSelectedYearContentColor(QColor value)
{
    if (!m_selectedYearContentColor.assign(value))
        return;
    emit selectedYearContentColorChanged();
}

void DatePickerColors::setDisabledSelectedYearContentColor(QColor value)
{
    if (!m_disabledSelectedYearContentColor.assign(value))
        return;
    emit disabledSelectedYearContentColorChanged();
}

void DatePickerColors::setSelectedYearContainerColor(QColor value)
{
    if (!m_selectedYearContainerColor.assign(value))
        return;
    emit selectedYearContainerColorChanged();
}

void DatePickerColors::setDisabledSelectedYearContainerColor(QColor value)
{
    if (!m_disabledSelectedYearContainerColor.assign(value))
        return;
    emit disabledSelectedYearContainerColorChanged();
}

void DatePickerColors::setDayContentColor(QColor value)
{
    if (!m_dayContentColor.assign(value))
        return;
    emit dayContentColorChanged();
}

void DatePickerColors::setDisabledDayContentColor(QColor value)
{
    if (!m_disabledDayContentColor.assign(value))
        return;
    emit disabledDayContentColorChanged();
}

void DatePickerColors::setSelectedDayContentColor(QColor value)
{
    if (!m_selectedDayContentColor.assign(value))
        return;
    emit selectedDayContentColorChanged();
}

void DatePickerColors::setDisabledSelectedDayContentColor(QColor value)
{
    if (!m_disabledSelectedDayContentColor.assign(value))
        return;
    emit disabledSelectedDayContentColorChanged();
}

void DatePickerColors::setSelectedDayContainerColor(QColor value)
{
    if (!m_selectedDayContainerColor.assign(value))
        return;
    emit selectedDayContainerColorChanged();
}

void DatePickerColors::setDisabledSelectedDayContainerColor(QColor value)
{
    if (!m_disabledSelectedDayContainerColor.assign(value))
        return;
    emit disabledSelectedDayContainerColorChanged();
}

void DatePickerColors::setTodayContentColor(QColor value)
{
    if (!m_todayContentColor.assign(value))
        return;
    emit todayContentColorChanged();
}

void DatePickerColors::setTodayDateBorderColor(QColor value)
{
    if (!m_todayDateBorderColor.assign(value))
        return;
    emit todayDateBorderColorChanged();
}

void DatePickerColors::setDayInSelectionRangeContentColor(QColor value)
{
    if (!m_dayInSelectionRangeContentColor.assign(value))
        return;
    emit dayInSelectionRangeContentColorChanged();
}

void DatePickerColors::setDayInSelectionRangeContainerColor(QColor value)
{
    if (!m_dayInSelectionRangeContainerColor.assign(value))
        return;
    emit dayInSelectionRangeContainerColorChanged();
}

void DatePickerColors::setDividerColor(QColor value)
{
    if (!m_dividerColor.assign(value))
        return;
    emit dividerColorChanged();
}

void DatePickerColors::setDateTextFieldColors(TextFieldColors *value)
{
    if (value == m_dateTextFieldColors)
        return;
    m_dateTextFieldColors.set(this, value);
    emit dateTextFieldColorsChanged();
}

DatePickerColors *DatePickerColors::copy(const QVariantMap &overrides) const
{
    auto *result = new DatePickerColors;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
