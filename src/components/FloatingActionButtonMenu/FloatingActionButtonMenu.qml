import QtQuick
import QtQuick.Templates as T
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
        width: implicitWidth + (Appearance.fabMenu.closeSize - implicitWidth) * menu.progress
        height: width
        x: menu.rtl ? 0 : parent.width - width
        y: menu.visible ? menu.offset : 0
        size: root.size
        variant: root.variant
        text: root.text
        iconName: root.expanded ? "close" : root.iconName
        iconSize: root.expanded ? Appearance.fabMenu.closeIcon : -1
        _surfaceRadius: effectiveRadius + (Appearance.fabMenu.closeSize / 2 - effectiveRadius) * menu.progress
        _tooltipEnabled: !menu.visible
        containerColor: root.expanded ? root.closeContainerColor : defaultContainerColor
        contentColor: root.expanded ? root.closeContentColor : defaultContentColor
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
        readonly property bool rtl: root.LayoutMirroring.enabled
        readonly property real offset: viewport.height - inset + Appearance.fabMenu.closeGap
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
            NumberAnimation {
                target: menu
                property: "progress"
                to: 1
                duration: Appearance.fabMenu.motion.duration
                easing.type: Appearance.fabMenu.motion.type
                easing.bezierCurve: Appearance.fabMenu.motion.bezierCurve
            }
        }
        exit: Transition {
            NumberAnimation {
                target: menu
                property: "progress"
                to: 0
                duration: Appearance.animation.expressiveEffects.duration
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
                const button = next < 0 ? trigger : buttons.itemAt(next);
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
                height: Math.max(0, Math.min(contentHeight,
                    menu.top - menu.edge - Appearance.fabMenu.closeGap + menu.inset))
                contentWidth: width
                contentHeight: column.implicitHeight + 2 * menu.inset
                clip: true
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
                        delegate: Button {
                            required property int index
                            required property var modelData
                            objectName: "fabMenuAction" + index
                            readonly property real delay: Math.min(0.95, (buttons.count - 1 - index) * Appearance.fabMenu.stagger)
                            readonly property real reveal: Math.min(1, Math.max(0, (menu.progress - delay) / (1 - delay)))
                            x: menu.rtl ? 0 : menu.width - width
                            LayoutMirroring.enabled: menu.rtl
                            LayoutMirroring.childrenInherit: true
                            size: "medium"
                            variant: "filled"
                            text: modelData.text
                            iconName: modelData.iconName ?? ""
                            enabled: modelData.enabled !== false
                            containerColor: root.itemContainerColor
                            contentColor: root.itemContentColor
                            opacity: reveal
                            transformOrigin: menu.rtl ? Item.BottomLeft : Item.BottomRight
                            scale: reveal
                            Keys.onPressed: event => menu.navigate(event, index)
                            onActiveFocusChanged: {
                                if (activeFocus) {
                                    const bottom = y + height + 2 * menu.inset;
                                    viewport.contentY = Math.max(0, Math.min(y,
                                        Math.max(viewport.contentY, bottom - viewport.height)));
                                }
                            }
                            onClicked: {
                                if (!menu.active)
                                    return;
                                root.close();
                                root.triggered(index);
                            }
                        }
                    }
                }
            }
        }
    }
}
