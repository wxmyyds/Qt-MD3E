import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 520
    height: 220
    property int settleMs: 600

    Row {
        anchors.centerIn: parent
        spacing: 32

        Column {
            spacing: 12
            M.Badge {}
            Text { text: qsTr("Dot"); color: Theme.colors.onSurface }
        }

        Column {
            spacing: 12
            M.Badge {
                content: Component { Text { text: "12" } }
            }
            Text { text: qsTr("Count"); color: Theme.colors.onSurface }
        }

        M.BadgedBox {
            width: 72
            height: 72
            badge: Component {
                M.Badge {
                    content: Component { Text { text: "3" } }
                }
            }
            M.IconButton {
                anchors.centerIn: parent
                onClick: () => {}
                Accessible.name: qsTr("Inbox")
                MaterialSymbol { text: "mail" }
            }
        }

        Column {
            spacing: 12
            M.Badge {
                content: Component { Text { text: "NEW" } }
            }
            Text { text: qsTr("Label"); color: Theme.colors.onSurface }
        }
    }
}
