import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    width: 620
    height: 408
    property int settleMs: 700

    Column {
        anchors.centerIn: parent
        width: 420
        spacing: 28

        Column {
            spacing: 8
            width: parent.width
            M.LinearProgressIndicator { width: parent.width; progress: 0.65 }
            M.LinearProgressIndicator { width: parent.width; progress: NaN }
            Text { text: qsTr("LinearProgressIndicator"); color: Theme.colors.onSurface }
        }

        Row {
            spacing: 36
            M.CircularProgressIndicator {
                progress: 0.65
                width: 56
                height: 56
            }
            M.CircularProgressIndicator {
                progress: NaN
                width: 56
                height: 56
            }
            Column {
                Text { text: qsTr("Circular determinate"); color: Theme.colors.onSurface }
                Text { text: qsTr("Circular indeterminate"); color: Theme.colors.onSurfaceVariant }
            }
        }

        Column {
            spacing: 8
            width: parent.width
            M.LinearWavyProgressIndicator { width: parent.width; progress: 0.65 }
            M.LinearWavyProgressIndicator { width: parent.width; progress: NaN }
            Text { text: qsTr("LinearWavyProgressIndicator"); color: Theme.colors.onSurface }
        }

        Row {
            spacing: 36
            M.CircularWavyProgressIndicator {
                progress: 0.65
                width: 64
                height: 64
            }
            M.CircularWavyProgressIndicator {
                progress: NaN
                width: 64
                height: 64
            }
            Text { text: qsTr("CircularWavyProgressIndicator"); color: Theme.colors.onSurface }
        }
    }
}
