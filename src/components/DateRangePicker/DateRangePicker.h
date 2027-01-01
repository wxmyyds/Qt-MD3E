#pragma once

#include "../DatePicker/DateCalendarBase.h"
#include "../DateRangePickerState/DateRangePickerState.h"

namespace md3e {

class DateRangePicker : public DateCalendarBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(DateRangePickerState *state READ state WRITE setState NOTIFY stateChanged REQUIRED FINAL)

  public:
    explicit DateRangePicker(QQuickItem *parent = nullptr);
    DateRangePickerState *state() const;
    void setState(DateRangePickerState *value);

  signals:
    void stateChanged();
};

} // namespace md3e
