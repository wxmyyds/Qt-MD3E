#pragma once

#include "DateCalendarBase.h"
#include "../DatePickerState/DatePickerState.h"

namespace md3e {

class DatePicker : public DateCalendarBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(DatePickerState *state READ state WRITE setState NOTIFY stateChanged REQUIRED FINAL)

  public:
    explicit DatePicker(QQuickItem *parent = nullptr);
    DatePickerState *state() const;
    void setState(DatePickerState *value);

  signals:
    void stateChanged();
};

} // namespace md3e
