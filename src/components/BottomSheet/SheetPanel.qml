import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: root
    required property Component content
    property Component dragHandle: BottomSheetDefaults.DragHandle {}
    property rect contentWindowInsets
    property real shape: _spec.corner
    property color containerColor: _spec.containerColor
    property color contentColor: _spec.contentColor
    property real tonalElevation: 0
    signal dismissRequest()

    readonly property QtObject _spec: Appearance.bottomSheet
    property SheetState _controller
    property real _maxWidth
    property bool _gestures
    property bool _backEnabled
    property real _shadow
    property Item _layer: root
    readonly property bool _rtl: LayoutMirroring.enabled
    function _focusFirst(reason) {
        const first = panel.nextItemInFocusChain(true);
        let ancestor = first;
        while (ancestor && ancestor !== panel) ancestor = ancestor.parent;
        (ancestor ? first : panel).forceActiveFocus(reason);
    }
    Binding { target: root._controller; property: "_host"; value: viewport }
    Connections {
        target: root._controller
        function on_Dismissed() { root.dismissRequest(); }
        function onTargetValueChanged() {
            if (root._controller.targetValue !== SheetState.Expanded) scroll.contentY = 0;
        }
    }
    Item {
        id: viewport
        parent: root._layer
        anchors.fill: parent
        clip: true
        LayoutMirroring.enabled: root._rtl
        LayoutMirroring.childrenInherit: true
        readonly property bool wide: width > root._spec.wideBreakpoint
        readonly property real maximum: Math.max(0, Math.min(height - (wide ? root._spec.wideMargin : root._spec.compactMargin),
            handle.height + body.height + root.contentWindowInsets.y + root.contentWindowInsets.height))
        SearchSurface {
            id: panel
            objectName: "sheetPanel"
            readonly property SheetState controller: root._controller
            readonly property real extent: controller ? controller._extent : 0
            visible: !!controller && controller._present
            enabled: root.enabled
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(0, Math.min(root._maxWidth, viewport.width - (viewport.wide ? 2 * root._spec.wideMargin : 0)))
            height: viewport.maximum
            y: viewport.height - extent
            topLeftRadius: Math.max(0, Math.min(root.shape, width / 2, height / 2))
            topRightRadius: topLeftRadius
            baseColor: root.containerColor
            tonalElevation: root.tonalElevation
            shadowElevation: root._shadow
            shadowColor: root._spec.shadowColor
            property Item previousFocus
            onVisibleChanged: {
                if (root._layer !== root || !Window.window) return;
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
                enabled: panel.visible && panel.enabled && root._backEnabled
                autoRepeat: false
                onActivated: panel.controller._back()
            }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) {
                    event.accepted = true;
                    scroll.moveTo(scroll.contentY + (event.key === Qt.Key_PageDown ? scroll.height : -scroll.height));
                }
            }
            MouseArea { anchors.fill: parent }
            T.AbstractButton {
                id: handle
                objectName: "sheetHandle"
                visible: !!root.dragHandle
                x: root.contentWindowInsets.x
                y: root.contentWindowInsets.y
                width: scroll.width
                height: root.dragHandle ? Math.max(root._spec.handleTarget, marker.height + 2 * root._spec.handlePadding) : 0
                hoverEnabled: true
                focusPolicy: Qt.StrongFocus
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("拖动手柄")
                Accessible.onPressAction: if (enabled) panel.controller._toggle()
                onClicked: panel.controller._toggle()
                Keys.onReturnPressed: event => { if (!event.isAutoRepeat) click(); }
                Keys.onEnterPressed: event => { if (!event.isAutoRepeat) click(); }
                Loader {
                    id: marker
                    objectName: "sheetMarker"
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: root._spec.handlePadding
                    sourceComponent: root.dragHandle
                }
                StateLayer {
                    anchors.centerIn: marker
                    width: marker.width + root._spec.handlePadding
                    height: marker.height + root._spec.handlePadding
                    layerRadius: height / 2
                    color: root._spec.handleColor
                    focused: handle.visualFocus
                    hovered: handle.hovered
                    pressed: handle.down
                    dragged: drag.active
                }
                Rectangle {
                    objectName: "sheetFocus"
                    visible: handle.visualFocus
                    anchors.fill: marker
                    anchors.margins: -root._spec.focusOffset - border.width
                    border.width: root._spec.focusThickness
                    border.color: root._spec.focusColor
                    radius: height / 2
                    color: "transparent"
                }
            }
            Flickable {
                id: scroll
                objectName: "sheetScroll"
                x: root.contentWindowInsets.x
                y: handle.height + root.contentWindowInsets.y
                width: Math.max(0, parent.width - x - root.contentWindowInsets.width)
                height: Math.max(0, panel.extent - y - root.contentWindowInsets.height)
                contentWidth: width
                contentHeight: body.height
                boundsBehavior: Flickable.StopAtBounds
                interactive: !root._gestures
                clip: true
                function moveTo(pos) { contentY = Math.max(0, Math.min(contentHeight - height, pos)); }
                onHeightChanged: {
                    if (panel.visible && !panel.controller._dragging && panel.controller.targetValue !== SheetState.Hidden)
                        reveal();
                }
                function reveal() {
                    const item = Window.window?.activeFocusItem;
                    let ancestor = item;
                    while (ancestor && ancestor !== body) ancestor = ancestor.parent;
                    if (!ancestor || !height) return;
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
                    width: scroll.width
                    sourceComponent: root.content
                    onLoaded: if (item instanceof Text) item.color = Qt.binding(() => root.contentColor)
                }
            }
            MouseArea {
                anchors.fill: scroll
                acceptedButtons: Qt.NoButton
                onWheel: event => {
                    const delta = event.pixelDelta.y || event.angleDelta.y / 120 * root._spec.handleTarget;
                    if (!delta) { event.accepted = false; return; }
                    scroll.moveTo(scroll.contentY - delta);
                }
            }
            DragHandler {
                id: drag
                target: null
                enabled: root._gestures && panel.enabled && panel.visible
                xAxis.enabled: false
                property real origin
                property real initialScroll
                property bool fromHandle
                onEnabledChanged: if (!enabled && panel.controller) panel.controller._cancelDrag()
                onActiveChanged: {
                    if (active) {
                        fromHandle = centroid.pressPosition.y < scroll.y;
                        scroll.cancelFlick();
                        origin = panel.extent;
                        initialScroll = fromHandle ? 0 : scroll.contentY;
                        panel.controller._begin();
                        // Touch updates can coalesce into the single event that takes the grab.
                        move(centroid.scenePosition.y - centroid.scenePressPosition.y);
                    } else if (panel.controller?._dragging) {
                        if (root.enabled && root.visible && root._gestures) panel.controller._settle(-centroid.velocity.y);
                        else panel.controller._cancelDrag();
                    }
                }
                onActiveTranslationChanged: if (active) move(activeTranslation.y)
                function move(translation) {
                    if (!panel.controller._dragging) return;
                    // Wheel and keyboard scrolling can leave even a half-height sheet scrolled.
                    const delta = -translation;
                    const consumed = Math.min(0, Math.max(-initialScroll, delta));
                    const position = origin + delta - consumed;
                    panel.controller._drag(position);
                    if (!fromHandle) scroll.moveTo(initialScroll + consumed + Math.max(0, position - panel.height));
                }
            }
        }
    }
}
