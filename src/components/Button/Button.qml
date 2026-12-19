import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme
import MD3E.Icons

// MD3E button. A single implementation covers text buttons and icon buttons
// through variant, contentMode and shape, composed from the shared StateLayer
// and RippleEffect building blocks.
T.Button {
    id: root

    property string variant: "filled"
    property string shape: "circle"
    property string size: "medium"
    property string contentMode: "text"
    property string iconName: ""
    property string selectedIconName: ""
    property alias selected: root.checked
    property real fontSize: -1
    property real iconSize: -1
    property real iconFill: 1
    property real iconRotation: 0

    property color containerColor: root.defaultContainerColor
    property color contentColor: root.defaultContentColor
    property color stateLayerColor: root.defaultStateLayerColor
    property color rippleColor: root.defaultRippleColor
    property color outlineColor: root.defaultOutlineColor

    readonly property bool isFilled: root.variant === "filled"
    readonly property bool isTonal: root.variant === "tonal"
    readonly property bool isOutlined: root.variant === "outlined"
    readonly property bool isStandard: root.variant === "standard"
    readonly property bool isText: root.variant === "text"
    readonly property bool effectiveIconOnly: root.contentMode === "iconOnly" && !root.isText
    readonly property bool showIcon: !root.isText
        && (root.contentMode === "iconOnly" || root.contentMode === "iconText")
    readonly property bool showLabel: !root.effectiveIconOnly && root.text !== ""
    readonly property string effectiveIconName: root.selected && root.selectedIconName !== ""
        ? root.selectedIconName : root.iconName
    readonly property bool isSquare: root.shape === "square"

    readonly property QtObject sizeToken: root.size === "small" ? root.smallToken
        : root.size === "large" ? root.largeToken
        : root.size === "extraLarge" ? root.extraLargeToken
        : root.mediumToken

    readonly property real effectiveFontSize: root.fontSize > 0 ? root.fontSize : root.sizeToken.fontPixelSize
    readonly property real effectiveIconSize: root.iconSize > 0 ? root.iconSize : root.sizeToken.iconSize
    readonly property real contentPadding: root.sizeToken.horizontalPadding
    readonly property real contentSpacing: root.sizeToken.spacing
    readonly property real controlRadius: root.isSquare ? root.sizeToken.squareRadius : root.height / 2
    readonly property real effectiveRadius: root.effectiveIconOnly
        ? (root.isSquare
           ? (root.down && root.size !== "small" ? root.sizeToken.squareRadius - 4 : root.sizeToken.squareRadius)
           : (root.down ? Appearance.rounding.small : root.height / 2))
        : (root.down ? Appearance.rounding.small : root.height / 2)

    readonly property color defaultContainerColor: root.isFilled ? Appearance.colors.colPrimary
        : root.isTonal ? Appearance.colors.colSecondaryContainer : "transparent"
    readonly property color defaultContentColor: root.isFilled ? Appearance.colors.colOnPrimary
        : root.isTonal ? Appearance.colors.colOnSecondaryContainer
        : (root.isOutlined || root.isStandard) && root.effectiveIconOnly
            ? (root.selected ? Appearance.colors.colPrimary : Appearance.colors.colOnSurfaceVariant)
            : Appearance.colors.colPrimary
    readonly property color defaultStateLayerColor: root.isFilled ? Appearance.colors.colOnPrimary
        : root.isTonal ? Appearance.colors.colOnSecondaryContainer
        : (root.isOutlined || root.isStandard) && root.effectiveIconOnly
            ? root.defaultContentColor
            : Appearance.colors.colPrimary
    readonly property color defaultRippleColor: root.isFilled ? Appearance.colors.colOnPrimary
        : root.isTonal ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colPrimary
    readonly property color defaultOutlineColor: Appearance.colors.colOutline

    readonly property color effectiveContainerColor: root.enabled ? root.containerColor
        : (root.isText || root.isOutlined || root.isStandard ? "transparent"
           : ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.12))
    readonly property color effectiveContentColor: root.enabled ? root.contentColor
        : ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.38)
    readonly property color effectiveOutlineColor: root.enabled ? root.outlineColor
        : ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.12)
    readonly property color effectiveRippleColor: root.enabled ? root.rippleColor : "transparent"

    readonly property QtObject smallToken: QtObject {
        readonly property real height: 32
        readonly property real iconSize: 16
        readonly property real horizontalPadding: 16
        readonly property real spacing: 8
        readonly property real squareRadius: Appearance.rounding.small
        readonly property QtObject font: Typography.labelLarge
        readonly property real fontPixelSize: Typography.labelLarge.pixelSize
    }
    readonly property QtObject mediumToken: QtObject {
        readonly property real height: 40
        readonly property real iconSize: 18
        readonly property real horizontalPadding: 24
        readonly property real spacing: 8
        readonly property real squareRadius: Appearance.rounding.normal
        readonly property QtObject font: Typography.labelLarge
        readonly property real fontPixelSize: Typography.labelLarge.pixelSize
    }
    readonly property QtObject largeToken: QtObject {
        readonly property real height: 56
        readonly property real iconSize: 24
        readonly property real horizontalPadding: 32
        readonly property real spacing: 8
        readonly property real squareRadius: Appearance.rounding.large
        readonly property QtObject font: Typography.titleSmall
        readonly property real fontPixelSize: Typography.titleSmall.pixelSize
    }
    readonly property QtObject extraLargeToken: QtObject {
        readonly property real height: 96
        readonly property real iconSize: 32
        readonly property real horizontalPadding: 40
        readonly property real spacing: 12
        readonly property real squareRadius: Appearance.rounding.extraLarge
        readonly property QtObject font: Typography.titleLarge
        readonly property real fontPixelSize: Typography.titleLarge.pixelSize
    }

    implicitHeight: root.sizeToken.height
    implicitWidth: root.effectiveIconOnly
        ? root.sizeToken.height
        : Math.max(64, contentHost.implicitWidth + root.contentPadding * 2)
    padding: 0
    leftPadding: root.effectiveIconOnly ? 0 : root.contentPadding
    rightPadding: root.effectiveIconOnly ? 0 : root.contentPadding
    topPadding: 0
    bottomPadding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    checkable: root.effectiveIconOnly
    Accessible.name: root.text
    Accessible.role: Accessible.Button
    Accessible.checkable: root.effectiveIconOnly
    Accessible.checked: root.selected

    function beginRipple() {
        if (root.enabled)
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
        border.width: root.isOutlined ? 1 : 0
        border.color: root.effectiveOutlineColor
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
            color: root.stateLayerColor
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

        implicitWidth: contentRow.implicitWidth
        implicitHeight: contentRow.implicitHeight

        RowLayout {
            id: contentRow

            anchors.centerIn: parent
            spacing: root.showIcon && root.showLabel ? root.contentSpacing : 0

            MaterialSymbol {
                visible: root.showIcon
                Layout.alignment: Qt.AlignVCenter
                text: root.effectiveIconName
                iconSize: root.effectiveIconSize
                fill: root.iconFill
                color: root.effectiveContentColor
                rotation: root.iconRotation
            }

            Text {
                visible: root.showLabel
                Layout.alignment: Qt.AlignVCenter
                text: root.text
                color: root.effectiveContentColor
                font.family: root.sizeToken.font.family
                font.pixelSize: root.effectiveFontSize
                font.weight: root.sizeToken.font.weight
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
