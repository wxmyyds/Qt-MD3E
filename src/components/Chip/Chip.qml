import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Icons
import MD3E.Theme

T.AbstractButton {
    id: root

    required text
    property string variant: "filter"
    property string iconName: ""
    property url avatarSource
    property bool showCheckmark: true
    property bool elevated: false
    property string trailingAction: input ? "remove" : "none"
    property bool compactMenu: false
    property bool dragged: false
    property string trailingText: trailingAction === "menu" ? qsTr("Options for %1").arg(text) : qsTr("Remove %1").arg(text)
    property color containerColor: checked ? Theme.colors.secondaryContainer
        : elevated ? Theme.colors.surfaceContainerLow : dragged ? Theme.colors.surface : "transparent"
    property color contentColor: checked ? Theme.colors.onSecondaryContainer : Theme.colors.onSurfaceVariant
    property color outlineColor: Theme.colors.outlineVariant
    property color stateLayerColor: contentColor
    property color rippleColor: stateLayerColor
    property color focusIndicatorColor: Theme.colors.secondary
    property color shadowColor: Theme.colors.shadow
    signal menuRequested()
    signal removeRequested()

    readonly property bool input: variant === "input"
    readonly property bool hasAvatar: avatarSource.toString().length > 0
    readonly property bool hasTrailing: trailingAction !== "none"
    readonly property bool split: hasTrailing && !compactMenu
    readonly property bool valid: text.trim().length > 0 && !/[\r\n\u2028\u2029]/.test(text)
        && (input ? !elevated && trailingAction === "remove"
                  : variant === "filter" && !hasAvatar && ["none", "remove", "menu"].includes(trailingAction))
        && !(hasAvatar && iconName.length) && (!compactMenu || trailingAction === "menu")
        && (!split || trailingText.trim().length > 0)
    readonly property QtObject tokens: Appearance.chip
    readonly property bool showTick: checked && showCheckmark && (!input || hasAvatar || iconName.length > 0)
    readonly property bool leading: hasAvatar || showTick || iconName.length > 0
    readonly property real leadingSize: hasAvatar ? tokens.avatarSize : tokens.iconSize
    readonly property real startSpace: hasAvatar ? tokens.avatarPadding : leading ? tokens.iconPadding
        : input ? tokens.inputPadding : tokens.filterPadding
    readonly property real endSpace: hasTrailing ? tokens.iconPadding : tokens.filterPadding
    readonly property real minimumWidth: split ? 2 * tokens.minimumTarget : tokens.minimumTarget
    readonly property real naturalWidth: startSpace + endSpace + Math.ceil(label.implicitWidth)
        + (leading ? leadingSize + tokens.gap : 0) + (hasTrailing ? tokens.iconSize + tokens.gap : 0)
    readonly property color disabledSurface: ColorScheme.applyAlpha(Theme.colors.onSurface,
        elevated ? tokens.disabledElevatedContainerOpacity : tokens.disabledContainerOpacity)
    readonly property color effectiveContentColor: enabled ? contentColor
        : ColorScheme.applyAlpha(Theme.colors.onSurface, tokens.disabledContentOpacity)
    readonly property bool interactive: enabled && visible && valid && !dragged

    visible: valid
    checkable: !compactMenu
    hoverEnabled: true
    focusPolicy: interactive ? Qt.StrongFocus : Qt.NoFocus
    implicitWidth: Math.max(minimumWidth, naturalWidth)
    implicitHeight: Math.max(tokens.height, tokens.minimumTarget)
    Layout.minimumWidth: minimumWidth
    Layout.minimumHeight: implicitHeight
    leftInset: split ? Math.max(0, (minimumWidth - Math.max(tokens.minimumSplitWidth, naturalWidth)) / 2) : 0
    rightInset: leftInset
    topInset: (height - tokens.height) / 2
    bottomInset: topInset
    font.family: Typography.labelLarge.family
    font.pixelSize: Typography.labelLarge.pixelSize
    font.weight: Typography.labelLarge.weight
    font.letterSpacing: Typography.labelLarge.letterSpacing
    Accessible.role: autoExclusive ? Accessible.RadioButton : Accessible.Button
    Accessible.name: text
    Accessible.checkable: checkable
    Accessible.checked: checked
    containmentMask: QtObject {
        // Qt click() tests the center on release. At minimum width this is the
        // shared edge; the child button receives real pointer presses there first.
        function contains(point: point): bool {
            return root.interactive && point.y >= 0 && point.y < root.height && point.x >= 0 && point.x < root.width
                && (!root.split || (root.mirrored ? point.x >= tail.width : point.x <= tail.x));
        }
    }
    onInteractiveChanged: if (!interactive && focus) focus = false
    onClicked: if (compactMenu) menuRequested()
    onDownChanged: {
        if (down)
            ripple.startAt(Math.max(0, Math.min(pressX - surface.x, surface.width)),
                           Math.max(0, Math.min(pressY - surface.y, surface.height)));
        else
            ripple.finish();
    }
    function handleKey(event, button) {
        if (!interactive)
            return;
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            event.accepted = true;
            if (!event.isAutoRepeat)
                button.click();
        } else if (input && (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete)) {
            event.accepted = true;
            if (!event.isAutoRepeat)
                removeRequested();
        } else if ([Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down].includes(event.key)) {
            const forward = event.key === Qt.Key_Down || event.key === (mirrored ? Qt.Key_Left : Qt.Key_Right);
            const peers = Array.from(parent.children).filter(item => item instanceof Chip && item.interactive);
            const next = peers[peers.indexOf(root) + (forward ? 1 : -1)];
            if (next) {
                event.accepted = true;
                next.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
            }
        }
    }
    Keys.onPressed: event => handleKey(event, root)

    component Fade: ColorAnimation {
        duration: Appearance.animation.expressiveFastEffects.duration
        easing.type: Appearance.animation.expressiveFastEffects.type
        easing.bezierCurve: Appearance.animation.expressiveFastEffects.bezierCurve
    }
    background: Rectangle {
        id: surface
        objectName: "chipSurface"
        color: root.enabled ? root.containerColor : root.checked || root.elevated ? root.disabledSurface : "transparent"
        border.width: root.checked || root.elevated ? 0 : root.tokens.outlineWidth
        border.color: root.enabled ? root.outlineColor : root.disabledSurface
        radius: root.down ? root.tokens.pressedRadius : root.checked || root.hasAvatar ? height / 2 : root.tokens.radius
        Behavior on radius {
            enabled: root.interactive
            NumberAnimation {
                duration: Appearance.animation.expressiveFastSpatial.duration
                easing.type: Appearance.animation.expressiveFastSpatial.type
                easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
            }
        }
        Behavior on color { enabled: root.interactive; Fade {} }
        SurfaceShadow {
            objectName: "chipShadow"
            tint: root.shadowColor
            leftCorner: surface.radius
            targetElevation: !root.enabled ? 0 : root.dragged ? root.tokens.draggedElevation : !root.elevated ? 0
                : !root.down && !tail.down && (root.hovered || tail.hovered) ? root.tokens.hoveredElevation : root.tokens.restingElevation
        }
        StateLayer {
            objectName: "chipState"
            anchors.fill: parent
            layerRadius: surface.radius
            visible: !ripple.active
            color: root.stateLayerColor
            hovered: root.hovered && !tail.hovered
            focused: root.visualFocus
            dragged: root.dragged
        }
        RippleEffect {
            id: ripple
            objectName: "chipRipple"
            anchors.fill: parent
            shapeRadius: surface.radius
            color: root.rippleColor
            enabled: root.interactive
        }
        Rectangle {
            objectName: "chipFocus"
            anchors.fill: parent
            anchors.margins: -root.tokens.focusOffset - border.width
            radius: surface.radius - anchors.margins
            visible: root.visualFocus && root.interactive
            color: "transparent"
            border.color: root.focusIndicatorColor
            border.width: root.tokens.focusThickness
        }
    }

    contentItem: Item {
        LayoutMirroring.enabled: root.mirrored
        LayoutMirroring.childrenInherit: true
        Item {
            id: start
            visible: root.leading
            width: root.leadingSize
            height: width
            anchors.left: parent.left
            anchors.leftMargin: root.leftInset + root.startSpace
            anchors.verticalCenter: parent.verticalCenter
            Loader {
                anchors.fill: parent
                active: root.valid && root.hasAvatar && !root.showTick
                sourceComponent: Canvas {
                    objectName: "chipAvatar"
                    opacity: root.enabled ? 1 : root.tokens.disabledContentOpacity
                    antialiasing: true
                    Image {
                        id: image
                        source: root.avatarSource
                        visible: false
                        onStatusChanged: parent.requestPaint()
                    }
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.reset();
                        ctx.clearRect(0, 0, width, height);
                        if (image.status !== Image.Ready)
                            return;
                        const w = image.implicitWidth, h = image.implicitHeight, side = Math.min(w, h);
                        ctx.beginPath();
                        ctx.arc(width / 2, height / 2, width / 2, 0, Math.PI * 2);
                        ctx.clip();
                        ctx.drawImage(image, (w - side) / 2, (h - side) / 2, side, side, 0, 0, width, height);
                    }
                }
            }
            Rectangle {
                anchors.fill: parent
                visible: root.hasAvatar && root.showTick
                radius: width / 2
                color: root.effectiveContentColor
            }
            MaterialSymbol {
                objectName: "chipLeading"
                anchors.centerIn: parent
                iconSize: root.tokens.iconSize
                text: root.showTick ? "check" : root.iconName
                color: root.hasAvatar ? root.containerColor : root.effectiveContentColor
                Accessible.ignored: true
            }
        }
        Text {
            id: label
            objectName: "chipLabel"
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: root.leftInset + root.startSpace + (root.leading ? start.width + root.tokens.gap : 0)
            anchors.rightMargin: root.rightInset + root.endSpace + (root.hasTrailing ? end.width + root.tokens.gap : 0)
            text: root.text
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            font: root.font
            color: root.effectiveContentColor
            Behavior on color { enabled: root.interactive; Fade {} }
            Accessible.ignored: true
        }
        MaterialSymbol {
            id: end
            objectName: "chipTrailing"
            visible: root.hasTrailing
            anchors.right: parent.right
            anchors.rightMargin: root.rightInset + root.endSpace
            anchors.verticalCenter: parent.verticalCenter
            width: root.tokens.iconSize
            height: width
            iconSize: width
            text: root.trailingAction === "menu" ? "expand_more" : "close"
            color: root.effectiveContentColor
            Accessible.ignored: true
        }
    }
    T.AbstractButton {
        id: tail
        objectName: "chipAction"
        width: root.tokens.minimumTarget
        height: root.height
        x: root.mirrored ? 0 : root.width - width
        visible: root.split
        enabled: root.interactive
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        text: root.trailingText
        Accessible.name: text
        Accessible.role: Accessible.Button
        onClicked: root.trailingAction === "menu" ? root.menuRequested() : root.removeRequested()
        Keys.onPressed: event => root.handleKey(event, tail)
        onVisibleChanged: if (!visible && focus) focus = false
        onDownChanged: down ? endRipple.startAt(endRipple.width / 2, endRipple.height / 2) : endRipple.finish()
        Item {
            width: root.tokens.avatarSize
            height: width
            x: end.x - tail.x + (end.width - width) / 2
            anchors.verticalCenter: parent.verticalCenter
            StateLayer {
                anchors.fill: parent
                layerRadius: width / 2
                color: root.stateLayerColor
                hovered: tail.hovered
                focused: tail.visualFocus
                visible: !endRipple.active
            }
            RippleEffect {
                id: endRipple
                anchors.fill: parent
                enabled: root.split && root.visible
                shapeRadius: width / 2
                color: root.rippleColor
            }
            Rectangle {
                objectName: "chipActionFocus"
                anchors.fill: parent
                anchors.margins: -root.tokens.focusOffset
                visible: tail.visualFocus
                color: "transparent"
                border.color: root.focusIndicatorColor
                border.width: root.tokens.focusThickness
                radius: width / 2
            }
        }
    }
}
