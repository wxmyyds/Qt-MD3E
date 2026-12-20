import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: root

    required property Item target
    // Composite controls may anchor to the painted area inside their touch target.
    property Item _anchor: null
    required property var items
    property string variant: "standard"
    property string selectionMode: "action"
    property color containerColor: vibrant ? Theme.colors.tertiaryContainer : Theme.colors.surfaceContainerLow
    property color contentColor: vibrant ? Theme.colors.onTertiaryContainer : Theme.colors.onSurface
    property color secondaryColor: vibrant ? contentColor : Theme.colors.onSurfaceVariant
    property color selectedContainerColor: vibrant ? Theme.colors.tertiary : Theme.colors.tertiaryContainer
    property color selectedContentColor: vibrant ? Theme.colors.onTertiary : Theme.colors.onTertiaryContainer
    property color focusIndicatorColor: Theme.colors.secondary
    readonly property bool vibrant: variant === "vibrant"
    readonly property bool valid: (vibrant || variant === "standard")
        && ["action", "single", "multiple"].includes(selectionMode) && validItems(items, [])
    readonly property bool available: valid && enabled && !!target && target.enabled && target.visible && !!target.Window.window
    readonly property bool opened: overlay.opened
    readonly property var selectedPaths: overlay.selection
    readonly property bool rtl: !!target && (target.LayoutMirroring.enabled || Qt.application.layoutDirection === Qt.RightToLeft)
    signal triggered(var path)
    signal closed()

    visible: overlay.visible
    onAvailableChanged: if (!available) close()
    onTargetChanged: close()
    onItemsChanged: resetSelection()
    onSelectionModeChanged: resetSelection()

    function validItems(list, parents) {
        if (!Array.isArray(list) || !list.length || parents.includes(list))
            return false;
        return list.every((item, index) => item && typeof item.text === "string" && item.text.trim().length
            && !/[\r\n\u2028\u2029]/.test(item.text)
            && [item.iconName, item.trailingIconName, item.supportingText, item.trailingText].every(
                value => value === undefined || typeof value === "string")
            && [item.enabled, item.selected].every(value => value === undefined || typeof value === "boolean")
            && (item.groupBreak === undefined || (index > 0 && ["gap", "divider"].includes(item.groupBreak)))
            && (item.children === undefined || validItems(item.children, parents.concat([list]))));
    }

    function resetSelection() {
        close();
        const initial = [];
        function collect(list, prefix) {
            list.forEach((item, index) => {
                const path = prefix.concat(index);
                if (item.children)
                    collect(item.children, path);
                else if (item.selected && (selectionMode === "multiple" || !initial.length))
                    initial.push(path);
            });
        }
        if (selectionMode !== "action" && validItems(items, []))
            collect(items, []);
        overlay.selection = initial;
    }

    function open() { overlay.show(_anchor ? null : opener.pressAnchor); }
    function popup(x, y) {
        if (Number.isFinite(x) && Number.isFinite(y))
            overlay.show(Qt.point(x, y));
    }
    function close() { overlay.close(); }

    // Observe the first down without taking the gesture from the target. Keep the
    // position through clicked(), but never reuse it on a later keyboard open.
    PointHandler {
        id: opener
        enabled: !root._anchor
        parent: root.target
        target: null
        acceptedButtons: Qt.AllButtons
        property var pressAnchor: null
        onActiveChanged: {
            if (active)
                pressAnchor = point.pressPosition;
            else
                Qt.callLater(() => { if (!active) pressAnchor = null; });
        }
    }

    T.Popup {
        id: overlay
        parent: root.target ? root.target.T.Overlay.overlay : null
        width: parent ? parent.width : 0
        height: parent ? parent.height : 0
        padding: 0
        modal: true
        dim: false
        focus: true
        closePolicy: T.Popup.NoAutoClose
        property var point: null
        property var panels: []
        property var selection: []
        property bool dismissing: false
        property bool keyboard: false
        property point pointerPosition: Qt.point(-1, -1)
        property Item pendingHover
        onPendingHoverChanged: pendingHover ? hoverTimer.restart() : hoverTimer.stop()
        Timer {
            id: hoverTimer
            interval: Appearance.menu.hoverDelay
            onTriggered: if (overlay.pendingHover) overlay.activate(overlay.pendingHover, true)
        }
        readonly property bool rtl: root.rtl
        readonly property Item anchor: point ? root.target : root._anchor ?? root.target
        readonly property var menu: root

        function show(position) {
            if (!root.available || visible)
                return;
            keyboard = !position
                && root.target instanceof T.Control && root.target.visualFocus;
            point = position;
            open();
        }
        function trim(count) {
            pendingHover = null;
            const removed = panels.slice(count);
            panels = panels.slice(0, count);
            for (const panel of removed.reverse()) {
                if (dismissing)
                    panel.destroy();
                else
                    panel.retire();
            }
        }
        function push(list, path, owner) {
            const panel = panelFactory.createObject(contentItem, {
                entries: list, prefix: path, ownerRow: owner, depth: panels.length
            });
            panels = panels.concat(panel);
            panel.presented = true;
            panel.focusAt(0);
        }
        function back() {
            if (panels.length <= 1) {
                close();
                return;
            }
            const owner = panels[panels.length - 1].ownerRow;
            trim(panels.length - 1);
            owner.takeFocus();
        }
        function activate(row, hover) {
            pendingHover = null;
            if (dismissing || !visible)
                return;
            const depth = row.path.length;
            if (panels[depth]?.ownerRow === row) {
                if (!hover) {
                    trim(depth + 1);
                    panels[depth].focusAt(0);
                }
                return;
            }
            const leavingChild = panels.length > depth;
            if (leavingChild)
                trim(depth);
            if (leavingChild || !hover)
                row.takeFocus();
            if (row.entry.enabled === false)
                return;
            if (row.entry.children) {
                push(row.entry.children, row.path, row);
                return;
            }
            if (hover)
                return;
            const path = row.path.slice();
            if (root.selectionMode === "multiple") {
                selection = row.chosen ? selection.filter(p => p.join() !== path.join()) : selection.concat([path]);
            } else {
                if (root.selectionMode === "single")
                    selection = [path];
                close();
            }
            root.triggered(path);
        }
        onAboutToShow: dismissing = false
        onVisibleChanged: if (visible) push(root.items, [], null)
        onAboutToHide: {
            dismissing = true;
            pendingHover = null;
            for (const panel of panels)
                panel.presented = false;
            // Supply the input reason before Popup restores focus automatically.
            if (root.target && root.target.visible && root.target.enabled)
                root.target.forceActiveFocus(keyboard ? Qt.TabFocusReason : Qt.MouseFocusReason);
        }
        onClosed: {
            trim(0);
            root.closed();
        }
        // Keep the modal overlay alive until the per-panel transitions finish.
        enter: Transition { PauseAnimation { duration: Appearance.menu.motion.duration } }
        exit: Transition { PauseAnimation { duration: Appearance.menu.effectsMotion.duration } }
        contentItem: Item {
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: {
                    overlay.keyboard = false;
                    root.close();
                }
            }
        }
        Component {
            id: panelFactory
            MenuPanel { session: overlay }
        }
    }
}
