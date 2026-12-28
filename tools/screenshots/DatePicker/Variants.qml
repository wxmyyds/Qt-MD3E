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

        M.DatePicker {
            objectName: "singleDatePicker"
            width: 360
            height: implicitHeight
            state: M.DatePickerState {
                initialSelectedDateMillis: Date.UTC(2025, 4, 16)
                initialDisplayedMonthMillis: Date.UTC(2025, 4, 1)
            }
        }

        M.DateRangePicker {
            objectName: "rangeDatePicker"
            width: 360
            height: implicitHeight
            state: M.DateRangePickerState {
                initialSelectedStartDateMillis: Date.UTC(2025, 4, 12)
                initialSelectedEndDateMillis: Date.UTC(2025, 4, 18)
                initialDisplayedMonthMillis: Date.UTC(2025, 4, 1)
            }
        }
    }
}
