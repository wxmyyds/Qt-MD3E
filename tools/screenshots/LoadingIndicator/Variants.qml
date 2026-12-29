import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    width: 620
    height: 260
    property int settleMs: 700

    Row {
        anchors.centerIn: parent
        spacing: 40

        Column {
            spacing: 12
            M.LoadingIndicator {
                objectName: "defaultIndeterminate"
                width: 48
                height: 48
            }
            Text { text: qsTr("Indeterminate"); color: Theme.colors.onSurface }
        }

        Column {
            spacing: 12
            M.LoadingIndicator {
                objectName: "defaultDeterminate"
                width: 48
                height: 48
                progress: 0.65
            }
            Text { text: qsTr("Determinate"); color: Theme.colors.onSurface }
        }

        Column {
            spacing: 12
            M.ContainedLoadingIndicator {
                objectName: "containedIndeterminate"
                width: 64
                height: 64
            }
            Text { text: qsTr("Contained"); color: Theme.colors.onSurface }
        }

        Column {
            spacing: 12
            M.ContainedLoadingIndicator {
                objectName: "containedDeterminate"
                width: 64
                height: 64
                progress: 0.65
            }
            Text { text: qsTr("Contained progress"); color: Theme.colors.onSurface }
        }
    }
}
