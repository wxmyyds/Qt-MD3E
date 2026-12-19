import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme
import MD3E.Icons

T.Button {
    id: root

    required text
    property string variant: "filled"
    property string size: "small"
    property string shape: "round"
    property string iconName: ""
    property real fontSize: -1
    property real iconSize: -1
    property color containerColor: defaultContainerColor
    property color contentColor: defaultContentColor
    property color stateLayerColor: contentColor
    property color rippleColor: contentColor
    property color outlineColor: Theme.colors.outlineVariant
    property color focusIndicatorColor: Theme.colors.secondary
    property color shadowColor: Theme.colors.shadow

    readonly property var sizeToken: Object.prototype.hasOwnProperty.call(Appearance.button.sizes, size)
        ? Appearance.button.sizes[size] : null
    readonly property bool isElevated: variant === "elevated"
    readonly property bool isFilled: variant === "filled"
    readonly property bool isTonal: variant === "tonal"
    readonly property bool isOutlined: variant === "outlined"
    readonly property bool isText: variant === "text"
    readonly property bool selected: checkable && checked
    readonly property bool valid: text.trim().length > 0 && !/[\r\n\u2028\u2029]/.test(text) && !(isText && checkable)
        && (isElevated || isFilled || isTonal || isOutlined || isText)
        && (shape === "round" || shape === "square") && !!sizeToken
    readonly property bool showIcon: valid && iconName.length > 0
    readonly property real effectiveFontSize: !sizeToken ? 0 : fontSize > 0 ? fontSize : sizeToken.font.pixelSize
    readonly property real effectiveIconSize: !sizeToken ? 0 : iconSize > 0 ? iconSize : sizeToken.icon
    readonly property real contentPadding: sizeToken ? sizeToken.padding : 0
    readonly property real contentSpacing: sizeToken ? sizeToken.gap : 0
    readonly property real containerHeight: sizeToken ? Math.max(sizeToken.height, contentItem.implicitHeight) : 0
    readonly property real effectiveRadius: !sizeToken ? 0 : enabled && down ? sizeToken.pressed
        : (shape === "square") !== selected ? sizeToken.square : surface.height / 2
    readonly property bool hasOutline: isOutlined && !selected
    readonly property color defaultContainerColor: {
        if (isElevated)
            return selected ? Theme.colors.primary : Theme.colors.surfaceContainerLow;
        if (isFilled)
            return checkable && !selected ? Theme.colors.surfaceContainer : Theme.colors.primary;
        if (isTonal)
            return selected ? Theme.colors.secondary : Theme.colors.secondaryContainer;
        return isOutlined && selected ? Theme.colors.inverseSurface : "transparent";
    }
    readonly property color defaultContentColor: {
        if (isText || (isElevated && !selected))
            return Theme.colors.primary;
        if (isTonal)
            return selected ? Theme.colors.onSecondary : Theme.colors.onSecondaryContainer;
        if (isOutlined && selected)
            return Theme.colors.inverseOnSurface;
        if (isOutlined || (isFilled && checkable && !selected))
            return Theme.colors.onSurfaceVariant;
        return Theme.colors.onPrimary;
    }
    readonly property color effectiveContainerColor: enabled ? containerColor
        : hasOutline ? "transparent"
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.disabledContainerOpacity)
    readonly property color effectiveContentColor: enabled ? contentColor
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.disabledContentOpacity)
    readonly property color effectiveOutlineColor: enabled ? outlineColor : Theme.colors.outlineVariant

    visible: valid
    implicitHeight: Math.max(Appearance.button.minimumTarget, containerHeight)
    implicitWidth: Math.max(Appearance.button.minimumTarget, contentItem.implicitWidth + leftPadding + rightPadding)
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    padding: 0
    leftPadding: contentPadding
    rightPadding: contentPadding
    topInset: Math.max(0, (height - containerHeight) / 2)
    bottomInset: topInset
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: text
    Accessible.role: Accessible.Button
    Accessible.checkable: checkable
    Accessible.checked: selected

    Keys.onPressed: event => {
        if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter)
            return;
        event.accepted = true;
        if (!event.isAutoRepeat && root.enabled && root.valid)
            root.click();
    }
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            event.accepted = true;
    }
    onDownChanged: {
        if (down && enabled && valid) {
            const y = Math.max(0, Math.min(pressY - surface.y, surface.height));
            ripple.startAt(pressX, y);
        } else {
            ripple.finish();
        }
    }

    background: Rectangle {
        id: surface
        radius: root.effectiveRadius
        color: root.effectiveContainerColor
        border.width: root.hasOutline && root.sizeToken ? root.sizeToken.outline : 0
        border.color: root.effectiveOutlineColor

        Behavior on radius {
            NumberAnimation {
                duration: Appearance.animation.expressiveFastSpatial.duration
                easing.type: Appearance.animation.expressiveFastSpatial.type
                easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: Appearance.animation.expressiveEffects.duration
                easing.type: Appearance.animation.expressiveEffects.type
                easing.bezierCurve: Appearance.animation.expressiveEffects.bezierCurve
            }
        }

        Canvas {
            objectName: "buttonShadow"
            visible: root.enabled && root.isElevated
            anchors.fill: parent
            anchors.margins: -5
            z: -1
            readonly property real corner: Math.min(surface.radius, surface.height / 2, surface.width / 2)
            readonly property color tint: root.shadowColor
            onVisibleChanged: if (visible) requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onCornerChanged: requestPaint()
            onTintChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                ctx.clearRect(0, 0, width, height);
                ctx.beginPath();
                ctx.roundedRect(5, 5, surface.width, surface.height, corner, corner);
                ctx.shadowColor = tint;
                ctx.shadowOffsetY = 1;
                ctx.shadowBlur = 3;
                ctx.globalAlpha = 0.15;
                ctx.fill();
                ctx.shadowBlur = 2;
                ctx.globalAlpha = 0.30;
                ctx.fill();
            }
        }

        Rectangle {
            objectName: "buttonFocus"
            visible: root.enabled && root.visualFocus
            anchors.fill: parent
            anchors.margins: -Appearance.button.focusOffset - border.width
            color: "transparent"
            radius: surface.radius - anchors.margins
            border.width: Appearance.button.focusThickness
            border.color: root.focusIndicatorColor
        }

        StateLayer {
            objectName: "buttonState"
            anchors.fill: parent
            layerRadius: surface.radius
            visible: !ripple.active && root.enabled
            hovered: root.hovered && !root.visualFocus
            focused: root.visualFocus
            color: root.stateLayerColor
        }

        RippleEffect {
            id: ripple
            objectName: "buttonRipple"
            anchors.fill: parent
            enabled: root.enabled && root.valid
            color: root.rippleColor
            shapeRadius: surface.radius
        }
    }

    contentItem: Item {
        implicitWidth: label.implicitWidth + (root.showIcon ? root.effectiveIconSize + root.contentSpacing : 0)
        implicitHeight: Math.max(label.implicitHeight, root.showIcon ? root.effectiveIconSize : 0)

        RowLayout {
            anchors.centerIn: parent
            spacing: root.contentSpacing

            MaterialSymbol {
                objectName: "buttonIcon"
                visible: root.showIcon
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: root.effectiveIconSize
                text: root.showIcon ? root.iconName : ""
                iconSize: root.effectiveIconSize
                fill: root.checkable && !root.checked ? 0 : 1
                color: root.effectiveContentColor
                Accessible.ignored: true
            }

            Text {
                id: label
                objectName: "buttonLabel"
                Layout.alignment: Qt.AlignVCenter
                text: root.text
                textFormat: Text.PlainText
                wrapMode: Text.NoWrap
                color: root.effectiveContentColor
                font.family: root.sizeToken ? root.sizeToken.font.family : ""
                font.pixelSize: Math.max(1, root.effectiveFontSize)
                font.weight: root.sizeToken ? root.sizeToken.font.weight : Font.Normal
                font.letterSpacing: root.sizeToken ? root.sizeToken.font.letterSpacing : 0
                Accessible.ignored: true
            }
        }
    }
}
