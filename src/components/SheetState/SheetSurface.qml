import QtQuick

SearchSurface {
    id: panel
    required property Item owner
    required property Flickable bodyScroll
    readonly property SheetState controller: owner._controller
    readonly property real extent: controller ? controller._extent : 0
    visible: !!controller && controller._present
    readonly property bool exiting: !!controller && controller._present && !controller._dragging
        && controller.targetValue === SheetState.Hidden
    // The opener may remain disabled until the sheet is hidden. Keep focus on
    // the host during exit unless the user has already moved into the page.
    property bool inputBlocked: false
    onExitingChanged: {
        if (exiting && previousFocus && containsFocus()) owner.forceActiveFocus(Qt.OtherFocusReason);
        inputBlocked = exiting;
    }
    enabled: owner.enabled && !inputBlocked
    baseColor: owner.containerColor
    tonalElevation: owner.tonalElevation
    shadowElevation: 0
    function _focusFirst(reason) {
        const first = panel.nextItemInFocusChain(true);
        let ancestor = first;
        while (ancestor && ancestor !== panel) ancestor = ancestor.parent;
        (ancestor ? first : panel).forceActiveFocus(reason);
    }
    property Item previousFocus
    property bool keyboard: false
    function containsFocus() {
        let item = Window.window?.activeFocusItem;
        while (item && item !== panel) item = item.parent;
        return !!item;
    }
    onVisibleChanged: {
        if (owner._layer !== owner || !Window.window) return;
        if (visible) {
            previousFocus = Window.window.activeFocusItem;
            keyboard = !!previousFocus?.visualFocus;
        } else {
            if ((owner.activeFocus || containsFocus()) && previousFocus?.visible && previousFocus.enabled)
                previousFocus.forceActiveFocus(keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason);
            previousFocus = null;
        }
    }
    Shortcut {
        sequences: ["Escape", "Back"]
        enabled: panel.visible && panel.enabled && owner._backEnabled
        autoRepeat: false
        onActivated: panel.controller._back()
    }
    Keys.onPressed: event => {
        if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) {
            event.accepted = true;
            bodyScroll.moveTo(bodyScroll.contentY + (event.key === Qt.Key_PageDown ? bodyScroll.height : -bodyScroll.height));
        }
    }
    MouseArea { anchors.fill: parent }
}
