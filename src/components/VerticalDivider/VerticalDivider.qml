import QtQuick
import QtQuick.Layouts

Item {
    id: root
    property real thickness: DividerDefaults.thickness
    property color color: DividerDefaults.color

    implicitWidth: line.weight
    implicitHeight: parent ? parent.height : 0
    Layout.fillHeight: true
    Accessible.ignored: true

    Rectangle {
        id: line
        readonly property real weight: Number.isFinite(root.thickness) ? Math.max(0, root.thickness) : 0
        visible: weight > 0 && root.height > 0
        x: (root.width - width) / 2
        width: Math.min(weight, Math.max(weight, root.width))
        height: Math.max(0, root.height)
        color: root.color
    }
}
