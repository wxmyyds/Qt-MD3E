pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 448
    height: 448
    Column {
        anchors.centerIn: parent
        spacing: 28
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 32
            M.ExtendedFloatingActionButton {
                expanded: true
                onClick: () => {}
                icon: MaterialSymbol { text: "edit" }
                text: Text { text: "Compose" }
            }
            M.ExtendedFloatingActionButton {
                expanded: false
                onClick: () => {}
                icon: MaterialSymbol { text: "edit" }
                text: Text { text: "Compose" }
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 32
            M.SmallExtendedFloatingActionButton {
                expanded: true
                onClick: () => {}
                icon: MaterialSymbol { text: "edit" }
                text: Text { text: "Compose" }
            }
            M.SmallExtendedFloatingActionButton {
                expanded: false
                onClick: () => {}
                icon: MaterialSymbol { text: "edit" }
                text: Text { text: "Compose" }
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 32
            M.MediumExtendedFloatingActionButton {
                expanded: true
                onClick: () => {}
                icon: MaterialSymbol { text: "edit" }
                text: Text { text: "Compose" }
            }
            M.MediumExtendedFloatingActionButton {
                expanded: false
                onClick: () => {}
                icon: MaterialSymbol { text: "edit" }
                text: Text { text: "Compose" }
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 32
            M.LargeExtendedFloatingActionButton {
                expanded: true
                onClick: () => {}
                icon: MaterialSymbol { text: "edit" }
                text: Text { text: "Compose" }
            }
            M.LargeExtendedFloatingActionButton {
                expanded: false
                onClick: () => {}
                icon: MaterialSymbol { text: "edit" }
                text: Text { text: "Compose" }
            }
        }
    }
}
