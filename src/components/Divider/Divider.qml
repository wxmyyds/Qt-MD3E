import QtQuick
import MD3E.Theme

Item {
    id: root
    property int orientation: Qt.Horizontal
    property real startInset: 0
    property real endInset: 0
    property real thickness: Appearance.divider.thickness
    property color color: Appearance.divider.color

    implicitWidth: orientation === Qt.Vertical ? line.weight : 0
    implicitHeight: orientation === Qt.Horizontal ? line.weight : 0
    Accessible.ignored: true

    Rectangle {
        id: line
        readonly property bool vertical: root.orientation === Qt.Vertical
        readonly property real weight: Number.isFinite(root.thickness) ? Math.max(0, root.thickness) : 0
        readonly property real start: Math.max(0, root.startInset)
        readonly property real end: Math.max(0, root.endInset)
        readonly property real length: (vertical ? root.height : root.width) - start - end
        visible: (vertical || root.orientation === Qt.Horizontal) && weight > 0 && length > 0
        x: vertical ? (root.width - width) / 2 : root.LayoutMirroring.enabled ? end : start
        y: vertical ? start : (root.height - height) / 2
        width: vertical ? Math.min(weight, root.width) : Math.max(0, length)
        height: vertical ? Math.max(0, length) : Math.min(weight, root.height)
        color: root.color
    }
}
