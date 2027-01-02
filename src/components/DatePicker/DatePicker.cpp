#include "DatePicker.h"

namespace md3e {

DatePicker::DatePicker(QQuickItem *parent) : DateCalendarBase(false, parent) {}

DatePickerState *DatePicker::state() const
{
    return static_cast<DatePickerState *>(calendarState());
}

void DatePicker::setState(DatePickerState *value)
{
    if (state() == value)
        return;
    if (state())
        disconnect(state(), &QObject::destroyed, this, &DatePicker::stateChanged);
    setCalendarState(value);
    if (value)
        connect(value, &QObject::destroyed, this, &DatePicker::stateChanged);
    emit stateChanged();
}

} // namespace md3e
