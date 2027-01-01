#include "DateRangePicker.h"

namespace md3e {

DateRangePicker::DateRangePicker(QQuickItem *parent) : DateCalendarBase(true, parent) {}

DateRangePickerState *DateRangePicker::state() const
{
    return static_cast<DateRangePickerState *>(calendarState());
}

void DateRangePicker::setState(DateRangePickerState *value)
{
    if (state() == value)
        return;
    if (state())
        disconnect(state(), &QObject::destroyed, this, &DateRangePicker::stateChanged);
    setCalendarState(value);
    if (value)
        connect(value, &QObject::destroyed, this, &DateRangePicker::stateChanged);
    emit stateChanged();
}

} // namespace md3e
