pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 408
    height: 244
    Column {
        anchors.centerIn: parent
        spacing: 24
        M.ButtonGroup {
            anchors.horizontalCenter: parent.horizontalCenter
            M.ButtonGroup.ClickableItem { label: "Day"; onClick: () => {} }
            M.ButtonGroup.ClickableItem { label: "Week"; onClick: () => {} }
            M.ButtonGroup.ClickableItem { label: "Month"; onClick: () => {} }
        }
        M.ButtonGroup {
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalArrangement: M.ButtonGroupDefaults.connectedSpaceBetweenArrangement
            M.ButtonGroup.ToggleableItem {
                label: "Day"
                checked: false
                onCheckedChange: value => checked = value
                shapes: M.ButtonGroupDefaults.connectedLeadingButtonShapes()
            }
            M.ButtonGroup.ToggleableItem {
                label: "Week"
                checked: true
                onCheckedChange: value => checked = value
                shapes: M.ButtonGroupDefaults.connectedMiddleButtonShapes()
            }
            M.ButtonGroup.ToggleableItem {
                label: "Month"
                checked: false
                onCheckedChange: value => checked = value
                shapes: M.ButtonGroupDefaults.connectedTrailingButtonShapes()
            }
        }
        M.ButtonGroup {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 238
            Repeater {
                model: ["Day", "Week", "Month", "Year"]
                delegate: M.ButtonGroup.ClickableItem {
                    required property string modelData
                    label: modelData
                    onClick: () => {}
                }
            }
        }
    }
}
