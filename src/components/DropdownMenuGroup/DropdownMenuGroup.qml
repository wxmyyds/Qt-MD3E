pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme

Item {
    id: root

    property MenuGroupShapes shapes: MenuDefaults.groupShapes()
    property color containerColor: MenuDefaults.groupStandardContainerColor
    property real tonalElevation: MenuDefaults.tonalElevation
    property real shadowElevation: MenuDefaults.shadowElevation
    property var contentPadding: ({ start: 4, top: 4, end: 4, bottom: 4 })
    default property alias content: col.data
    readonly property bool _isMenuGroup: true

    readonly property bool _rtl: LayoutMirroring.enabled
    property bool _wasHovered: false
    readonly property bool _hovered: groupHover.hovered
    on_HoveredChanged: if (_hovered) _wasHovered = true

    readonly property var _targetShape: (_wasHovered && !_hovered && shapes) ? shapes.inactiveShape : (shapes ? shapes.shape : 16)
    readonly property real _padStart: contentPadding?.start ?? 4
    readonly property real _padEnd: contentPadding?.end ?? 4
    readonly property real _padTop: contentPadding?.top ?? 4
    readonly property real _padBot: contentPadding?.bottom ?? 4

    property bool _ready: false
    Component.onCompleted: {
        _syncChildrenWidth();
        _ready = true;
    }

    function _corner(spec, key, fallbackKey) {
        const limit = Math.min(width, height) / 2;
        if (typeof spec === "number") return Math.max(0, Math.min(spec, limit));
        if (spec && typeof spec === "object") {
            let v = spec[key];
            if (v === undefined && fallbackKey) v = spec[fallbackKey];
            return Math.max(0, Math.min(v ?? 0, limit));
        }
        return 0;
    }

    property real _tl: _corner(_targetShape, _rtl ? "topEnd" : "topStart", "topLeft")
    property real _tr: _corner(_targetShape, _rtl ? "topStart" : "topEnd", "topRight")
    property real _br: _corner(_targetShape, _rtl ? "bottomStart" : "bottomEnd", "bottomRight")
    property real _bl: _corner(_targetShape, _rtl ? "bottomEnd" : "bottomStart", "bottomLeft")

    component CornerAnim: NumberAnimation {
        duration: Appearance.fastSpatial.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.fastSpatial.curve
    }
    Behavior on _tl { enabled: root._ready; CornerAnim {} }
    Behavior on _tr { enabled: root._ready; CornerAnim {} }
    Behavior on _br { enabled: root._ready; CornerAnim {} }
    Behavior on _bl { enabled: root._ready; CornerAnim {} }

    implicitWidth: Math.min(280, Math.max(112, col.implicitWidth + _padStart + _padEnd))
    implicitHeight: col.implicitHeight + _padTop + _padBot
    Layout.fillWidth: true

    function _syncChildrenWidth() {
        for (let i = 0; i < col.children.length; ++i) {
            const ch = col.children[i];
            if (ch && ch instanceof Item)
                ch.width = Qt.binding(() => Math.max(0, root.width - root._padStart - root._padEnd));
        }
    }

    HoverHandler { id: groupHover }

    Rectangle {
        id: surface
        objectName: "dropdownMenuGroupSurface"
        anchors.fill: parent
        color: root.containerColor
        topLeftRadius: root._tl
        topRightRadius: root._tr
        bottomRightRadius: root._br
        bottomLeftRadius: root._bl

        SurfaceShadow {
            targetElevation: root.shadowElevation
            topLeftCorner: surface.topLeftRadius
            topRightCorner: surface.topRightRadius
            bottomRightCorner: surface.bottomRightRadius
            bottomLeftCorner: surface.bottomLeftRadius
            tint: Theme.colors.shadow
        }
    }

    Column {
        id: col
        x: root._rtl ? root._padEnd : root._padStart
        y: root._padTop
        spacing: 2
        onChildrenChanged: root._syncChildrenWidth()
    }
}
