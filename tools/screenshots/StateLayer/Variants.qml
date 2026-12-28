import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

Item {
    width: 620
    height: 220
    property int settleMs: 600

    Row {
        anchors.centerIn: parent
        spacing: 20

        Repeater {
            model: ["hovered", "focused", "pressed", "dragged"]
            delegate: Column {
                width: 130
                spacing: 10
                Rectangle {
                    width: 130
                    height: 64
                    radius: 16
                    color: Theme.colors.primaryContainer
                    M.StateLayer {
                        anchors.fill: parent
                        layerRadius: parent.radius
                        color: Theme.colors.onPrimaryContainer
                        hovered: modelData === "hovered"
                        focused: modelData === "focused"
                        pressed: modelData === "pressed"
                        dragged: modelData === "dragged"
                    }
                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        color: Theme.colors.onPrimaryContainer
                    }
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: {
                        switch (modelData) {
                        case "hovered": return "8%";
                        case "focused": return "10%";
                        case "pressed": return "10%";
                        default: return "16%";
                        }
                    }
                    color: Theme.colors.onSurfaceVariant
                }
            }
        }
    }
}
