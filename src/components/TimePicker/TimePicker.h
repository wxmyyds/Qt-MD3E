#pragma once

#include "TimeControl.h"
#include "../TimePickerColors/TimePickerColors.h"

namespace md3e {

class TimeButton;
class TimeClockDial;

class TimePicker : public TimeControl {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(md3e::TimePickerColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(int layoutType READ layoutType WRITE setLayoutType NOTIFY layoutTypeChanged FINAL)
  public:
    explicit TimePicker(QQuickItem *parent = nullptr);
    TimePickerColors *colors() const { return static_cast<TimePickerColors *>(colorObject()); }
    void setColors(TimePickerColors *value) { setColorObject(value); }
    int layoutType() const { return m_layoutType; }
    void setLayoutType(int value);
  signals:
    void layoutTypeChanged();
  protected:
    void componentComplete() override;
  private:
    void arrange() override;
    TimeButton *const m_hours;
    TimeButton *const m_minutes;
    TimeClockDial *const m_dial;
    int m_layoutType;
};

} // namespace md3e
