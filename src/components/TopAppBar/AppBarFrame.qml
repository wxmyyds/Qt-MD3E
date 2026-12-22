import QtQuick
import MD3E.Theme

Item {
    id: frame
    property Component navigationIcon
    property Component actions
    property rect windowInsets
    property QtObject scrollBehavior: null
    readonly property QtObject _spec: Appearance.appBar
    property rect _padding
    property real _fullHeight
    property real _minimumHeight
    property color _background
    property color _navigationColor
    property color _actionColor
    property Component _middle
    property real _tonalElevation
    property real _shadowElevation
    readonly property real _outerHeight: windowInsets.y + windowInsets.height + _padding.y + _padding.height + _fullHeight
    readonly property real _limit: _minimumHeight > 0 ? Math.min(0, _minimumHeight - _fullHeight) : -_outerHeight
    readonly property real _offset: scrollBehavior ? Math.max(_limit, Math.min(0, scrollBehavior._offset)) : 0
    readonly property bool _scrolled: !!scrollBehavior && scrollBehavior._scrolled
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property real _left: windowInsets.x + _padding.x
    readonly property real _right: windowInsets.width + _padding.width
    readonly property real _room: Math.max(0, width - _left - _right)
    readonly property real _rowY: windowInsets.y + _padding.y + (_minimumHeight > 0 ? 0 : _offset)
    readonly property real _rowHeight: _minimumHeight > 0 ? _minimumHeight : _fullHeight
    readonly property real _start: nav.item ? nav.width + _spec.edge : 0
    readonly property real _end: tail.item ? tail.width + _spec.edge : 0
    implicitWidth: Appearance.search.minWidth + _left + _right + _start + _end
    implicitHeight: _outerHeight + _offset
    clip: _offset < 0
    Accessible.role: Accessible.ToolBar
    Binding {
        target: frame.scrollBehavior
        property: "_limit"
        value: frame._limit
        when: frame.scrollBehavior !== null
    }
    SearchSurface {
        objectName: "appBarSurface"
        anchors.fill: parent
        baseColor: frame._background
        tonalElevation: frame._tonalElevation
        shadowElevation: frame._shadowElevation
        Behavior on baseColor {
            ColorAnimation {
                duration: frame._spec.motion.duration
                easing.type: frame._spec.motion.type
                easing.bezierCurve: frame._spec.motion.bezierCurve
            }
        }
        MouseArea { anchors.fill: parent }
    }
    DragHandler {
        target: null
        enabled: frame.enabled && frame.visible && !!frame.scrollBehavior?._draggable
        xAxis.enabled: false
        property real startOffset
        onActiveChanged: {
            if (active) {
                frame.scrollBehavior._snap.stop();
                startOffset = frame._offset;
            } else if (enabled) {
                frame.scrollBehavior._settle();
            }
        }
        onActiveTranslationChanged: {
            if (active && enabled) frame.scrollBehavior._barState._barOffset = startOffset + activeTranslation.y;
        }
    }
    // Apply the slot color to standard buttons only; filled buttons own their contrast.
    function _styleIcons(item: Item, leading: bool) {
        if (item instanceof IconButton) {
            item.contentColor = Qt.binding(() => item.isStandard && !item.selected
                ? (leading ? frame._navigationColor : frame._actionColor) : item.defaultContentColor);
        } else if (item instanceof Row) {
            for (const child of item.children) _styleIcons(child, leading);
        }
    }
    Loader {
        id: nav
        x: frame._left + (frame._rtl ? frame._room - width - frame._spec.edge : frame._spec.edge)
        y: frame._rowY + (frame._rowHeight - height) / 2
        sourceComponent: frame.navigationIcon
        visible: frame.implicitHeight > 0
        onLoaded: frame._styleIcons(item, true)
    }
    Loader {
        x: frame._left + (frame._rtl ? frame._end : frame._start)
        y: frame._rowY
        width: Math.max(0, frame._room - frame._start - frame._end)
        height: frame._rowHeight
        sourceComponent: frame._middle
        visible: frame.implicitHeight > 0
    }
    Loader {
        id: tail
        x: frame._left + (frame._rtl ? frame._spec.edge : frame._room - width - frame._spec.edge)
        y: frame._rowY + (frame._rowHeight - height) / 2
        sourceComponent: frame.actions
        visible: frame.implicitHeight > 0
        onLoaded: frame._styleIcons(item, false)
    }
}
