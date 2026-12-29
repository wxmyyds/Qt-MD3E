pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 796
    height: 316
    Row {
        anchors.centerIn: parent
        spacing: 24
        M.DatePicker {
            width: 360
            state: M.DatePickerState {
                initialDisplayMode: M.DisplayMode.Input
                initialSelectedDateMillis: Date.UTC(2025, 4, 16)
            }
        }
        M.DateRangePicker {
            width: 360
            state: M.DateRangePickerState {
                initialDisplayMode: M.DisplayMode.Input
                initialSelectedStartDateMillis: Date.UTC(2025, 4, 12)
                initialSelectedEndDateMillis: Date.UTC(2025, 4, 18)
            }
        }
    }
}
