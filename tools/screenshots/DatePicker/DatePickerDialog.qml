import QtQuick
import MD3E.Components as M

Item {
    width: 520
    height: 680
    property int settleMs: 700

    M.DatePickerDialog {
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
        M.DatePicker {
            width: 360
            height: implicitHeight
            state: M.DatePickerState {
                initialSelectedDateMillis: Date.UTC(2025, 4, 16)
                initialDisplayedMonthMillis: Date.UTC(2025, 4, 1)
            }
        }
    }
}
