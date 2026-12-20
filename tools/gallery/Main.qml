import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: window

    property alias wallpaperSeed: gallery.wallpaperSeed

    width: 1280
    height: 800
    minimumWidth: 900
    minimumHeight: 560
    visible: true
    title: "Qt-MD3E 画廊"
    color: gallery.color

    Gallery {
        id: gallery
        anchors.fill: parent
    }
}
