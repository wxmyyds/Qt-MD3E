import QtQuick

QtObject {
    property int initialHour: 0
    property int initialMinute: 0
    property bool is24hour: !Qt.locale().timeFormat(Locale.ShortFormat).toLowerCase().includes("ap")

    property int hour: 0
    property int minute: 0
    property int hourInput: 0
    property int minuteInput: 0
    property int selection: TimePickerSelectionMode.Hour

    readonly property bool isPm: hour >= 12
    function _validHour(value) {
        return value >= 0 && value <= 23 && (is24hour || (value >= 12) === (hour >= 12));
    }
    function _validMinute(value) { return value >= 0 && value <= 59; }
    readonly property bool isHourInputValid: _validHour(hourInput)
    readonly property bool isMinuteInputValid: _validMinute(minuteInput)
    readonly property bool isInputValid: isHourInputValid && isMinuteInputValid

    Component.onCompleted: {
        hour = Math.max(0, Math.min(23, initialHour));
        minute = Math.max(0, Math.min(59, initialMinute));
        hourInput = hour;
        minuteInput = minute;
    }

    onHourChanged: hourInput = hour
    onMinuteChanged: minuteInput = minute
    onHourInputChanged: if (_validHour(hourInput)) hour = hourInput
    onMinuteInputChanged: if (_validMinute(minuteInput)) minute = minuteInput
}
