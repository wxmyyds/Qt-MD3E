import QtQuick
import MD3E.Components as M

Item {
    width: 520
    height: 620
    property int settleMs: 700

    M.TimePickerDialog {
        id: dialog
        visibleInOverlay: true
        confirmButton: M.TextButton {
            onClick: () => dialog.close()
            Text { text: qsTr("OK") }
        }
        dismissButton: M.TextButton {
            onClick: () => dialog.close()
            Text { text: qsTr("Cancel") }
        }
        content: M.TimePicker {
            state: M.TimePickerState {
                initialHour: 19
                initialMinute: 5
                is24hour: true
            }
        }
    }
}
