import QtQuick
import MD3E.Theme

ListView {
    id: root
    property string variant: "standard"
    property string selectionMode: "singleAction"
    property var selectedIndexes: []
    property var expandedIndexes: []
    property bool dividers: false
    readonly property bool selectable: selectionMode === "singleSelect" || selectionMode === "multiSelect"
    readonly property bool valid: (variant === "standard" || variant === "segmented")
        && (selectable || ["readOnly", "singleAction", "multiAction"].includes(selectionMode))
        && !(dividers && variant === "segmented")
    signal activated(int index)
    signal actionTriggered(int index, int actionIndex)

    clip: true
    spacing: variant === "segmented" ? Appearance.list.segmentedGap : 0
    boundsBehavior: Flickable.StopAtBounds
    keyNavigationEnabled: false
    highlightMoveDuration: Appearance.durations.expressiveFastEffects
    activeFocusOnTab: valid && count > 0 && selectionMode !== "readOnly"
    Accessible.role: Accessible.List
    property bool _pointerFocus: false
    function focusFromPointer(i, target) {
        _pointerFocus = true;
        currentIndex = i;
        target.forceActiveFocus(Qt.MouseFocusReason);
        target.focusReason = Qt.MouseFocusReason;
        _pointerFocus = false;
    }

    function toggle(indexes, i) {
        return indexes.includes(i) ? indexes.filter(n => n !== i) : indexes.concat(i);
    }
    function activate(row) {
        const i = row.index;
        if (row.expandable)
            expandedIndexes = toggle(expandedIndexes, i);
        else if (selectionMode === "singleSelect")
            selectedIndexes = [i];
        else if (selectionMode === "multiSelect")
            selectedIndexes = toggle(selectedIndexes, i);
        activated(i);
    }
    // Initial properties can arrive before the mode and model are complete.
    property bool _ready: false
    Component.onCompleted: {
        _ready = true;
        pruneIndexes();
    }
    onSelectionModeChanged: if (_ready) {
        selectedIndexes = [];
        expandedIndexes = [];
    }
    onCountChanged: if (_ready) pruneIndexes();
    function pruneIndexes() {
        const inRange = i => Number.isInteger(i) && i >= 0 && i < count;
        if (!selectedIndexes.every(inRange)) selectedIndexes = selectedIndexes.filter(inRange);
        if (!expandedIndexes.every(inRange)) expandedIndexes = expandedIndexes.filter(inRange);
    }

    // The view is one Tab stop. Address actions in visual row order, even
    // when the next delegate needs to be instantiated outside the viewport.
    function navigate(step, entering) {
        if (!valid || !count || selectionMode === "readOnly") return;
        if (!entering && currentItem && currentItem.moveAction(step)) return;
        const start = entering ? (selectedIndexes.length ? selectedIndexes[0] : 0) : currentIndex + step;
        for (let n = 0; n < count; ++n) {
            currentIndex = (start + n * step + count) % count;
            if (currentItem && currentItem.interactive) {
                positionViewAtIndex(currentIndex, ListView.Contain);
                currentItem.focusAction(step < 0 ? currentItem.actionCount : 0);
                return;
            }
        }
    }
    Keys.onPressed: event => {
        const forward = event.key === Qt.Key_Down || event.key === Qt.Key_Right;
        if (forward || event.key === Qt.Key_Up || event.key === Qt.Key_Left) {
            event.accepted = true;
            navigate(forward ? 1 : -1, false);
        }
    }
    onActiveFocusChanged: {
        if (activeFocus && !_pointerFocus)
            navigate(1, true);
    }
}
