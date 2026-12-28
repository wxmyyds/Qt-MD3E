pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Theme

Item {
    id: root
    required property bool expanded
    default property alias content: items.content
    property Component leadingContent: null
    property Component trailingContent: null
    property Component floatingActionButton: null
    property int floatingActionButtonPosition: _vertical ? FloatingToolbarVerticalFabPosition.Bottom : FloatingToolbarHorizontalFabPosition.End
    property FloatingToolbarColors colors: FloatingToolbarColors {}
    property var contentPadding: FloatingToolbarDefaults.contentPadding
    property FloatingToolbarScrollBehavior scrollBehavior: null
    property real shape: FloatingToolbarDefaults.containerShape
    property QtObject animationSpec: FloatingToolbarDefaults.animationSpec()
    property real expandedShadowElevation: _fab ? FloatingToolbarDefaults.containerExpandedElevationWithFab : FloatingToolbarDefaults.containerExpandedElevation
    property real collapsedShadowElevation: _fab ? FloatingToolbarDefaults.containerCollapsedElevationWithFab : FloatingToolbarDefaults.containerCollapsedElevation

    required property bool _vertical
    readonly property QtObject _spec: Appearance.toolbar
    readonly property bool _fab: !!floatingActionButton
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property bool _fabFirst: floatingActionButtonPosition === 0
    readonly property bool _startSide: !_vertical && _rtl ? !_fabFirst : _fabFirst
    readonly property bool _horizontalExit: !!scrollBehavior && [FloatingToolbarExitDirection.Start, FloatingToolbarExitDirection.End].includes(scrollBehavior.exitDirection)
    readonly property bool _negativeExit: !!scrollBehavior && (scrollBehavior.exitDirection === FloatingToolbarExitDirection.Top || scrollBehavior.exitDirection === (_rtl ? FloatingToolbarExitDirection.End : FloatingToolbarExitDirection.Start))
    readonly property real _offset: scrollBehavior?._offset ?? 0
    readonly property real _travel: !parent ? 0 : _horizontalExit ? (_negativeExit ? x + width : parent.width - x) : (_negativeExit ? y + height : parent.height - y)
    // An offset may only consume the margin between the toolbar and its exit edge.
    readonly property bool _exposed: enabled && visible
        && (_offset === 0 || _travel + _offset >= (_horizontalExit ? width : height))
    readonly property QtObject _toolbarPalette: QtObject {
        readonly property color contentColor: root.colors.toolbarContentColor
        readonly property color selectedContainerColor: root.colors._vibrant ? root._spec.vibrantSelectedContainerColor : root._spec.standardSelectedContainerColor
        readonly property color selectedContentColor: root.colors._vibrant ? root._spec.vibrantSelectedContentColor : root._spec.standardSelectedContentColor
    }
    property bool _ready: false
    // Compose exposes animationSpec only on the overload with a FAB.
    readonly property QtObject _motion: _fab ? animationSpec : FloatingToolbarDefaults.animationSpec()
    property real _progress: expanded ? 1 : 0
    Behavior on _progress {
        enabled: root._ready && root.visible && root.enabled
        NumberAnimation {
            duration: root._motion.duration
            easing.type: root._motion.type
            easing.bezierCurve: root._motion.bezierCurve
        }
    }
    readonly property real _fraction: Math.max(0, Math.min(1, _progress))
    readonly property real _spatial: Math.max(0, _progress)
    readonly property real _main: _vertical ? items.implicitHeight : items.implicitWidth
    readonly property real _leading: leading.extent
    readonly property real _trailing: trailing.extent
    readonly property real _head: _vertical ? contentPadding.top : contentPadding.start
    readonly property real _tail: _vertical ? contentPadding.bottom : contentPadding.end
    readonly property real _natural: _main + _head + _tail + _leading + _trailing
    readonly property real _length: _fab ? _natural * _spatial : _main + _head + _tail + (_leading + _trailing) * _spatial
    readonly property real _crossStart: !_vertical ? contentPadding.top : _rtl ? contentPadding.end : contentPadding.start
    readonly property real _crossEnd: !_vertical ? contentPadding.bottom : _rtl ? contentPadding.start : contentPadding.end
    readonly property real _cross: Math.max(_spec.containerSize, _crossStart + _crossEnd
        + Math.max(_vertical ? items.implicitWidth : items.implicitHeight, leading.cross * _fraction, trailing.cross * _fraction))
    function crossPosition(size) { return _crossStart + (_cross - _crossStart - _crossEnd - size) / 2; }
    readonly property real _fabSide: _spec.fabSize + (1 - _fraction) * (_spec.mediumFabSize - _spec.fabSize)
    readonly property real _outerLength: _fab ? Math.max(_spec.mediumFabSize, _natural + _spec.fabGap + _spec.fabSize) : _length
    readonly property real _outerCross: _fab ? Math.max(_cross, _spec.mediumFabSize) : _cross
    readonly property real _barStart: !_fab ? 0 : _startSide ? _spec.fabSize + _spec.fabGap : _natural - _length
    implicitWidth: _vertical ? _outerCross : _outerLength
    implicitHeight: _vertical ? _outerLength : _outerCross
    LayoutMirroring.childrenInherit: true
    Accessible.role: Accessible.ToolBar
    transform: Translate {
        x: root._horizontalExit ? (root._negativeExit ? root._offset : -root._offset) : 0
        y: !root._horizontalExit ? (root._negativeExit ? root._offset : -root._offset) : 0
    }
    Binding { target: root.scrollBehavior; property: "_limit"; when: !!root.scrollBehavior; value: -Math.max(0, root._travel) }
    Component.onCompleted: _ready = true
    onExpandedChanged: if (_ready) Qt.callLater(navigation.reconcile)
    on_ExposedChanged: if (_ready) Qt.callLater(navigation.reconcile)
    Keys.onPressed: event => navigation.navigate(event)

    Rectangle {
        id: surface
        objectName: "toolbarSurface"
        x: root._vertical ? (root.width - width) / 2 : root._barStart
        y: root._vertical ? root._barStart : (root.height - height) / 2
        width: root._vertical ? root._cross : root._length
        height: root._vertical ? root._length : root._cross
        radius: Math.min(root.shape, width / 2, height / 2)
        color: root.colors.toolbarContainerColor
        opacity: root._fab && root._fraction === 0 ? 0 : 1
        SurfaceShadow {
            objectName: "toolbarShadow"
            targetElevation: Math.max(0, root.collapsedShadowElevation + root._fraction * (root.expandedShadowElevation - root.collapsedShadowElevation))
            leftCorner: surface.radius
            tint: root._spec.shadowColor
        }
        MouseArea { anchors.fill: parent }
    }
    // Keep the native Tab chain in logical order, including when the FAB moves.
    Item { id: firstSlot; z: 1 }

    // Each end reveals only its own share of the animated span. The Loader
    // keeps its natural size and cannot overlap the retained actions.
    component Edge: Item {
        required property bool leadingEdge
        property alias sourceComponent: loader.sourceComponent
        readonly property real extent: loader.item ? (root._vertical ? loader.height : loader.width) + root._spec.itemSpacing : 0
        readonly property real cross: root._vertical ? loader.width : loader.height
        readonly property real span: (root._vertical ? loader.height : loader.width) * root._fraction
        readonly property real inset: leadingEdge ? root._head : root._tail
        readonly property bool atStart: root._vertical ? leadingEdge : leadingEdge !== root._rtl
        readonly property bool _toolbarExposed: root._exposed && root.expanded && root._fraction === 1
        enabled: _toolbarExposed
        clip: root._fraction < 1
        opacity: root._fraction
        width: root._vertical ? cross : span
        height: root._vertical ? span : cross
        x: root._vertical ? root.crossPosition(width) : atStart ? inset : parent.width - inset - width
        y: !root._vertical ? root.crossPosition(height) : atStart ? inset : parent.height - inset - height
        Loader {
            id: loader
            readonly property color contentColor: root.colors.toolbarContentColor
            width: item?.implicitWidth ?? 0
            height: item?.implicitHeight ?? 0
            x: !root._vertical && parent.atStart ? parent.width - width : 0
            y: root._vertical && parent.atStart ? parent.height - height : 0
        }
    }
    Item {
        id: mask
        objectName: "toolbarViewport"
        x: surface.x; y: surface.y
        width: surface.width; height: surface.height
        clip: root._fraction < 1
        readonly property bool _toolbarExposed: root._exposed && (!root._fab || (root.expanded && root._fraction === 1))
        enabled: _toolbarExposed
        Edge {
            id: leading
            objectName: "toolbarLeading"
            leadingEdge: true
            sourceComponent: root._fab ? null : root.leadingContent
        }
        ToolbarItems {
            id: items
            objectName: "toolbarContent"
            vertical: root._vertical
            colorsContext: root._toolbarPalette
            available: mask._toolbarExposed
            width: implicitWidth; height: implicitHeight
            readonly property real start: root._head + root._leading * root._spatial
            x: root._vertical ? root.crossPosition(width) : root._rtl ? mask.width - start - width : start
            y: root._vertical ? start : root.crossPosition(height)
        }
        Edge {
            id: trailing
            objectName: "toolbarTrailing"
            leadingEdge: false
            sourceComponent: root._fab ? null : root.trailingContent
        }
    }
    Loader {
        id: fab
        objectName: "toolbarFab"
        parent: root._fabFirst ? firstSlot : root
        sourceComponent: root.floatingActionButton
        readonly property real _toolbarFabProgress: root._fraction
        readonly property bool _toolbarExposed: root._exposed
        enabled: _toolbarExposed
        width: root._fab ? root._fabSide : 0
        height: width
        x: root._vertical ? (root.width - width) / 2 : root._startSide ? 0 : root.width - width
        y: root._vertical ? (root._startSide ? 0 : root.height - height) : (root.height - height) / 2
    }
    ToolbarNavigation {
        id: navigation
        owner: root
        vertical: root._vertical
        targets: root._fab ? (root._fabFirst ? [fab, items] : [items, fab]) : [leading, items, trailing]
        fallback: root._fab ? fab : items
    }
    DragHandler {
        target: null
        enabled: root.enabled && root.visible && !!root.scrollBehavior?._draggable
        xAxis.enabled: root._horizontalExit
        yAxis.enabled: !root._horizontalExit
        property real start
        onActiveChanged: {
            if (active) { root.scrollBehavior._snap.stop(); start = root._offset; }
            else if (enabled) root.scrollBehavior._settle();
        }
        onActiveTranslationChanged: if (active) root.scrollBehavior.state.offset = start + (root._negativeExit ? 1 : -1) * (root._horizontalExit ? activeTranslation.x : activeTranslation.y)
    }
}
