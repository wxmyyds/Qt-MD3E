import QtQuick

DateCalendarBase {
    id: root
    required property DatePickerState state
    _isRange: false
    _stateObj: state
}
