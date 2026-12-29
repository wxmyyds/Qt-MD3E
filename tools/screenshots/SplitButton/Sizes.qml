pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 468
    height: 492
    Column {
        anchors.centerIn: parent
        spacing: 16
        Repeater {
            model: [32, 40, 56, 96, 136]
            delegate: M.SplitButtonLayout {
                id: pair
                required property int modelData
                anchors.horizontalCenter: parent.horizontalCenter
                leadingButton: M.SplitButtonDefaults.LeadingButton {
                    minContainerHeight: pair.modelData
                    onClick: () => {}
                    MaterialSymbol { text: "send" }
                    Text { text: "Send" }
                }
                trailingButton: M.SplitButtonDefaults.TrailingButton {
                    minContainerHeight: pair.modelData
                    onClick: () => {}
                    Accessible.name: "More options"
                    MaterialSymbol { text: "keyboard_arrow_down" }
                }
            }
        }
    }
}
