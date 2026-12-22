import QtQuick

SearchSurface {
    id: panel
    required property Item owner
    required property Flickable bodyScroll
    readonly property SheetState controller: owner._controller
    readonly property real extent: controller ? controller._extent : 0
    visible: !!controller && controller._present
    enabled: owner.enabled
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
    onVisibleChanged: {
        if (owner._layer !== owner || !Window.window) return;
        if (visible) previousFocus = Window.window.activeFocusItem;
        else {
            let item = Window.window.activeFocusItem;
            while (item && item !== panel) item = item.parent;
            if (item && previousFocus?.visible && previousFocus.enabled)
                previousFocus.forceActiveFocus(Qt.OtherFocusReason);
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
