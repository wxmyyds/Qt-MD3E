import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 620
    height: 300
    property int settleMs: 700

    Column {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 28

        M.Snackbar {
            objectName: "standaloneSnackbar"
            width: 520
            content: Text { text: qsTr("Saved to drafts") }
            action: M.TextButton {
                onClick: () => {}
                Text { text: qsTr("Undo") }
            }
            dismissAction: M.IconButton {
                Accessible.name: qsTr("Dismiss")
                onClick: () => {}
                MaterialSymbol { text: "close" }
            }
        }

        Item {
            width: parent.width
            height: 100
            M.SnackbarHostState { id: hostState }
            M.SnackbarHost {
                id: host
                width: parent.width
                height: parent.height
                hostState: hostState
            }
            Component.onCompleted: hostState.showSnackbar(qsTr("Message sent"), qsTr("View"), true, M.SnackbarDuration.Indefinite)
        }
    }
}
