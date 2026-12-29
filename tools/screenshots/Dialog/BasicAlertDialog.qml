import QtQuick
import MD3E.Components as M
import MD3E.Theme

Item {
    width: 520
    height: 520
    property int settleMs: 700

    M.BasicAlertDialog {
        id: dialog
        visibleInOverlay: true
        Rectangle {
            width: 360
            height: 196
            radius: 28
            color: Theme.colors.surfaceContainerHigh
            Column {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 16
                Text {
                    text: qsTr("Custom alert content")
                    color: Theme.colors.onSurface
                    font.pixelSize: 24
                }
                Text {
                    text: qsTr("BasicAlertDialog accepts arbitrary content.")
                    color: Theme.colors.onSurfaceVariant
                    wrapMode: Text.Wrap
                    width: parent.width
                }
                M.TextButton {
                    anchors.right: parent.right
                    onClick: () => dialog.close()
                    Text { text: qsTr("Close") }
                }
            }
        }
    }
}
