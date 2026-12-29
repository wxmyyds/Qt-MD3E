import QtQuick
import QtQuick.Layouts

Item {
    id: root
    property real thickness: DividerDefaults.thickness
    property color color: DividerDefaults.color

    implicitWidth: parent ? parent.width : 0
    implicitHeight: line.weight
    // Fill the allocated width without feeding the previous width back into intrinsic measurement.
    Layout.preferredWidth: 0
    Layout.fillWidth: true
    Accessible.ignored: true

    Rectangle {
        id: line
        readonly property real weight: Number.isFinite(root.thickness) ? Math.max(0, root.thickness) : 0
        visible: weight > 0 && root.width > 0
        y: (root.height - height) / 2
        width: Math.max(0, root.width)
        height: Math.min(weight, Math.max(weight, root.height))
        color: root.color
    }
}
