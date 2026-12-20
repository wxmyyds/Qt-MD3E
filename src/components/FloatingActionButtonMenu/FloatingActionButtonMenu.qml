import QtQuick
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

Item {
    id: root

    required property string text
    required property string iconName
    required property var actions
    property string size: "medium"
    property string variant: "primaryContainer"
    property string closeText: qsTr("Close menu")
    readonly property string colorSet: trigger._palette ? trigger._palette.set : ""
    property color itemContainerColor: trigger._palette ? trigger._palette.container : "transparent"
    property color itemContentColor: trigger._palette ? trigger._palette.onContainer : "transparent"
    property color closeContainerColor: trigger._palette ? trigger._palette.accent : "transparent"
    property color closeContentColor: trigger._palette ? trigger._palette.onAccent : "transparent"
    readonly property bool expanded: menu.active
    readonly property bool valid: trigger.valid && iconName.trim().length > 0 && closeText.trim().length > 0
        && Array.isArray(actions) && actions.length >= 2 && actions.length <= 6
        && actions.every(action => action && typeof action.text === "string" && action.text.trim().length > 0
            && !/[\r\n\u2028\u2029]/.test(action.text)
            && (action.iconName === undefined || typeof action.iconName === "string")
            && (action.enabled === undefined || typeof action.enabled === "boolean"))
    signal triggered(int index)

    implicitWidth: trigger.implicitWidth
    implicitHeight: trigger.implicitHeight
    visible: valid
    onVisibleChanged: if (!visible) close()
    onEnabledChanged: if (!enabled) close()
    onValidChanged: if (!valid) close()
    onActionsChanged: if (expanded) close()

    function open() {
        if (valid && enabled && visible && Window.window && !menu.visible) {
            menu.keyboard = trigger.visualFocus;
            menu.open();
        }
    }
    function close() {
        if (expanded)
            menu.close();
    }

    FloatingActionButton {
        id: trigger
        objectName: "fabMenuTrigger"
        // Keep a single focusable button, including while the modal overlay is active.
        parent: menu.visible ? menu.contentItem : root
        z: 1
        width: implicitWidth + (Appearance.fabMenu.closeSize - implicitWidth) * menu.progress
        height: width
        x: menu.rtl ? 0 : parent.width - width
        y: menu.visible ? menu.offset : 0
        size: root.size
        variant: root.variant
        text: root.text
        iconName: menu.progress >= 0.5 ? "close" : root.iconName
        iconSize: sizeToken ? sizeToken.icon + (Appearance.fabMenu.closeIcon - sizeToken.icon) * menu.progress : -1
        _surfaceRadius: effectiveRadius + (Appearance.fabMenu.closeSize / 2 - effectiveRadius) * menu.progress
        _tooltipEnabled: !menu.visible
        // The spring already drives each frame, including the surface corners.
        _animateSurface: false
        containerColor: ColorScheme.mix(root.closeContainerColor, defaultContainerColor, menu.progress)
        contentColor: ColorScheme.mix(root.closeContentColor, defaultContentColor, menu.progress)
        enabled: root.valid && root.enabled && root.visible
        Accessible.name: root.expanded ? root.closeText : root.text
        Accessible.description: root.expanded ? qsTr("Expanded") : qsTr("Collapsed")
        onClicked: root.expanded ? root.close() : root.open()
        Keys.onPressed: event => menu.navigate(event, -1)
    }

    T.Popup {
        id: menu
        objectName: "fabMenuPopup"
        property bool active: false
        property bool keyboard: false
        property real progress: 0
        property real stagger: 0
        readonly property int revealedCount: Math.round(buttons.count * stagger)
        readonly property bool rtl: root.LayoutMirroring.enabled
        readonly property real listHeight: column.implicitHeight + inset + Appearance.fabMenu.closeGap
        readonly property real offset: Math.min(listHeight, Math.max(0, top - edge))
        readonly property real edge: Appearance.fabMenu.edgePadding
        readonly property real inset: Appearance.button.focusOffset + Appearance.button.focusThickness
        readonly property real top: visible && root.parent
            ? root.parent.mapToItem(null, root.x, root.y).y : 0
        parent: root
        modal: true
        dim: false
        focus: true
        closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside
        width: Math.max(root.width, column.implicitWidth)
        height: offset + root.height
        x: rtl ? 0 : root.width - width
        y: -offset
        padding: 0
        onAboutToShow: {
            active = true;
            viewport.contentY = 0;
        }
        onVisibleChanged: if (visible) trigger.forceActiveFocus(keyboard ? Qt.TabFocusReason : Qt.MouseFocusReason)
        onAboutToHide: active = false
        onClosed: {
            if (root.visible && root.enabled && root.valid)
                trigger.forceActiveFocus(keyboard ? Qt.TabFocusReason : Qt.MouseFocusReason);
        }
        enter: Transition {
            MenuMotion { target: menu; property: "progress"; to: 1; spec: Appearance.fabMenu.itemMotion }
            MenuMotion { target: menu; property: "stagger"; to: 1; spec: Appearance.fabMenu.staggerMotion }
        }
        exit: Transition {
            MenuMotion { target: menu; property: "progress"; to: 0; spec: Appearance.fabMenu.itemMotion }
            SequentialAnimation {
                MenuMotion { target: menu; property: "stagger"; to: 0; spec: Appearance.fabMenu.staggerMotion }
                // The last row can start fading on the final stagger frame.
                PauseAnimation { duration: Appearance.fabMenu.effectsMotion.duration }
            }
        }

        function navigate(event, current) {
            if (!active)
                return;
            const forward = event.key === Qt.Key_Tab || event.key === Qt.Key_Down;
            if (!forward && event.key !== Qt.Key_Backtab && event.key !== Qt.Key_Up)
                return;
            event.accepted = true;
            keyboard = true;
            const count = buttons.count + 1;
            for (let i = 1; i <= count; ++i) {
                const next = (current + 1 + (forward ? i : -i) + count) % count - 1;
                const button = next < 0 ? trigger : buttons.itemAt(next).button;
                if (button.enabled) {
                    button.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
                    return;
                }
            }
        }

        contentItem: Item {
            MouseArea {
                anchors.fill: parent
                onClicked: root.close()
            }
            Flickable {
                id: viewport
                objectName: "fabMenuViewport"
                x: -menu.inset
                y: 0
                width: menu.width + 2 * menu.inset
                // Scroll under the fixed close button. The tail clearance lets the last
                // action settle fully above the button, including its focus ring.
                height: menu.height
                contentWidth: width
                contentHeight: menu.listHeight + root.height
                clip: contentHeight > height
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.VerticalFlick
                Column {
                    id: column
                    x: menu.inset
                    y: menu.inset
                    spacing: Appearance.fabMenu.itemGap
                    Repeater {
                        id: buttons
                        model: root.valid ? root.actions : []
                        // Keep the full row in the column even when its button has zero width.
                        delegate: Item {
                            id: row
                            required property int index
                            required property var modelData
                            readonly property alias button: action
                            // Reserve extra space for the spatial spring's overshoot.
                            implicitWidth: action.implicitWidth
                            width: Math.max(implicitWidth, action.width)
                            height: action.implicitHeight
                            x: menu.rtl ? 0 : menu.width - width

                            Button {
                                id: action
                                objectName: "fabMenuAction" + row.index
                                readonly property bool revealed: row.index >= buttons.count - menu.revealedCount
                                property real extent: revealed ? 1 : 0
                                Behavior on extent { MenuMotion { spec: Appearance.fabMenu.itemMotion } }
                                opacity: revealed ? 1 : 0
                                Behavior on opacity { MenuMotion { spec: Appearance.fabMenu.effectsMotion } }
                                width: opacity > 0 ? row.implicitWidth * Math.max(0, extent) : 0
                                x: menu.rtl ? 0 : row.width - width
                                clip: extent < 1
                                // Keep the intrinsic icon/label row aligned to the trailing edge.
                                contentItem.transform: Translate {
                                    x: !action.opacity ? 0 : (action.contentItem.implicitWidth - action.availableWidth) / 2
                                        + (menu.rtl ? 0 : action.width - row.implicitWidth)
                                }
                                LayoutMirroring.enabled: menu.rtl
                                LayoutMirroring.childrenInherit: true
                                size: "medium"
                                variant: "filled"
                                elevation: !enabled ? 0 : down || visualFocus ? Appearance.fabMenu.activeElevation
                                    : hovered ? Appearance.fabMenu.hoveredElevation : 0
                                text: row.modelData.text
                                iconName: row.modelData.iconName ?? ""
                                enabled: row.modelData.enabled !== false
                                containerColor: root.itemContainerColor
                                contentColor: root.itemContentColor
                                Keys.onPressed: event => menu.navigate(event, row.index)
                                onActiveFocusChanged: {
                                    if (activeFocus) {
                                        const bottom = menu.inset + row.y + height + Appearance.fabMenu.closeGap;
                                        viewport.contentY = Math.max(0, Math.min(row.y,
                                            Math.max(viewport.contentY, bottom - menu.offset)));
                                    }
                                }
                                onClicked: {
                                    if (!menu.active)
                                        return;
                                    root.close();
                                    root.triggered(row.index);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
