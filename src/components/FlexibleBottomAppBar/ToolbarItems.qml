pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme

Item {
    id: root
    default property alias content: host.data
    property bool vertical: false
    property var arrangement: ({spacing: Appearance.toolbar.itemSpacing, alignment: Qt.AlignHCenter})
    property bool available: true
    property QtObject colorsContext
    readonly property QtObject _toolbarPalette: colorsContext
    readonly property bool _toolbarExposed: available
    readonly property color contentColor: colorsContext?.contentColor ?? Appearance.toolbar.standardContentColor
    readonly property var _items: Array.from(host.children).filter(c => !(c instanceof Repeater) && (c.visible || !root.visible))
    readonly property var _sizes: _items.map(c => ({w: Math.max(0, c.Layout.preferredWidth >= 0 ? c.Layout.preferredWidth : c.implicitWidth), h: Math.max(0, c.Layout.preferredHeight >= 0 ? c.Layout.preferredHeight : c.implicitHeight)}))
    readonly property real _spacing: typeof arrangement === "object" ? Math.max(0, arrangement.spacing ?? 0) : 0
    readonly property real _length: _sizes.reduce((n, s) => n + (vertical ? s.h : s.w), 0)
    readonly property real _natural: _length + Math.max(0, _items.length - 1) * _spacing
    readonly property real _cross: _sizes.reduce((n, s) => Math.max(n, vertical ? s.w : s.h), 0)
    implicitWidth: vertical ? _cross : _natural
    implicitHeight: vertical ? _natural : _cross
    enabled: available
    readonly property var _slots: {
        const span = vertical ? height : width, count = _items.length;
        const extra = Math.max(0, span - _natural);
        let gap = _spacing, start = 0;
        if (arrangement === "spaceBetween") gap = count > 1 ? extra / (count - 1) : 0;
        else if (arrangement === "spaceEvenly") { gap = extra / (count + 1); start = gap; }
        else if (arrangement === "spaceAround") { gap = count ? extra / count : 0; start = gap / 2; }
        else {
            const alignment = typeof arrangement === "object" ? arrangement.alignment : arrangement;
            start = alignment === Qt.AlignHCenter || alignment === "center" ? extra / 2 : alignment === Qt.AlignRight || alignment === "end" ? extra : 0;
        }
        const rtl = !vertical && LayoutMirroring.enabled;
        return _sizes.map(s => {
            const w = s.w, h = s.h;
            const slot = {x: vertical ? (width - w) / 2 : rtl ? width - start - w : start,
                          y: vertical ? start : (height - h) / 2, w, h};
            start += (vertical ? h : w) + gap;
            return slot;
        });
    }
    // This container owns geometry. Replacing Binding targets while Repeater
    // children change would restore obsolete coordinates on surviving children.
    function _layout() {
        for (let i = 0; i < _items.length; ++i) {
            const child = _items[i], slot = _slots[i];
            child.x = slot.x; child.y = slot.y;
            child.width = slot.w; child.height = slot.h;
        }
    }
    on_SlotsChanged: _layout()
    Component.onCompleted: _layout()
    Item { id: host; anchors.fill: parent; readonly property color contentColor: root.contentColor }
}
