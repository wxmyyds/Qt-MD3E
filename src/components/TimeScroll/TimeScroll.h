#pragma once

#include "../TimePicker/TimeControl.h"
#include "../TimePickerColors/TimePickerColors.h"

namespace md3e {

class ScrollField;
class ScrollFieldColors;

class TimeScroll : public TimeFieldControl {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(md3e::TimePickerColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)

  public:
    explicit TimeScroll(QQuickItem *parent = nullptr);
    TimePickerColors *colors() const { return static_cast<TimePickerColors *>(colorObject()); }
    void setColors(TimePickerColors *value) { setColorObject(value); }

  protected:
    void componentComplete() override;

  private:
    void arrange() override;
    ScrollFieldColors *const m_wheelColors;
    ScrollField *const m_hours;
    ScrollField *const m_minutes;
    QPointer<TimePickerState> m_wheelState;
    bool m_updating = false;
};

} // namespace md3e
