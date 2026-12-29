import QtQuick
import QtQuick.Layouts
import MD3E.Components as M

Item {
    width: 760
    height: 620
    property int settleMs: 600

    Row {
        anchors.centerIn: parent
        spacing: 24

        M.TimePicker {
            objectName: "dialPicker"
            state: M.TimePickerState {
                initialHour: 19
                initialMinute: 5
                is24hour: true
            }
            layoutType: M.TimePickerLayoutType.Vertical
        }

        Column {
            spacing: 24
            M.TimeInput {
                objectName: "timeInput"
                state: M.TimePickerState {
                    initialHour: 7
                    initialMinute: 30
                    is24hour: false
                }
            }
            M.TimeScroll {
                objectName: "timeScroll"
                state: M.TimePickerState {
                    initialHour: 14
                    initialMinute: 25
                    is24hour: true
                }
            }
        }
    }
}
