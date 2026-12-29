import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    width: 412
    height: 156
    Column {
        anchors.centerIn: parent
        spacing: 12
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16
            M.Button {
                onClick: () => {}
                MaterialSymbol { text: "add" }
                Text { text: "Create" }
            }
            M.FilledTonalButton { onClick: () => {}; Text { text: "Edit" } }
            M.ElevatedButton { onClick: () => {}; Text { text: "Share" } }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16
            M.OutlinedButton { onClick: () => {}; Text { text: "Cancel" } }
            M.TextButton { onClick: () => {}; Text { text: "Skip" } }
            M.Button { enabled: false; onClick: () => {}; Text { text: "Save" } }
        }
    }
}
