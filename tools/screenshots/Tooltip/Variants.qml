import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    width: 616
    height: 224
    property int settleMs: 700

    function prepare() { box.state.show(); }

    Row {
        anchors.centerIn: parent
        spacing: 24

        M.PlainTooltip {
            objectName: "plainTooltip"
            anchors.verticalCenter: parent.verticalCenter
            height: implicitHeight
            content: Component { Text { text: qsTr("Copy") } }
        }

        M.RichTooltip {
            objectName: "richTooltip"
            maxWidth: 284
            height: implicitHeight
            title: Text { text: qsTr("Keyboard shortcut") }
            text: Text { text: qsTr("Press Ctrl+C to copy the selected content.") }
            action: M.TextButton {
                onClick: () => {}
                Text { text: qsTr("Got it") }
            }
        }

        M.TooltipBox {
            id: box
            objectName: "tooltipBox"
            anchors.verticalCenter: parent.verticalCenter
            width: 108
            height: 48
            positioning: M.TooltipAnchorPosition.Below
            enableUserInput: false
            state: M.TooltipState {
                isPersistent: true
            }
            tooltip: Component {
                M.PlainTooltip {
                    content: Component { Text { text: qsTr("More options") } }
                }
            }
            M.Button {
                anchors.fill: parent
                onClick: () => {}
                Text { text: qsTr("Anchor") }
            }
        }
    }
}
