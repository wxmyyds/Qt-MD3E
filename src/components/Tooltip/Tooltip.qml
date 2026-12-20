import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme

T.Popup {
    id: root

    required property Item target
    property string variant: "plain"
    property string placement: "auto"
    property string text: ""
    property string headline: ""
    property string supportingText: ""
    property string action1Text: ""
    property string action2Text: ""
    property bool persistent: false
    property bool requested: !persistent && target instanceof T.Control && (target.hovered || target.visualFocus)
        && !(target instanceof T.AbstractButton && target.pressed)
    property int showDelay: persistent ? 0 : Appearance.tooltip.showDelay
    property int dismissDelay: persistent ? 0 : Appearance.tooltip.dismissDelay
    property real gap: Appearance.tooltip.gap
    property color containerColor: isPlain ? Theme.colors.inverseSurface : Theme.colors.surfaceContainer
    property color contentColor: isPlain ? Theme.colors.inverseOnSurface : Theme.colors.onSurfaceVariant
    signal action1Triggered()
    signal action2Triggered()

    readonly property bool isPlain: variant === "plain"
    readonly property bool isRich: variant === "rich"
    readonly property bool hasActions: isRich && (action1Text.length > 0 || action2Text.length > 0)
    readonly property bool valid: (placement === "auto" || placement === "above" || placement === "below")
        && (isPlain ? !persistent && text.trim().length > 0
            : isRich && (headline.trim().length > 0 || supportingText.trim().length > 0)
                && validAction(action1Text) && validAction(action2Text))
    readonly property bool available: valid && !!target && target.enabled && target.visible && !!target.Window.window
    readonly property bool wanted: available && (requested || hold.active)

    function validAction(label) {
        return !label.length || (label.trim().length > 0 && !/[\r\n\u2028\u2029]/.test(label));
    }

    parent: target
    margins: Appearance.tooltip.edgePadding
    x: target ? Math.round((target.width - width) / 2) : 0
    y: {
        if (!target || !target.Window.window || !visible)
            return 0;
        const top = target.parent ? target.parent.mapToItem(null, target.x, target.y).y : target.y;
        const above = top - margins;
        const below = target.Window.window.height - top - target.height - margins;
        const preferAbove = placement === "above" || (placement === "auto" && isPlain);
        const needed = height + gap;
        const useAbove = (preferAbove && above >= needed) || (below < needed && above > below);
        return useAbove ? -needed : target.height + gap;
    }
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent
    leftPadding: isPlain ? Appearance.tooltip.horizontalPadding : Appearance.tooltip.richHorizontalPadding
    rightPadding: leftPadding
    topPadding: isPlain ? Appearance.tooltip.verticalPadding : Appearance.tooltip.richTopPadding
    bottomPadding: isPlain ? Appearance.tooltip.verticalPadding : Appearance.tooltip.richBottomPadding
    implicitWidth: Math.min(Appearance.tooltip.maximumWidth,
        Math.max(isPlain ? Appearance.tooltip.minimumWidth : Appearance.tooltip.richMinimumWidth, content.implicitWidth + leftPadding + rightPadding))
    implicitHeight: Math.max(isPlain ? Appearance.tooltip.minimumHeight : Appearance.tooltip.richMinimumHeight,
        content.implicitHeight + topPadding + bottomPadding)

    // Visible tips register only with their own window, never with the theme singleton.
    component TipSession: Item {
        required property T.Popup popup
        visible: false
        onParentChanged: {
            if (parent) {
                for (const peer of Array.from(parent.children)) {
                    if (peer !== this && peer instanceof TipSession)
                        peer.popup.close();
                }
            }
        }
    }
    TipSession {
        popup: root
        parent: root.visible ? root.T.Overlay.overlay : null
    }

    Connections {
        id: hold
        target: !root.persistent && root.target instanceof T.AbstractButton ? root.target : null
        property bool active: false
        function onPressAndHold() { active = true; }
        function onPressedChanged() { if (!target.pressed) active = false; }
    }
    Timer {
        id: showTimer
        interval: root.showDelay
        onTriggered: root.open()
    }
    Timer {
        interval: root.dismissDelay
        running: root.visible && !root.wanted && !hover.hovered && !root.activeFocus && !root.persistent
        onTriggered: root.close()
    }
    onWantedChanged: {
        if (wanted) {
            if (!visible) {
                if (!hold.active && showDelay > 0)
                    showTimer.restart();
                else
                    open();
            }
        } else {
            showTimer.stop();
            if (persistent)
                close();
        }
    }
    onAvailableChanged: if (!available) close()

    Shortcut {
        sequence: "Esc"
        enabled: root.visible && !root.activeFocus
        onActivated: root.close()
    }
    Shortcut {
        sequence: "Tab"
        enabled: root.visible && root.hasActions && root.target.activeFocus
        onActivated: content.item.first.forceActiveFocus(Qt.TabFocusReason)
    }

    contentItem: Loader {
        id: content
        focus: true
        Accessible.role: Accessible.ToolTip
        Accessible.name: root.isPlain ? root.text : root.headline || root.supportingText
        Accessible.description: root.isRich && root.headline ? root.supportingText : ""
        sourceComponent: root.isPlain ? plain : rich
    }
    Component {
        id: plain
        Text {
            objectName: "tooltipPlainText"
            text: root.text
            textFormat: Text.PlainText
            color: root.contentColor
            font.family: Appearance.tooltip.typography.family
            font.pixelSize: Appearance.tooltip.typography.pixelSize
            font.weight: Appearance.tooltip.typography.weight
            font.letterSpacing: Appearance.tooltip.typography.letterSpacing
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            maximumLineCount: 1
            elide: Text.ElideRight
            Accessible.ignored: true
        }
    }
    Component {
        id: rich
        ColumnLayout {
            id: body
            readonly property Item first: root.action1Text ? firstAction : secondAction
            spacing: 0

            Text {
                objectName: "tooltipHeadline"
                visible: root.headline.length > 0
                Layout.fillWidth: true
                text: root.headline
                textFormat: Text.PlainText
                color: root.contentColor
                font.family: Typography.titleSmall.family
                font.pixelSize: Typography.titleSmall.pixelSize
                font.weight: Typography.titleSmall.weight
                font.letterSpacing: Typography.titleSmall.letterSpacing
                wrapMode: Text.Wrap
                Accessible.ignored: true
            }
            Text {
                objectName: "tooltipSupportingText"
                visible: root.supportingText.length > 0
                Layout.topMargin: root.headline.length ? Appearance.tooltip.richTextSpacing : 0
                Layout.fillWidth: true
                text: root.supportingText
                textFormat: Text.PlainText
                color: root.contentColor
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
                font.weight: Typography.bodyMedium.weight
                font.letterSpacing: Typography.bodyMedium.letterSpacing
                wrapMode: Text.Wrap
                Accessible.ignored: true
            }
            Flow {
                visible: root.hasActions
                Layout.topMargin: Appearance.tooltip.richActionGap
                // Align action text, not the transparent target, with the supporting text.
                Layout.leftMargin: -Math.min(root.leftPadding, body.first.leftPadding)
                Layout.fillWidth: true
                spacing: Appearance.tooltip.richSpacing
                Button {
                    id: firstAction
                    objectName: "tooltipAction1"
                    text: root.action1Text
                    variant: "text"
                    size: "extraSmall"
                    Keys.onTabPressed: body.advance(firstAction)
                    Keys.onBacktabPressed: body.back(firstAction)
                    onClicked: {
                        root.close();
                        root.action1Triggered();
                    }
                }
                Button {
                    id: secondAction
                    objectName: "tooltipAction2"
                    text: root.action2Text
                    variant: "text"
                    size: "extraSmall"
                    Keys.onTabPressed: body.advance(secondAction)
                    Keys.onBacktabPressed: body.back(secondAction)
                    onClicked: {
                        root.close();
                        root.action2Triggered();
                    }
                }
            }
            function advance(current) {
                if (current === firstAction && secondAction.visible) {
                    secondAction.forceActiveFocus(Qt.TabFocusReason);
                    return;
                }
                root.close();
                root.target.nextItemInFocusChain().forceActiveFocus(Qt.TabFocusReason);
            }
            function back(current) {
                if (current === first) {
                    root.close();
                    root.target.forceActiveFocus(Qt.BacktabFocusReason);
                } else {
                    firstAction.forceActiveFocus(Qt.BacktabFocusReason);
                }
            }
        }
    }
    background: Rectangle {
        color: root.containerColor
        HoverHandler { id: hover }
        SurfaceShadow {
            objectName: "tooltipShadow"
            targetElevation: root.isRich ? Appearance.tooltip.richElevation : 0
            leftCorner: parent.radius
            tint: Theme.colors.shadow
        }
        radius: root.isPlain ? Appearance.tooltip.cornerRadius : Appearance.tooltip.richCornerRadius
    }
}
