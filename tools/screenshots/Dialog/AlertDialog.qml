import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    width: 520
    height: 520
    property int settleMs: 700

    M.AlertDialog {
        id: dialog
        visibleInOverlay: true
        icon: MaterialSymbol { text: "delete" }
        title: Text { text: qsTr("Delete this item?") }
        text: Text { text: qsTr("This action cannot be undone.") }
        confirmButton: M.TextButton {
            onClick: () => dialog.close()
            Text { text: qsTr("Delete") }
        }
        dismissButton: M.TextButton {
            onClick: () => dialog.close()
            Text { text: qsTr("Cancel") }
        }
    }
}
