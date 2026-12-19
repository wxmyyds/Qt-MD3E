import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme
import MD3E.Icons

T.AbstractButton {
    id: root

    required text
    required property string iconName
    property string selectedIconName: ""
    property string variant: "filled"
    property string shape: "round"
    property string size: "small"
    property string widthMode: "default"
    property real iconSize: -1
    property real iconFill: checkable && !checked ? 0 : 1
    property real iconRotation: 0
    property color containerColor: defaultContainerColor
    property color contentColor: defaultContentColor
    property color stateLayerColor: contentColor
    property color rippleColor: contentColor
    property color outlineColor: Theme.colors.outlineVariant
    property color focusIndicatorColor: Theme.colors.secondary

    readonly property bool selected: checkable && checked
    readonly property string effectiveIconName: selected && selectedIconName.length > 0 ? selectedIconName : iconName
    readonly property bool isFilled: variant === "filled"
    readonly property bool isTonal: variant === "tonal"
    readonly property bool isOutlined: variant === "outlined"
    readonly property bool isStandard: variant === "standard"
    readonly property bool hasOutline: isOutlined && !selected
    readonly property var sizeToken: Object.prototype.hasOwnProperty.call(Appearance.iconButton.sizes, size)
        ? Appearance.iconButton.sizes[size] : null
    readonly property real containerWidth: sizeToken && Object.prototype.hasOwnProperty.call(sizeToken.widths, widthMode)
        ? sizeToken.widths[widthMode] : 0
    readonly property real containerHeight: sizeToken ? sizeToken.height : 0
    readonly property bool valid: text.trim().length > 0 && iconName.trim().length > 0 && effectiveIconName.trim().length > 0
        && (isFilled || isTonal || isOutlined || isStandard) && (shape === "round" || shape === "square")
        && containerWidth > 0 && containerHeight > 0
    readonly property real effectiveIconSize: !sizeToken ? 0 : iconSize > 0 ? iconSize : sizeToken.icon
    readonly property real effectiveRadius: !sizeToken ? 0 : enabled && down ? sizeToken.pressed
        : (shape === "square") !== selected ? sizeToken.square : Math.min(surface.width, surface.height) / 2
    readonly property color defaultContainerColor: {
        if (isFilled)
            return checkable && !selected ? Theme.colors.surfaceContainer : Theme.colors.primary;
        if (isTonal)
            return selected ? Theme.colors.secondary : Theme.colors.secondaryContainer;
        return isOutlined && selected ? Theme.colors.inverseSurface : "transparent";
    }
    readonly property color defaultContentColor: {
        if (isFilled && (!checkable || selected))
            return Theme.colors.onPrimary;
        if (isTonal)
            return selected ? Theme.colors.onSecondary : Theme.colors.onSecondaryContainer;
        if (isOutlined && selected)
            return Theme.colors.inverseOnSurface;
        return isStandard && selected ? Theme.colors.primary : Theme.colors.onSurfaceVariant;
    }
    readonly property color effectiveContainerColor: enabled ? containerColor
        : isStandard || hasOutline ? "transparent"
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContainerOpacity)
    readonly property color effectiveContentColor: enabled ? contentColor
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity)

    visible: valid
    implicitWidth: Math.max(Appearance.iconButton.minimumTarget, containerWidth)
    implicitHeight: Math.max(Appearance.iconButton.minimumTarget, containerHeight)
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    padding: 0
    leftInset: Math.max(0, (width - containerWidth) / 2)
    rightInset: leftInset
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
            const x = Math.max(0, Math.min(pressX - surface.x, surface.width));
            const y = Math.max(0, Math.min(pressY - surface.y, surface.height));
            ripple.startAt(x, y);
        } else {
            ripple.finish();
        }
    }

    background: Rectangle {
        id: surface
        radius: root.effectiveRadius
        color: root.effectiveContainerColor
        border.width: root.hasOutline && root.sizeToken ? root.sizeToken.outline : 0
        border.color: root.enabled ? root.outlineColor : Theme.colors.outlineVariant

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

        Rectangle {
            objectName: "iconButtonFocus"
            visible: root.enabled && root.visualFocus
            anchors.fill: parent
            anchors.margins: -Appearance.iconButton.focusOffset - border.width
            color: "transparent"
            radius: surface.radius - anchors.margins
            border.width: Appearance.iconButton.focusThickness
            border.color: root.focusIndicatorColor
        }

        StateLayer {
            objectName: "iconButtonState"
            anchors.fill: parent
            layerRadius: surface.radius
            visible: !ripple.active && root.enabled
            hovered: root.hovered && !root.visualFocus
            focused: root.visualFocus
            color: root.stateLayerColor
        }

        RippleEffect {
            id: ripple
            objectName: "iconButtonRipple"
            anchors.fill: parent
            enabled: root.enabled && root.valid
            color: root.rippleColor
            shapeRadius: surface.radius
        }
    }

    contentItem: MaterialSymbol {
        text: root.effectiveIconName
        textFormat: Text.PlainText
        iconSize: root.effectiveIconSize
        fill: root.iconFill
        rotation: root.iconRotation
        color: root.effectiveContentColor
        Accessible.ignored: true
    }
}
