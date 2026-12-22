import QtQuick

Flickable {
    id: scroll
    required property Item owner
    required property Item panel
    property real horizontalPadding: 0
    contentWidth: width
    contentHeight: body.height
    readonly property real bodyHeight: body.height
    flickableDirection: Flickable.VerticalFlick
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    function moveTo(pos) { contentY = Math.max(0, Math.min(contentHeight - height, pos)); }
    onContentHeightChanged: Qt.callLater(reveal)
    onHeightChanged: {
        if (panel.visible && !panel.controller._dragging && panel.controller.targetValue !== SheetState.Hidden)
            reveal();
    }
    function reveal() {
        const item = Window.window?.activeFocusItem;
        let ancestor = item;
        while (ancestor && ancestor !== body) ancestor = ancestor.parent;
        if (!ancestor) return;
        if (!height) {
            panel._focusFirst(Qt.TabFocusReason);
            return;
        }
        const top = item.mapToItem(body, 0, 0).y;
        if (top < contentY) moveTo(top);
        else if (top + item.height > contentY + height) moveTo(top + item.height - height);
    }
    Connections {
        target: scroll.Window.window
        function onActiveFocusItemChanged() { if (panel.visible) scroll.reveal(); }
    }
    Loader {
        id: body
        x: scroll.horizontalPadding
        width: Math.max(0, scroll.width - 2 * x)
        sourceComponent: owner.content
        onLoaded: if (item instanceof Text) item.color = Qt.binding(() => owner.contentColor)
    }
}
