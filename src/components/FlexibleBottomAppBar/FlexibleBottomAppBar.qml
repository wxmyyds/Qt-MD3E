import QtQuick
import MD3E.Theme

Item {
    id: root
    default property alias content: items.content
    property color containerColor: BottomAppBarDefaults.containerColor
    property color contentColor: _spec.contentColorFor(containerColor)
    property var contentPadding: BottomAppBarDefaults.flexibleContentPadding
    property var horizontalArrangement: BottomAppBarDefaults.flexibleHorizontalArrangement
    property real expandedHeight: BottomAppBarDefaults.flexibleBottomAppBarHeight
    property rect windowInsets: BottomAppBarDefaults.windowInsets
    property BottomAppBarScrollBehavior scrollBehavior: null

    readonly property QtObject _spec: Appearance.toolbar
    readonly property QtObject _toolbarPalette: QtObject {
        readonly property color contentColor: root.contentColor
        readonly property bool vibrant: Qt.colorEqual(root.containerColor, root._spec.vibrantContainerColor)
        readonly property color selectedContainerColor: vibrant ? root._spec.vibrantSelectedContainerColor : root._spec.standardSelectedContainerColor
        readonly property color selectedContentColor: vibrant ? root._spec.vibrantSelectedContentColor : root._spec.standardSelectedContentColor
    }
    readonly property real _bodyHeight: Number.isFinite(expandedHeight) && expandedHeight > 0 ? expandedHeight : _spec.containerSize
    readonly property real _full: Math.max(_bodyHeight, items.implicitHeight + contentPadding.top + contentPadding.bottom) + windowInsets.y + windowInsets.height
    readonly property real _offset: scrollBehavior?._offset ?? 0
    implicitWidth: items.implicitWidth + contentPadding.start + contentPadding.end + windowInsets.x + windowInsets.width
    implicitHeight: Math.max(0, _full + _offset)
    LayoutMirroring.childrenInherit: true
    Accessible.role: Accessible.ToolBar
    clip: _offset < 0
    Binding { target: root.scrollBehavior; property: "_limit"; when: !!root.scrollBehavior; value: -root._full }
    Rectangle {
        anchors.fill: parent
        color: root.containerColor
        // Catch blank-space presses without adding an interaction state to the container.
        MouseArea { anchors.fill: parent }
    }
    ToolbarItems {
        id: items
        objectName: "toolbarContent"
        width: Math.max(0, root.width - root.windowInsets.x - root.windowInsets.width - root.contentPadding.start - root.contentPadding.end)
        height: root._full - root.windowInsets.y - root.windowInsets.height - root.contentPadding.top - root.contentPadding.bottom
        x: root.windowInsets.x + (root.LayoutMirroring.enabled ? root.contentPadding.end : root.contentPadding.start)
        y: root.windowInsets.y + root.contentPadding.top
        arrangement: root.horizontalArrangement
        // The bottom inset and the space below the actions can scroll away first.
        available: root.enabled && root.visible && root.height >= y + (height + implicitHeight) / 2
        onAvailableChanged: Qt.callLater(navigation.reconcile)
        colorsContext: root._toolbarPalette
    }
    Keys.onPressed: event => navigation.navigate(event)
    ToolbarNavigation { id: navigation; owner: root; targets: [items]; fallback: null }
    DragHandler {
        target: null
        enabled: root.visible && root.enabled && !!root.scrollBehavior?._draggable
        xAxis.enabled: false
        property real start
        onActiveChanged: {
            if (active) { root.scrollBehavior._snap.stop(); start = root._offset; }
            else if (enabled) root.scrollBehavior._settle();
        }
        onActiveTranslationChanged: if (active) root.scrollBehavior.state.heightOffset = start - activeTranslation.y
    }
}
