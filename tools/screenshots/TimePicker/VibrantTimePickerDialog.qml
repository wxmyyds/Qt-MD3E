import QtQuick
import MD3E.Components as M

Item {
    width: 520
    height: 620
    property int settleMs: 700

    M.VibrantTimePickerDialog {
        id: dialog
        visibleInOverlay: true
        confirmButton: M.TextButton {
            onClick: () => dialog.close()
            Text { text: qsTr("Confirm") }
        }
        dismissButton: M.TextButton {
            onClick: () => dialog.close()
            Text { text: qsTr("Cancel") }
        }
        content: M.TimePicker {
            state: M.TimePickerState {
                initialHour: 7
                initialMinute: 30
                is24hour: false
            }
        }
    }
}
