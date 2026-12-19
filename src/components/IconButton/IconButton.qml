import QtQuick
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme
import MD3E.Icons

T.AbstractButton {
    id: root

    property string variant: "standard"
    property string shape: "circle"
    property string size: "medium"
    property string iconName: ""
    property string selectedIconName: ""
    property alias selected: root.checked
    property real fontSize: -1
    property real iconSize: -1
    property real iconFill: 1
    property real iconRotation: 0
    property string accessibleName: ""
    readonly property string effectiveAccessibleName: root.accessibleName.length > 0
        ? root.accessibleName : root.text
    readonly property string effectiveIconName: root.selected && root.selectedIconName.length > 0
        ? root.selectedIconName : root.iconName

    property color containerColor: root.defaultContainerColor
    property color contentColor: root.defaultContentColor
    property color stateLayerColor: root.defaultStateLayerColor
    property color rippleColor: root.defaultRippleColor

    readonly property bool isFilled: root.variant === "filled"
    readonly property bool isTonal: root.variant === "tonal"
    readonly property bool isOutlined: root.variant === "outlined"
    readonly property bool isSquare: root.shape === "square"
    readonly property QtObject sizeToken: {
        switch (root.size) {
        case "small":
            return root.smallToken;
        case "large":
            return root.largeToken;
        case "extraLarge":
            return root.extraLargeToken;
        default:
            return root.mediumToken;
        }
    }
    readonly property real effectiveFontSize: root.fontSize > 0 ? root.fontSize : root.sizeToken.fontSize
    readonly property real effectiveIconSize: root.iconSize > 0 ? root.iconSize : root.sizeToken.iconSize
    readonly property real controlRadius: root.isSquare ? root.sizeToken.squareRadius : root.height / 2
    readonly property real effectiveRadius: root.isSquare
        ? (root.down && root.size !== "small" ? root.sizeToken.squareRadius - 4 : root.controlRadius)
        : (root.down ? Appearance.rounding.small : root.controlRadius)

    readonly property color defaultNormalContainerColor: root.isFilled ? Appearance.colors.colPrimary
        : root.isTonal ? Appearance.colors.colSecondaryContainer : "transparent"
    readonly property color defaultNormalContentColor: root.isFilled ? Appearance.colors.colOnPrimary
        : root.isTonal ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnSurfaceVariant
    readonly property color defaultSelectedContentColor: root.isFilled ? Appearance.colors.colOnPrimary
        : root.isTonal ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colPrimary
    readonly property color defaultContainerColor: root.defaultNormalContainerColor
    readonly property color defaultContentColor: root.selected
        ? root.defaultSelectedContentColor : root.defaultNormalContentColor
    readonly property color defaultStateLayerColor: root.isFilled ? Appearance.colors.colOnPrimary
        : root.isTonal ? Appearance.colors.colOnSecondaryContainer : root.defaultContentColor
    readonly property color defaultRippleColor: !root.enabled ? "transparent"
        : root.isFilled ? Appearance.colors.colOnPrimary
        : root.isTonal ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colPrimary
    readonly property color effectiveContainerColor: !root.enabled
        ? ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.12)
        : root.containerColor
    readonly property color effectiveContentColor: root.enabled ? root.contentColor
        : ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.38)
    readonly property color effectiveStateLayerColor: root.enabled ? root.stateLayerColor
        : "transparent"
    readonly property color effectiveRippleColor: root.enabled ? root.rippleColor : "transparent"

    readonly property QtObject smallToken: QtObject {
        readonly property real controlSize: 32
        readonly property real iconSize: 16
        readonly property real fontSize: Typography.labelMedium.pixelSize
        readonly property real textPadding: 12
        readonly property real squareRadius: Appearance.rounding.small
    }
    readonly property QtObject mediumToken: QtObject {
        readonly property real controlSize: 40
        readonly property real iconSize: 18
        readonly property real fontSize: Typography.labelLarge.pixelSize
        readonly property real textPadding: 12
        readonly property real squareRadius: Appearance.rounding.normal
    }
    readonly property QtObject largeToken: QtObject {
        readonly property real controlSize: 56
        readonly property real iconSize: 24
        readonly property real fontSize: Typography.titleSmall.pixelSize
        readonly property real textPadding: 16
        readonly property real squareRadius: Appearance.rounding.large
    }
    readonly property QtObject extraLargeToken: QtObject {
        readonly property real controlSize: 96
        readonly property real iconSize: 32
        readonly property real fontSize: Typography.titleLarge.pixelSize
        readonly property real textPadding: 24
        readonly property real squareRadius: Appearance.rounding.extraLarge
    }

    implicitWidth: root.text !== ""
        ? Math.max(root.sizeToken.controlSize, contentHost.implicitWidth + root.sizeToken.textPadding) : root.sizeToken.controlSize
    implicitHeight: root.sizeToken.controlSize
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    checkable: true
    Accessible.name: root.effectiveAccessibleName
    Accessible.role: Accessible.Button
    Accessible.checkable: true
    Accessible.checked: root.selected


    function beginRipple() {
        if (!root.enabled)
            return;
        rippleEffect.startAt(root.pressX, root.pressY);
    }

    onDownChanged: {
        if (root.down)
            root.beginRipple();
        else
            rippleEffect.finish();
    }

    background: Rectangle {
        id: surface

        radius: root.effectiveRadius
        color: root.effectiveContainerColor
        border.width: root.isOutlined && root.enabled ? 1 : 0
        border.color: Appearance.colors.colOutline
        clip: true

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

        StateLayer {
            anchors.fill: parent
            layerRadius: surface.radius
            enabled: root.enabled
            hovered: root.hovered
            focused: root.visualFocus
            pressed: root.down
            color: root.effectiveStateLayerColor
        }

        RippleEffect {
            id: rippleEffect

            anchors.fill: parent
            enabled: root.enabled
            color: root.effectiveRippleColor
            shapeRadius: surface.radius
        }
    }

    contentItem: Item {
        id: contentHost

        implicitWidth: (root.effectiveIconName !== "" ? iconGlyph.implicitWidth : 0)
            + (root.effectiveIconName !== "" && root.text !== "" ? contentRow.spacing : 0)
            + (root.text !== "" ? contentLabel.implicitWidth : 0)
        implicitHeight: Math.max(root.effectiveIconName !== "" ? iconGlyph.implicitHeight : 0,
            root.text !== "" ? contentLabel.implicitHeight : 0)

        Row {
            id: contentRow

            anchors.centerIn: parent
            spacing: iconGlyph.visible && contentLabel.visible ? 4 : 0

            MaterialSymbol {
                id: iconGlyph
                visible: root.effectiveIconName !== ""
                text: root.effectiveIconName
                iconSize: root.effectiveIconSize
                fill: root.iconFill
                color: root.effectiveContentColor
                rotation: root.iconRotation
            }

            Text {
                id: contentLabel
                visible: root.text !== ""
                text: root.text
                color: root.effectiveContentColor
                font.family: Typography.labelLarge.family
                font.pixelSize: root.effectiveFontSize
                font.weight: Typography.labelLarge.weight
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
