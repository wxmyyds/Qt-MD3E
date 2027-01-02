#pragma once

#include "../TimePicker/TimeControl.h"
#include "../TimeInputColors/TimeInputColors.h"

namespace md3e {

class TimeDigit;

class TimeInput : public TimeFieldControl {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(md3e::TimeInputColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
  public:
    explicit TimeInput(QQuickItem *parent = nullptr);
    ~TimeInput() override;
    TimeInputColors *colors() const { return static_cast<TimeInputColors *>(colorObject()); }
    void setColors(TimeInputColors *value) { setColorObject(value); }
  private:
    friend class TimeDigit;
    void arrange() override;
    TimeDigit *const m_hours;
    TimeDigit *const m_minutes;
};

} // namespace md3e
