import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Icons

Item {
    id: root

    property Component overflowIndicator: Component {
        ButtonGroupDefaults.OverflowIndicator { menuState: root.menuState }
    }
    property ButtonGroupMenuState menuState: ButtonGroupMenuState {}
    property real expandedRatio: ButtonGroupDefaults.expandedRatio
    property var horizontalArrangement: ButtonGroupDefaults.horizontalArrangement
    property int verticalAlignment: Qt.AlignTop
    default property alias content: host.data

    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property real _spacing: typeof horizontalArrangement === "number"
        ? horizontalArrangement : Math.max(0, horizontalArrangement?.spacing ?? 12)
    readonly property var _items: Array.from(host.children).filter(c => c && !(c instanceof Repeater))

    component ClickableItem: FocusScope {
        id: action
        required property var onClick
        required property string label
        property Component icon: null
        property real weight: NaN
        readonly property alias down: button.down
        implicitWidth: button.implicitWidth
        implicitHeight: button.implicitHeight
        Accessible.ignored: true
        Accessible.name: label
        FilledTonalButton {
            id: button
            focus: true
            anchors.fill: parent
            elevation: null
            onClick: action.onClick
            Loader {
                sourceComponent: action.icon
                visible: item !== null
                onLoaded: {
                    if (item instanceof MaterialSymbol) {
                        item.iconSize = Qt.binding(() => button._defaultIconSize);
                        item.color = Qt.binding(() => button._resolvedContentColor);
                    }
                }
            }
            Text { text: action.label }
        }
    }

    component ToggleableItem: FilledTonalToggleButton {
        id: choice
        required property string label
        property real weight: NaN
        Accessible.name: label
        Text { text: choice.label }
    }

    // Track press animation with minimum 0.75 hold before release so quick taps show expansion
    QtObject {
        id: pressTracker
        property Item activeItem: null
        property bool pendingRelease: false
        property real progress: 0
        Behavior on progress {
            NumberAnimation {
                duration: Appearance.animation.expressiveFastSpatial.duration
                easing.type: Appearance.animation.expressiveFastSpatial.type
                easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
            }
        }
        onProgressChanged: {
            if (pendingRelease && progress >= 0.75) {
                pendingRelease = false;
                progress = 0;
            }
        }
    }
    Timer {
        id: releaseFallback
        interval: 260
        onTriggered: {
            pressTracker.pendingRelease = false;
            pressTracker.progress = 0;
        }
    }

    Instantiator {
        model: root._items
        delegate: Connections {
            required property var modelData
            target: modelData && "down" in modelData ? modelData : null
            function onDownChanged() {
                if (!target) return;
                if (target.down && target.enabled) {
                    releaseFallback.stop();
                    pressTracker.pendingRelease = false;
                    pressTracker.activeItem = target;
                    pressTracker.progress = 1;
                } else if (pressTracker.activeItem === target) {
                    if (pressTracker.progress >= 0.75) {
                        pressTracker.progress = 0;
                    } else {
                        pressTracker.pendingRelease = true;
                        releaseFallback.restart();
                    }
                }
            }
        }
    }

    readonly property var _naturalWidths: _items.map(it => Math.ceil(it.implicitWidth))
    readonly property real _naturalTotal: _naturalWidths.reduce((s, w) => s + w, 0)
        + Math.max(0, _items.length - 1) * _spacing
    readonly property real _overflowButtonWidth: overflowSlot.item ? overflowSlot.item.implicitWidth : 48
    readonly property int _visibleCount: {
        const count = _items.length;
        if (!count) return 0;
        if (width <= 0 || _naturalTotal <= width || !overflowIndicator) return count;
        const limit = Math.max(0, width - _overflowButtonWidth - _spacing);
        let sum = 0;
        let fit = 0;
        for (let i = 0; i < count; ++i) {
            const next = sum + (i > 0 ? _spacing : 0) + _naturalWidths[i];
            if (next <= limit) {
                sum = next;
                fit = i + 1;
            } else {
                break;
            }
        }
        return fit;
    }
    readonly property bool _hasOverflow: _visibleCount < _items.length && !!overflowIndicator

    implicitWidth: _naturalTotal
    implicitHeight: _items.length ? Math.max(..._items.map(it => it.implicitHeight)) : 0
    Layout.minimumHeight: implicitHeight
    LayoutMirroring.childrenInherit: true

    function _weight(item) {
        if ("weight" in item && Number.isFinite(item.weight) && item.weight > 0) return item.weight;
        return Math.max(0, item.Layout.horizontalStretchFactor);
    }

    function _layout() {
        const count = _visibleCount;
        const all = _items;
        if (!all.length) return;
        const avail = width > 0 ? width : implicitWidth;
        const usedForOverflow = _hasOverflow ? (_overflowButtonWidth + (count > 0 ? _spacing : 0)) : 0;
        const gaps = Math.max(0, count - 1) * _spacing;
        const baseWidths = _naturalWidths.slice(0, count);

        // Apply weight distribution if any visible item specifies weight > 0
        let totalWeight = 0;
        let fixedSum = 0;
        for (let i = 0; i < count; ++i) {
            const w = _weight(all[i]);
            if (w > 0) totalWeight += w;
            else fixedSum += baseWidths[i];
        }
        const remaining = Math.max(0, avail - usedForOverflow - gaps - fixedSum);
        const widths = baseWidths.map((bw, i) => {
            const w = _weight(all[i]);
            return w > 0 && totalWeight > 0 ? Math.max(bw, remaining * w / totalWeight) : bw;
        });

        // Elastic neighbor width exchange on press
        const activeIdx = all.indexOf(pressTracker.activeItem);
        if (activeIdx >= 0 && activeIdx < count && pressTracker.progress > 0 && expandedRatio > 0) {
            const amount = pressTracker.progress * widths[activeIdx] * expandedRatio;
            const share = (activeIdx === 0 || activeIdx === count - 1) ? amount : amount / 2;
            for (const j of [activeIdx - 1, activeIdx + 1]) {
                if (j < 0 || j >= count) continue;
                const minW = Math.max(32, (all[j].contentItem?.implicitWidth ?? 24) + 16);
                const transfer = Math.min(share, Math.max(0, widths[j] - minW));
                widths[j] -= transfer;
                widths[activeIdx] += transfer;
            }
        }

        let offset = 0;
        for (let i = 0; i < all.length; ++i) {
            const item = all[i];
            if (i < count) {
                item.visible = true;
                const w = widths[i];
                item.width = w;
                item.x = _rtl ? avail - offset - w : offset;
                item.y = verticalAlignment === Qt.AlignVCenter ? (height - item.height) / 2
                    : verticalAlignment === Qt.AlignBottom ? height - item.height : 0;
                offset += w + _spacing;
            } else {
                item.visible = false;
            }
        }
        if (overflowSlot.item && _hasOverflow) {
            overflowSlot.x = _rtl ? avail - offset - overflowSlot.width : offset;
            overflowSlot.y = verticalAlignment === Qt.AlignVCenter ? (height - overflowSlot.height) / 2
                : verticalAlignment === Qt.AlignBottom ? height - overflowSlot.height : 0;
        }
    }

    on_RtlChanged: _layout()
    on_SpacingChanged: _layout()
    on_NaturalWidthsChanged: Qt.callLater(_layout)
    onVerticalAlignmentChanged: _layout()
    onWidthChanged: _layout()
    onHeightChanged: _layout()
    on_VisibleCountChanged: {
        if (!_hasOverflow && menuState.isExpanded) menuState.dismiss();
        Qt.callLater(_layout);
    }
    Connections {
        target: pressTracker
        function onProgressChanged() { root._layout(); }
    }
    Component.onCompleted: Qt.callLater(_layout)

    Item {
        id: host
        readonly property bool _isButtonGroup: true
        anchors.fill: parent
        onChildrenChanged: Qt.callLater(root._layout)
    }

    Loader {
        id: overflowSlot
        visible: root._hasOverflow
        active: root.overflowIndicator !== null
        sourceComponent: root.overflowIndicator
        onLoaded: root._layout()

        DropdownMenu {
            id: overflowMenu
            expanded: root._hasOverflow && root.menuState.isExpanded
            onDismissRequest: () => root.menuState.dismiss()

            Repeater {
                model: root._hasOverflow ? root._items.slice(root._visibleCount) : []
                delegate: DropdownMenuItem {
                    required property var modelData
                    id: entry
                    enabled: modelData.enabled
                    text: Text { text: entry.modelData.Accessible.name }
                    onClick: () => {
                        root.menuState.dismiss();
                        if (typeof modelData.onClick === "function") modelData.onClick();
                        else if (typeof modelData.onCheckedChange === "function") modelData.onCheckedChange(!modelData.checked);
                        else if (modelData instanceof T.AbstractButton) modelData.click();
                    }
                }
            }
        }
    }
}
