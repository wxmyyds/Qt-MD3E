import QtQuick

Item {
    id: root
    property QtObject _style
    readonly property QtObject spec: _style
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

    readonly property bool hasModelItems: items !== null && items !== undefined
    property var declaredItems: []
    property var generatedItems: []
    function collect(repeater) {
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
    property bool _configurationValid: false
    readonly property bool valid: _configurationValid
    visible: valid
    Accessible.role: Accessible.PageTabList

    readonly property bool _syncingSelection: guard.syncing
    readonly property bool _ready: guard.initialized

    QtObject {
        id: guard
        property bool ready: false
        property bool initialized: false
        property bool syncing: false
    }

    Component.onCompleted: {
        if (!hasModelItems && currentIndex === 0 && declaredItems.length > 0 && !declaredItems[0].checked) {
            const preChecked = declaredItems.findIndex(it => it && it.checked && it.enabled);
            if (preChecked > 0) currentIndex = preChecked;
        }
        guard.ready = true;
        reconcileSelection();
        guard.initialized = true;
    }

    onNavItemsChanged: reconcileSelection()
    onCurrentIndexChanged: reconcileSelection()

    function reconcileSelection() {
        if (!guard.ready || guard.syncing || !count) return;
        guard.syncing = true;
        try {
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

    function _activateItem(item) {
        if (!valid || !enabled || !item.enabled) return;
        const idx = navItems.indexOf(item);
        if (idx < 0) return;
        if (idx === currentIndex) {
            reselected(idx);
        } else {
            currentIndex = idx;
            activated(idx);
        }
    }

    property var _leadingControls: []
    readonly property var focusTargets: _leadingControls.concat(navItems).filter(it => it && it.visible && it.enabled)

    function navigateFrom(item, key) {
        const enabledItems = focusTargets;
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

}
