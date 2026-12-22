import QtQuick
import QtQuick.Layouts
import MD3E.Theme

Item {
    id: root

    property string variant: "standard"
    property string size: "small"
    property string shape: "round"
    property real expandedRatio: Appearance.buttonGroup.expandedRatio
    property string selectionMode: connected ? "single" : "independent"
    property bool selectionRequired: false
    property bool mirrored: LayoutMirroring.enabled || Qt.application.layoutDirection === Qt.RightToLeft

    readonly property bool connected: variant === "connected"
    readonly property var sizeToken: Object.prototype.hasOwnProperty.call(Appearance.buttonGroup.sizes, size)
        ? Appearance.buttonGroup.sizes[size] : null
    readonly property bool valid: (connected || variant === "standard") && !!sizeToken
        && Number.isFinite(expandedRatio) && expandedRatio >= 0
        && (shape === "round" || shape === "square")
        && (selectionMode === "single" || selectionMode === "multiple" || (!connected && selectionMode === "independent"))
    readonly property real spacing: !valid ? 0 : connected ? Appearance.buttonGroup.connectedSpacing : sizeToken.spacing
    readonly property var buttons: Array.from(children).filter(b => b instanceof Button || b instanceof IconButton)
    readonly property var checkedButtons: buttons.filter(b => b.valid && b.checkable && b.checked)
    readonly property var members: buttons.filter(b => b.valid && (b.visible || !root.visible))
    readonly property var bases: members.map(b => connected ? b.implicitWidth
        : Math.max(b.background.preferredWidth, b.background.tokens.minimumTarget - spacing))
    readonly property real gaps: Math.max(0, members.length - 1) * spacing
    readonly property real startPadding: edgePadding(0)
    readonly property real endPadding: edgePadding(bases.length - 1)
    readonly property var slots: computeSlots()

    visible: valid
    implicitWidth: !valid || !members.length ? 0 : startPadding + endPadding + gaps + (connected
        ? Math.max(...bases) * members.length : bases.reduce((sum, w) => sum + w, 0))
    implicitHeight: !valid || !members.length ? 0 : Math.max(...members.map(b => b.implicitHeight))
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.fillWidth: connected

    // The buttons own checked. Reconcile user actions, programmatic changes and membership alike.
    QtObject {
        id: selection
        property bool ready: false
        property bool updating: false
    }
    Component.onCompleted: {
        selection.ready = true;
        reconcile();
    }
    onButtonsChanged: reconcile()
    onValidChanged: if (valid) reconcile()
    onSelectionModeChanged: reconcile()
    onSelectionRequiredChanged: reconcile()
    onVisibleChanged: if (visible) reconcile()
    onEnabledChanged: if (enabled) reconcile()

    function reconcile(changed = null) {
        if (!selection.ready || selection.updating || !valid || selectionMode === "independent")
            return;
        selection.updating = true;
        try {
            const checked = buttons.filter(b => b.valid && b.checked);
            if (selectionMode === "single" && checked.length > 1) {
                const keep = checked.includes(changed) ? changed : checked[0];
                for (const b of checked) {
                    if (b !== keep)
                        b.checked = false;
                }
            } else if (selectionRequired && !checked.length) {
                const available = b => b.enabled && b.visible && b.valid;
                const first = changed && available(changed) ? changed : buttons.find(available);
                if (first)
                    first.checked = true;
            }
        } finally {
            selection.updating = false;
        }
    }

    function navigate(button, key) {
        const items = members.filter(b => b.enabled);
        const index = items.indexOf(button);
        if (index < 0)
            return;
        const forward = key === Qt.Key_Down || key === (mirrored ? Qt.Key_Left : Qt.Key_Right);
        const next = items[(index + (forward ? 1 : -1) + items.length) % items.length];
        next.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
    }

    function edgePadding(i) {
        if (connected || !bases.length || !members[i])
            return 0;
        return Math.max(0, (members[i].background.tokens.minimumTarget - bases[i]) / 2);
    }

    function computeSlots() {
        const count = members.length;
        if (!valid || !count || count !== bases.length)
            return [];
        // Resolve implicitWidth before reading width: an unsized Item adopts it on first read.
        const span = connected ? Math.max(implicitWidth, width) : implicitWidth;
        const widths = bases.slice();
        if (connected) {
            widths.fill((span - gaps) / count);
        } else {
            // Exchange width only across shared edges. The outer bounds never animate.
            for (let i = 0; i < count; ++i) {
                const amount = members[i].background.pressure * bases[i] * expandedRatio;
                if (amount <= 0)
                    continue;
                const share = i === 0 || i === count - 1 ? amount : amount / 2;
                for (const j of [i - 1, i + 1]) {
                    if (j < 0 || j >= count)
                        continue;
                    const adjacent = members[j].background;
                    const limit = Math.max(adjacent.tokens.minimumTarget - spacing, adjacent.minimumContentWidth);
                    const transfer = Math.min(share, Math.max(0, widths[j] - limit));
                    widths[j] -= transfer;
                    widths[i] += transfer;
                }
            }
        }
        let offset = startPadding;
        return widths.map((w, i) => {
            const target = Math.max(w, members[i].background.tokens.minimumTarget);
            const x = mirrored ? span - offset - w : offset;
            offset += w + spacing;
            const hitX = Math.max(0, Math.min(span - target, x - (target - w) / 2));
            return { x: hitX, width: target, leftInset: x - hitX, rightInset: hitX + target - x - w,
                     left: i === (mirrored ? count - 1 : 0), right: i === (mirrored ? 0 : count - 1) };
        });
    }
}
