pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme

Item {
    id: root

    default property alias content: host.data
    property color containerColor: ShortNavigationBarDefaults.containerColor
    property color contentColor: ShortNavigationBarDefaults.contentColor
    property rect windowInsets: ShortNavigationBarDefaults.windowInsets
    property int arrangement: ShortNavigationBarDefaults.arrangement

    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property var _items: Array.from(host.children).filter(c => c && c.visible && c._isShortNavItem === true)

    implicitWidth: Math.max(320, _items.reduce((s, it) => s + it.implicitWidth, 0))
    implicitHeight: 64 + windowInsets.y + windowInsets.height
    Layout.fillWidth: true
    Layout.minimumHeight: implicitHeight
    Accessible.role: Accessible.ToolBar
    LayoutMirroring.childrenInherit: true

    function _layoutItems() {
        const list = _items;
        const n = list.length;
        if (n === 0) return;
        const innerW = Math.max(0, width - windowInsets.x - windowInsets.width);
        const innerH = Math.max(64, height - windowInsets.y - windowInsets.height);
        let sideMargin = 0;
        if (arrangement === ShortNavigationBarArrangement.Centered) {
            const pct = Math.max(0, (100 - 10 * (n + 3)) / 2) / 100;
            sideMargin = innerW * pct;
        }
        const span = Math.max(0, innerW - 2 * sideMargin);
        const itemW = span / n;
        for (let i = 0; i < n; ++i) {
            const logicalIdx = _rtl ? (n - 1 - i) : i;
            const it = list[i];
            it.x = windowInsets.x + sideMargin + logicalIdx * itemW;
            it.y = windowInsets.y;
            it.width = itemW;
            it.height = innerH;
        }
    }

    onWidthChanged: _layoutItems()
    onHeightChanged: _layoutItems()
    onArrangementChanged: _layoutItems()
    on_RtlChanged: _layoutItems()
    on_ItemsChanged: _layoutItems()
    Component.onCompleted: _layoutItems()

    Keys.onPressed: event => {
        const list = root._items.filter(it => it.enabled);
        if (list.length < 2) return;
        const fwdKey = root._rtl ? Qt.Key_Left : Qt.Key_Right;
        const bwdKey = root._rtl ? Qt.Key_Right : Qt.Key_Left;
        if (event.key !== fwdKey && event.key !== bwdKey) return;
        const cur = list.findIndex(it => it.activeFocus);
        if (cur < 0) return;
        const next = list[(cur + (event.key === fwdKey ? 1 : -1) + list.length) % list.length];
        next.forceActiveFocus(event.key === fwdKey ? Qt.TabFocusReason : Qt.BacktabFocusReason);
        event.accepted = true;
    }

    Rectangle {
        objectName: "shortNavBarSurface"
        anchors.fill: parent
        color: root.containerColor
    }

    Item {
        id: host
        anchors.fill: parent
    }
}
