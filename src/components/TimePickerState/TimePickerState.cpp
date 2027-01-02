#include "TimePickerState.h"

#include <QLocale>

namespace md3e {

TimePickerState::TimePickerState(QObject *parent) : QObject(parent)
{
    m_time.is24hour = !QLocale().timeFormat(QLocale::ShortFormat).contains(QStringLiteral("ap"), Qt::CaseInsensitive);
}

void TimePickerState::componentComplete()
{
    const int h = qBound(0, m_initialHour, 23);
    const int m = qBound(0, m_initialMinute, 59);
    updateTime({h, m, h, m, is24hour()});
}

void TimePickerState::setInitialHour(int value)
{
    if (m_initialHour == value)
        return;
    m_initialHour = value;
    emit initialHourChanged();
}

void TimePickerState::setInitialMinute(int value)
{
    if (m_initialMinute == value)
        return;
    m_initialMinute = value;
    emit initialMinuteChanged();
}

void TimePickerState::setSelection(int value)
{
    if (m_selection == value)
        return;
    m_selection = value;
    emit selectionChanged();
}

void TimePickerState::setIs24hour(bool value)
{
    Time next = m_time;
    next.is24hour = value;
    if (next.validHour())
        next.hour = next.hourInput;
    updateTime(next);
}

void TimePickerState::setHour(int value)
{
    if (value < 0 || value > 23 || (value == hour() && value == hourInput()))
        return;
    Time next = m_time;
    next.hour = next.hourInput = value;
    updateTime(next);
}

void TimePickerState::setMinute(int value)
{
    if (value < 0 || value > 59 || (value == minute() && value == minuteInput()))
        return;
    Time next = m_time;
    next.minute = next.minuteInput = value;
    updateTime(next);
}

void TimePickerState::setHourInput(int value)
{
    if (value == hourInput())
        return;
    Time next = m_time;
    next.hourInput = value;
    if (next.validHour())
        next.hour = value;
    updateTime(next);
}

void TimePickerState::setMinuteInput(int value)
{
    if (value == minuteInput())
        return;
    Time next = m_time;
    next.minuteInput = value;
    if (next.validMinute())
        next.minute = value;
    updateTime(next);
}

void TimePickerState::updateTime(Time next)
{
    // Publish the draft and committed time together: a binding may read both on either notification.
    const Time previous = m_time;
    m_time = next;
    if (previous.is24hour != next.is24hour) emit is24hourChanged();
    if (previous.hour != next.hour) emit hourChanged();
    if (previous.minute != next.minute) emit minuteChanged();
    if (previous.hourInput != next.hourInput) emit hourInputChanged();
    if (previous.minuteInput != next.minuteInput) emit minuteInputChanged();
    if (previous.pm() != next.pm()) emit isPmChanged();
    if (previous.validHour() != next.validHour()) emit isHourInputValidChanged();
    if (previous.validMinute() != next.validMinute()) emit isMinuteInputValidChanged();
    if (previous.valid() != next.valid()) emit isInputValidChanged();
}

} // namespace md3e
