import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Color
import MD3E.Theme
import MD3E.Components

ApplicationWindow {
    id: window

    width: 1280
    height: 800
    minimumWidth: 900
    minimumHeight: 560
    visible: true
    title: "Qt-MD3E 画廊"
    color: Appearance.colors.colLayer0

    Gallery {
        id: gallery
        anchors.fill: parent
    }
}
