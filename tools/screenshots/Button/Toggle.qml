pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 468
    height: 164
    Column {
        anchors.centerIn: parent
        spacing: 20
        Repeater {
            model: [false, true]
            delegate: Row {
                id: group
                required property bool modelData
                spacing: 12
                M.ToggleButton {
                    checked: group.modelData
                    onCheckedChange: value => checked = value
                    Text { text: "Filled" }
                }
                M.ElevatedToggleButton {
                    checked: group.modelData
                    onCheckedChange: value => checked = value
                    Text { text: "Elevated" }
                }
                M.FilledTonalToggleButton {
                    checked: group.modelData
                    onCheckedChange: value => checked = value
                    Text { text: "Tonal" }
                }
                M.OutlinedToggleButton {
                    checked: group.modelData
                    onCheckedChange: value => checked = value
                    Text { text: "Outlined" }
                }
            }
        }
    }
}
