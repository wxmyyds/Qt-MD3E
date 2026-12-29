pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme

Item {
    id: root

    required property MenuGroupShapes shapes
    property color containerColor: MenuDefaults.groupStandardContainerColor
    property real tonalElevation: MenuDefaults.tonalElevation
    property real shadowElevation: MenuDefaults.shadowElevation
    property var border: null
    property var contentPadding: MenuDefaults.dropdownMenuGroupContentPadding
    property QtObject interactionSource: null
    default property alias content: column.data

    readonly property bool _isMenuGroup: true
    readonly property Flickable _viewport: {
        for (let node = parent; node; node = node.parent) {
            if (node._menuViewport) return node._menuViewport;
        }
        return null;
    }
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property real _start: contentPadding.start ?? 0
    readonly property real _end: contentPadding.end ?? 0
    readonly property real _top: contentPadding.top ?? 0
    readonly property real _bottom: contentPadding.bottom ?? 0
    implicitWidth: column.implicitWidth + _start + _end
    implicitHeight: column.implicitHeight + _top + _bottom
    Layout.fillWidth: true

    HoverHandler {
        id: hover
        property bool visited: false
        onHoveredChanged: if (hovered) visited = true
    }
    onVisibleChanged: if (!visible) hover.visited = false
    Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: hover.hovered }

    function _corner(key) {
        const shape = hover.visited && !hover.hovered ? shapes.inactiveShape : shapes.shape;
        const radius = typeof shape === "number" ? shape : shape[key];
        return Math.max(0, Math.min(radius, width / 2, height / 2));
    }

    component Morph: NumberAnimation {
        duration: Appearance.menu.motion.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.menu.motion.curve
    }

    SearchSurface {
        objectName: "dropdownMenuGroupSurface"
        // A single scrolling group keeps its surface and shadow outside the clip.
        readonly property bool fixedSurface: !!root._viewport?.interactive && root.height === root._viewport.contentHeight
        parent: fixedSurface ? root._viewport.parent : root
        // Reparenting can append the surface after the content column.
        z: -1
        anchors.fill: parent
        baseColor: root.containerColor
        tonalElevation: root.tonalElevation
        shadowElevation: root.shadowElevation
        shadowColor: Theme.colors.shadow
        border.width: root.border?.width ?? 0
        border.color: root.border?.color ?? "transparent"
        topLeftRadius: root._corner(root._rtl ? "topEnd" : "topStart")
        topRightRadius: root._corner(root._rtl ? "topStart" : "topEnd")
        bottomRightRadius: root._corner(root._rtl ? "bottomStart" : "bottomEnd")
        bottomLeftRadius: root._corner(root._rtl ? "bottomEnd" : "bottomStart")
        Behavior on topLeftRadius { enabled: hover.visited; Morph {} }
        Behavior on topRightRadius { enabled: hover.visited; Morph {} }
        Behavior on bottomRightRadius { enabled: hover.visited; Morph {} }
        Behavior on bottomLeftRadius { enabled: hover.visited; Morph {} }
    }

    ColumnLayout {
        id: column
        x: root._rtl ? root._end : root._start
        y: root._top
        width: Math.max(0, root.width - root._start - root._end)
        spacing: 0
    }
}
