pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme

Item {
    id: root

    required property bool expanded
    required property Component button
    property int horizontalAlignment: Qt.AlignRight
    default property alias content: column.data

    readonly property bool _isFabMenu: true
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property bool _alignEnd: (horizontalAlignment & Qt.AlignRight) !== 0
    readonly property bool _alignCenter: (horizontalAlignment & Qt.AlignHCenter) !== 0
    readonly property var _items: Array.from(column.children).filter(c => c && "_isFabMenuItem" in c)
    readonly property int _revealedCount: Math.round(_items.length * _stagger)
    readonly property real _pad: Appearance.fabMenu.edgePadding
    readonly property real _closeGap: Appearance.fabMenu.closeGap
    readonly property real _btnW: buttonSlot.implicitWidth
    readonly property real _btnH: buttonSlot.implicitHeight
    readonly property real _menuW: _items.length ? Math.max(..._items.map(i => i.implicitWidth)) : 0
    readonly property real _menuH: column.implicitHeight

    property real _stagger: expanded ? 1 : 0
    property bool _ready: false

    Behavior on _stagger {
        enabled: root._ready
        NumberAnimation {
            duration: Appearance.fabMenu.staggerMotion.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Appearance.fabMenu.staggerMotion.curve
        }
    }

    implicitWidth: Math.max(_btnW, _stagger > 0 ? _menuW : 0) + 2 * _pad
    implicitHeight: _btnH + (_stagger > 0 && _items.length ? _menuH + _closeGap : 0) + 2 * _pad
    LayoutMirroring.childrenInherit: true

    function _alignX(itemW, availW) {
        if (_alignCenter) return (availW - itemW) / 2;
        if (_alignEnd !== _rtl) return availW - _pad - itemW;
        return _pad;
    }

    Flickable {
        id: menuViewport
        objectName: "fabMenuViewport"
        visible: root._stagger > 0.001 && root._items.length > 0
        x: 0
        y: root._pad
        width: root.width
        height: Math.max(0, buttonSlot.y - root._closeGap - root._pad)
        contentWidth: width
        contentHeight: column.implicitHeight
        clip: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick

        Column {
            id: column
            width: parent.width
            spacing: Appearance.fabMenu.itemGap
            onChildrenChanged: Qt.callLater(root._positionItems)
        }
    }

    function _positionItems() {
        for (const it of _items) {
            it.x = Qt.binding(() => root._alignX(it.width, column.width));
        }
    }
    Component.onCompleted: {
        _positionItems();
        _ready = true;
    }

    Loader {
        id: buttonSlot
        objectName: "fabMenuButtonSlot"
        sourceComponent: root.button
        x: root._alignX(root._btnW, root.width)
        y: root.height - root._pad - root._btnH
        z: 1
    }
}
