pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme

FocusScope {
    id: root

    property WideNavigationRailState railState: WideNavigationRailState {}
    property var shape: WideNavigationRailDefaults.containerShape
    property WideNavigationRailColors colors: WideNavigationRailDefaults.colors()
    property Component header: null
    property rect windowInsets: WideNavigationRailDefaults.windowInsets
    property int arrangement: WideNavigationRailDefaults.arrangement
    property var contentPadding: WideNavigationRailDefaults.contentPadding
    default property alias content: itemsColumn.data
    readonly property Item _itemsHost: itemsColumn

    property bool _isModalSurface: false
    property real _headerTopExtra: 0

    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property real _progress: Math.max(0, Math.min(1, railState ? railState._progress : 0))
    readonly property bool _expanded: railState ? railState.targetValue === WideNavigationRailValue.Expanded : false
    readonly property real _collapsedW: 96
    readonly property real _naturalExpandedW: {
        let maxW = 220;
        if (headerSlot.item) maxW = Math.max(maxW, headerSlot.item.implicitWidth + 40);
        for (let i = 0; i < itemsColumn.children.length; ++i) {
            const c = itemsColumn.children[i];
            if (c && c.visible) maxW = Math.max(maxW, c.implicitWidth);
        }
        return Math.min(360, Math.max(220, maxW));
    }
    readonly property real _targetW: _collapsedW + (_naturalExpandedW - _collapsedW) * _progress

    implicitWidth: Math.round(_targetW)
    implicitHeight: Math.max(360, (contentPadding?.top ?? 44) + _headerTopExtra
        + (headerSlot.visible ? headerSlot.height + 40 : 0)
        + itemsColumn.implicitHeight + (contentPadding?.bottom ?? 16))
    Layout.fillHeight: true
    Layout.preferredWidth: implicitWidth
    Accessible.role: Accessible.ToolBar
    LayoutMirroring.childrenInherit: true
    clip: true

    Keys.onPressed: event => {
        if (event.key !== Qt.Key_Up && event.key !== Qt.Key_Down) return;
        const list = Array.from(itemsColumn.children).filter(c => c && c._isWideRailItem && c.visible && c.enabled);
        if (list.length < 2) return;
        const cur = list.findIndex(it => it.activeFocus);
        if (cur < 0) return;
        const fwd = event.key === Qt.Key_Down;
        const next = list[(cur + (fwd ? 1 : -1) + list.length) % list.length];
        next.forceActiveFocus(fwd ? Qt.TabFocusReason : Qt.BacktabFocusReason);
        event.accepted = true;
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

    Rectangle {
        id: surface
        objectName: "wideRailSurface"
        anchors.fill: parent
        color: root._isModalSurface ? root.colors.modalContainerColor : root.colors.containerColor
        topLeftRadius: root._corner(root.shape, root._rtl ? "topEnd" : "topStart", "topLeft")
        topRightRadius: root._corner(root.shape, root._rtl ? "topStart" : "topEnd", "topRight")
        bottomRightRadius: root._corner(root.shape, root._rtl ? "bottomStart" : "bottomEnd", "bottomRight")
        bottomLeftRadius: root._corner(root.shape, root._rtl ? "bottomEnd" : "bottomStart", "bottomLeft")
    }

    Loader {
        id: headerSlot
        objectName: "wideRailHeader"
        active: root.header !== null
        visible: active
        sourceComponent: root.header
        x: root._rtl ? Math.max(0, root.width - 20 - width) : 20
        y: (root.contentPadding?.top ?? 44) + root._headerTopExtra + root.windowInsets.y
    }

    Flickable {
        id: itemsViewport
        readonly property real topBase: (root.contentPadding?.top ?? 44) + root._headerTopExtra + root.windowInsets.y
            + (headerSlot.visible ? headerSlot.height + 40 : 0)
        x: 0
        y: topBase
        width: root.width
        height: Math.max(0, root.height - topBase - (root.contentPadding?.bottom ?? 0) - root.windowInsets.height)
        contentWidth: width
        contentHeight: Math.max(height, itemsColumn.implicitHeight)
        clip: true
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: itemsColumn
            width: itemsViewport.width
            spacing: root._expanded ? 0 : 4
            y: {
                if (itemsColumn.implicitHeight >= itemsViewport.height) return 0;
                if (root.arrangement === Qt.AlignVCenter) return (itemsViewport.height - itemsColumn.implicitHeight) / 2;
                if (root.arrangement === Qt.AlignBottom) return itemsViewport.height - itemsColumn.implicitHeight;
                return 0;
            }
            onChildrenChanged: {
                for (let i = 0; i < children.length; ++i) {
                    const ch = children[i];
                    if (ch && ch._isWideRailItem)
                        ch.width = Qt.binding(() => itemsColumn.width);
                }
            }
        }
    }
}
