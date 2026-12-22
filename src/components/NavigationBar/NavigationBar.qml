import QtQuick
import QtQuick.Layouts
import MD3E.Theme

Item {
    id: root

    readonly property bool isNavigationBar: true
    readonly property QtObject spec: Appearance.navigationBar

    property string itemOrientation: "vertical"
    property string arrangement: "auto"
    property var items: null
    property int currentIndex: 0
    property real textScale: 1.0
    property bool mirrored: LayoutMirroring.enabled || Qt.application.layoutDirection === Qt.RightToLeft

    property color containerColor: spec.containerColor
    property color activeIndicatorColor: spec.activeIndicatorColor
    property color activeIconColor: spec.activeIconColor
    property color activeLabelColor: spec.activeLabelColor
    property color inactiveIconColor: spec.inactiveIconColor
    property color inactiveLabelColor: spec.inactiveLabelColor
    property color stateLayerColor: spec.stateLayerColor
    property color focusIndicatorColor: spec.focusIndicatorColor

    signal activated(int index)
    signal reselected(int index)

    readonly property bool isHorizontal: itemOrientation === "horizontal"
    readonly property string effectiveArrangement: arrangement === "auto"
        ? (isHorizontal ? "centered" : "equalWeight")
        : arrangement

    readonly property bool hasModelItems: items !== null && items !== undefined
    readonly property var declaredItems: Array.from(children).filter(c => c instanceof NavigationBarItem && c._hostBar === null)
    readonly property var generatedItems: {
        const list = [];
        const n = repeater.count;
        for (let i = 0; i < n; ++i) {
            const it = repeater.itemAt(i);
            if (it) list.push(it);
        }
        return list;
    }
    readonly property var navItems: hasModelItems ? generatedItems : declaredItems
    readonly property int count: navItems.length
    readonly property int maxAllowedCount: isHorizontal ? spec.maximumHorizontalItems : spec.maximumVerticalItems

    function validEntry(entry) {
        if (!entry || typeof entry !== "object") return false;
        if (typeof entry.text !== "string" || entry.text.trim().length === 0 || /[\r\n\u2028\u2029]/.test(entry.text))
            return false;
        if (typeof entry.iconName !== "string" || entry.iconName.trim().length === 0 || /[\r\n\u2028\u2029]/.test(entry.iconName))
            return false;
        if (entry.enabled !== undefined && typeof entry.enabled !== "boolean")
            return false;
        if (entry.accessibleText !== undefined && typeof entry.accessibleText !== "string")
            return false;
        const b = entry.badge;
        if (!(b === null || b === undefined || typeof b === "boolean"
            || (typeof b === "number" && Number.isInteger(b) && b >= 0)
            || (typeof b === "string" && b.trim().length > 0
                && !/[\r\n\u2028\u2029]/.test(b) && Array.from(b).length <= 4))) {
            return false;
        }
        return true;
    }

    readonly property bool validSource: hasModelItems
        ? (Array.isArray(items) && !(declaredItems.length > 0) && items.every(validEntry))
        : true
    readonly property bool valid: (itemOrientation === "vertical" || isHorizontal)
        && (arrangement === "auto" || arrangement === "equalWeight" || arrangement === "centered")
        && Number.isFinite(textScale) && textScale > 0
        && validSource
        && count >= spec.minimumItems && count <= maxAllowedCount
        && navItems.every(it => it && it.valid)

    readonly property real resolvedHeight: {
        if (!valid || !count) return 0;
        let h = spec.containerHeight;
        for (let i = 0; i < count; ++i) {
            h = Math.max(h, Math.ceil(navItems[i].naturalHeight));
        }
        return h;
    }

    readonly property real naturalTotalWidth: {
        if (!valid || !count) return 0;
        let sum = 0;
        let widest = 0;
        for (let i = 0; i < count; ++i) {
            const w = Math.ceil(navItems[i].naturalWidth);
            sum += w;
            widest = Math.max(widest, w);
        }
        if (effectiveArrangement === "centered") {
            const ratio = count <= 6 ? (3 + count) * 0.10 : 1.0;
            return Math.max(spec.defaultWidth, Math.ceil(sum / ratio));
        }
        return Math.max(spec.defaultWidth, widest * count);
    }

    readonly property var slots: {
        if (!valid || !count) return [];
        const baseW = implicitWidth;
        const baseH = implicitHeight;
        const span = Math.max(0, width > 0 ? width : baseW);
        const h = Math.max(baseH, height);
        const itemMaxW = span / count;
        let pad = 0;
        const widths = [];

        if (effectiveArrangement === "centered") {
            const sidePct = count <= 6 ? (100 - 10 * (count + 3)) / 200 : 0;
            pad = Math.round(span * sidePct);
            const itemMinW = (span - 2 * pad) / count;
            for (let i = 0; i < count; ++i) {
                let w = itemMinW;
                const nw = navItems[i].naturalWidth;
                if (w < nw) {
                    w = Math.min(nw, itemMaxW);
                    pad = Math.max(0, pad - (w - itemMinW) / 2);
                }
                widths.push(w);
            }
            const used = widths.reduce((a, b) => a + b, 0);
            pad = Math.max(0, (span - used) / 2);
        } else {
            for (let i = 0; i < count; ++i) {
                widths.push(itemMaxW);
            }
        }

        const out = new Array(count);
        let cursor = pad;
        for (let i = 0; i < count; ++i) {
            const w = widths[i];
            const xPos = mirrored ? (span - cursor - w) : cursor;
            out[i] = { x: Math.round(xPos), y: 0, width: Math.round(w), height: h };
            cursor += w;
        }
        return out;
    }

    visible: valid
    implicitWidth: valid ? naturalTotalWidth : 0
    implicitHeight: valid ? resolvedHeight : 0
    Layout.fillWidth: true
    Layout.minimumHeight: implicitHeight
    Accessible.role: Accessible.PageTabList

    property bool _syncingSelection: guard.syncing

    QtObject {
        id: guard
        property bool ready: false
        property bool syncing: false
    }

    Component.onCompleted: {
        if (!hasModelItems && currentIndex === 0 && declaredItems.length > 0 && !declaredItems[0].checked) {
            const preChecked = declaredItems.findIndex(it => it && it.checked && it.enabled);
            if (preChecked > 0) currentIndex = preChecked;
        }
        guard.ready = true;
        reconcileSelection();
        applyLayout();
    }

    onNavItemsChanged: {
        reconcileSelection();
        applyLayout();
    }
    onSlotsChanged: applyLayout()
    onCurrentIndexChanged: reconcileSelection()
    onValidChanged: {
        reconcileSelection();
        applyLayout();
    }
    onEnabledChanged: reconcileSelection()

    function applyLayout() {
        if (!guard.ready || !valid || slots.length !== count) return;
        for (let i = 0; i < count; ++i) {
            const item = navItems[i];
            const slot = slots[i];
            if (!item || !slot) continue;
            item.x = slot.x;
            item.y = slot.y;
            item.width = slot.width;
            item.height = slot.height;
        }
    }

    function reconcileSelection() {
        if (!guard.ready || guard.syncing || !count) return;
        guard.syncing = true;
        try {
            // If declared child items initially specified checked: true and currentIndex is default 0,
            // honor the declared checked item on initial setup if currentIndex === 0 and item[0] wasn't checked.
            let target = currentIndex;
            if (!Number.isInteger(target) || target < 0 || target >= count) {
                target = navItems.findIndex(it => it && it.enabled);
                if (target < 0) target = 0;
                currentIndex = target;
            }
            for (let i = 0; i < count; ++i) {
                if (navItems[i]) {
                    navItems[i].checked = (i === target);
                }
            }
        } finally {
            guard.syncing = false;
        }
    }

    function _syncCheckedFromChild(item) {
        if (!guard.ready || guard.syncing || !valid) return;
        const idx = navItems.indexOf(item);
        if (idx < 0 || !item.enabled) return;
        guard.syncing = true;
        try {
            currentIndex = idx;
            for (let i = 0; i < count; ++i) {
                if (navItems[i]) navItems[i].checked = (i === idx);
            }
        } finally {
            guard.syncing = false;
        }
    }

    function _activateItem(item) {
        if (!valid || !enabled) return;
        const idx = navItems.indexOf(item);
        if (idx < 0 || !item.enabled) return;
        const wasSelected = (idx === currentIndex);
        guard.syncing = true;
        try {
            currentIndex = idx;
            for (let i = 0; i < count; ++i) {
                if (navItems[i]) navItems[i].checked = (i === idx);
            }
        } finally {
            guard.syncing = false;
        }
        if (wasSelected) {
            reselected(idx);
        } else {
            activated(idx);
        }
    }

    function navigateFrom(item, key) {
        const enabledItems = navItems.filter(it => it && it.valid && it.enabled);
        if (!enabledItems.length) return;
        if (key === Qt.Key_Home) {
            const first = enabledItems[0];
            first.forceActiveFocus(Qt.TabFocusReason);
            first.focusReason = Qt.TabFocusReason;
            return;
        }
        if (key === Qt.Key_End) {
            const last = enabledItems[enabledItems.length - 1];
            last.forceActiveFocus(Qt.BacktabFocusReason);
            last.focusReason = Qt.BacktabFocusReason;
            return;
        }
        const pos = enabledItems.indexOf(item);
        if (pos < 0) return;
        const forward = key === Qt.Key_Down || key === (mirrored ? Qt.Key_Left : Qt.Key_Right);
        const next = enabledItems[(pos + (forward ? 1 : -1) + enabledItems.length) % enabledItems.length];
        const reason = forward ? Qt.TabFocusReason : Qt.BacktabFocusReason;
        next.forceActiveFocus(reason);
        next.focusReason = reason;
    }

    Rectangle {
        id: containerSurface
        objectName: "navigationBarSurface"
        anchors.fill: parent
        z: -1
        color: root.containerColor
        radius: 0
    }

    Item {
        id: generatedHost
        anchors.fill: parent
        visible: root.hasModelItems

        Repeater {
            id: repeater
            model: root.hasModelItems && Array.isArray(root.items) ? root.items : 0
            delegate: NavigationBarItem {
                required property int index
                required property var modelData
                objectName: "navigationBarItem-" + index
                _hostBar: root
                text: typeof modelData?.text === "string" ? modelData.text : ""
                iconName: typeof modelData?.iconName === "string" ? modelData.iconName : ""
                badge: modelData ? modelData.badge : null
                enabled: modelData?.enabled === undefined ? true : Boolean(modelData.enabled)
                accessibleText: typeof modelData?.accessibleText === "string" ? modelData.accessibleText : ""
                checked: index === root.currentIndex
            }
        }
    }

    Connections {
        target: root
        function onWidthChanged() { root.applyLayout(); }
        function onHeightChanged() { root.applyLayout(); }
    }
}
