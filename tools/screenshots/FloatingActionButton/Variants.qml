pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 456
    height: 280
    Column {
        anchors.centerIn: parent
        spacing: 36
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 36
            M.FloatingActionButton {
                anchors.verticalCenter: parent.verticalCenter
                Accessible.name: "Create"
                onClick: () => {}
                MaterialSymbol { text: "add" }
            }
            M.MediumFloatingActionButton {
                anchors.verticalCenter: parent.verticalCenter
                Accessible.name: "Create"
                onClick: () => {}
                MaterialSymbol { text: "add" }
            }
            M.LargeFloatingActionButton {
                anchors.verticalCenter: parent.verticalCenter
                Accessible.name: "Create"
                onClick: () => {}
                MaterialSymbol { text: "add" }
            }
        }
        Row {
            spacing: 14
            Repeater {
                model: ["primaryContainer", "secondaryContainer", "tertiaryContainer", "primary", "secondary", "tertiary"]
                delegate: M.FloatingActionButton {
                    required property string modelData
                    containerColor: Theme.colors[modelData]
                    Accessible.name: "Edit"
                    onClick: () => {}
                    MaterialSymbol { text: "edit" }
                }
            }
        }
    }
}
