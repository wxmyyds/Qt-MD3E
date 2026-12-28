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
    enabled: available

    // GridLayout owns the delegate order and geometry. Only the distributed
    // arrangements need the sum of the action widths to compute their gaps.
    readonly property bool _distributed: ["spaceBetween", "spaceEvenly", "spaceAround"].includes(arrangement)
    readonly property var _alignment: typeof arrangement === "object" ? arrangement.alignment : arrangement
    readonly property real _spacing: typeof arrangement === "object" ? Math.max(0, arrangement.spacing ?? 0) : 0
    readonly property var _measured: {
        if (!_distributed) return null;
        let used = 0, count = 0;
        for (const child of host.children) {
            if (child instanceof Repeater || (!child.visible && root.visible)) continue;
            const preferred = child.Layout.preferredWidth;
            const natural = preferred >= 0 ? preferred : Math.ceil(child.implicitWidth);
            used += Math.max(child.Layout.minimumWidth, Math.min(child.Layout.maximumWidth, natural));
            ++count;
        }
        return {used, count};
    }
    readonly property real _gap: {
        if (!_measured) return _spacing;
        const gaps = _measured.count + (arrangement === "spaceBetween" ? -1 : arrangement === "spaceEvenly" ? 1 : 0);
        return gaps > 0 ? Math.max(0, width - _measured.used) / gaps : 0;
    }
    readonly property real _start: {
        const extra = Math.max(0, width - host.implicitWidth);
        if (_alignment === "end" || _alignment === Qt.AlignRight) return extra;
        if (_alignment === "center" || _alignment === Qt.AlignHCenter
                || arrangement === "spaceEvenly" || arrangement === "spaceAround") return extra / 2;
        return 0;
    }
    implicitWidth: _measured ? _measured.used : host.implicitWidth
    implicitHeight: host.implicitHeight

    // GridLayout centers rows vertically but defaults to left alignment in a column.
    Instantiator {
        model: root.vertical ? host.children : null
        delegate: Binding {
            required property var modelData
            target: modelData.Layout
            property: "alignment"
            value: Qt.AlignCenter
        }
    }
    GridLayout {
        id: host
        readonly property color contentColor: root.contentColor
        flow: root.vertical ? GridLayout.LeftToRight : GridLayout.TopToBottom
        columns: root.vertical ? 1 : -1
        rows: root.vertical ? -1 : 1
        rowSpacing: root._spacing
        columnSpacing: root._gap
        x: root.LayoutMirroring.enabled ? root.width - width - root._start : root._start
        width: implicitWidth
        height: root.height
    }
}
