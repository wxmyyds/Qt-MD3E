import QtQuick

DateCalendarBase {
    id: root
    required property DateRangePickerState state
    _isRange: true
    _stateObj: state
}
