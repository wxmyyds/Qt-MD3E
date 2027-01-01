#pragma once

#include <QObject>
#include <QQmlParserStatus>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class TimePickerState : public QObject, public QQmlParserStatus {
    Q_OBJECT
    QML_ELEMENT
    Q_INTERFACES(QQmlParserStatus)

    Q_PROPERTY(int initialHour READ initialHour WRITE setInitialHour NOTIFY initialHourChanged FINAL)
    Q_PROPERTY(int initialMinute READ initialMinute WRITE setInitialMinute NOTIFY initialMinuteChanged FINAL)
    Q_PROPERTY(bool is24hour READ is24hour WRITE setIs24hour NOTIFY is24hourChanged FINAL)
    Q_PROPERTY(int hour READ hour WRITE setHour NOTIFY hourChanged FINAL)
    Q_PROPERTY(int minute READ minute WRITE setMinute NOTIFY minuteChanged FINAL)
    Q_PROPERTY(int hourInput READ hourInput WRITE setHourInput NOTIFY hourInputChanged FINAL)
    Q_PROPERTY(int minuteInput READ minuteInput WRITE setMinuteInput NOTIFY minuteInputChanged FINAL)
    Q_PROPERTY(int selection READ selection WRITE setSelection NOTIFY selectionChanged FINAL)
    Q_PROPERTY(bool isPm READ isPm NOTIFY isPmChanged FINAL)
    Q_PROPERTY(bool isHourInputValid READ isHourInputValid NOTIFY isHourInputValidChanged FINAL)
    Q_PROPERTY(bool isMinuteInputValid READ isMinuteInputValid NOTIFY isMinuteInputValidChanged FINAL)
    Q_PROPERTY(bool isInputValid READ isInputValid NOTIFY isInputValidChanged FINAL)

  public:
    explicit TimePickerState(QObject *parent = nullptr);

    int initialHour() const { return m_initialHour; }
    void setInitialHour(int value);
    int initialMinute() const { return m_initialMinute; }
    void setInitialMinute(int value);
    bool is24hour() const { return m_time.is24hour; }
    void setIs24hour(bool value);
    int hour() const { return m_time.hour; }
    void setHour(int value);
    int minute() const { return m_time.minute; }
    void setMinute(int value);
    int hourInput() const { return m_time.hourInput; }
    void setHourInput(int value);
    int minuteInput() const { return m_time.minuteInput; }
    void setMinuteInput(int value);
    int selection() const { return m_selection; }
    void setSelection(int value);

    bool isPm() const { return m_time.pm(); }
    bool isHourInputValid() const { return m_time.validHour(); }
    bool isMinuteInputValid() const { return m_time.validMinute(); }
    bool isInputValid() const { return m_time.valid(); }

  signals:
    void initialHourChanged();
    void initialMinuteChanged();
    void is24hourChanged();
    void hourChanged();
    void minuteChanged();
    void hourInputChanged();
    void minuteInputChanged();
    void selectionChanged();
    void isPmChanged();
    void isHourInputValidChanged();
    void isMinuteInputValidChanged();
    void isInputValidChanged();

  protected:
    void classBegin() override {}
    void componentComplete() override;

  private:
    struct Time {
        int hour = 0;
        int minute = 0;
        int hourInput = 0;
        int minuteInput = 0;
        bool is24hour = false;

        bool pm() const { return hour >= 12; }
        bool validHour() const { return hourInput >= 0 && hourInput <= 23 && (is24hour || (hourInput >= 12) == pm()); }
        bool validMinute() const { return minuteInput >= 0 && minuteInput <= 59; }
        bool valid() const { return validHour() && validMinute(); }
    };
    void updateTime(Time next);

    Time m_time;
    int m_initialHour = 0;
    int m_initialMinute = 0;
    int m_selection = 0; // TimePickerSelectionMode.Hour
};

} // namespace md3e
