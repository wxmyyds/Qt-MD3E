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
            M.ButtonGroupClickableItem { label: "Day"; onClick: () => {} }
            M.ButtonGroupClickableItem { label: "Week"; onClick: () => {} }
            M.ButtonGroupClickableItem { label: "Month"; onClick: () => {} }
        }
        M.ButtonGroup {
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalArrangement: M.ButtonGroupDefaults.connectedSpaceBetweenArrangement
            M.ButtonGroupToggleableItem {
                label: "Day"
                checked: false
                onCheckedChange: value => checked = value
                shapes: M.ButtonGroupDefaults.connectedLeadingButtonShapes()
            }
            M.ButtonGroupToggleableItem {
                label: "Week"
                checked: true
                onCheckedChange: value => checked = value
                shapes: M.ButtonGroupDefaults.connectedMiddleButtonShapes()
            }
            M.ButtonGroupToggleableItem {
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
                delegate: M.ButtonGroupClickableItem {
                    required property string modelData
                    label: modelData
                    onClick: () => {}
                }
            }
        }
    }
}
