import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme
import MD3E.Icons

// MD3E button. A single implementation provides the filled, tonal, outlined
// and text variants across four sizes, composed from the shared StateLayer and
// RippleEffect building blocks.
T.Button {
    id: root

    property string variant: "filled"
    property string size: "medium"
    property string contentMode: "text"
    property string iconName: ""
    property real fontSize: -1
    property real iconSize: -1

    property color containerColor: root.defaultContainerColor
    property color contentColor: root.defaultContentColor
    property color stateLayerColor: root.defaultStateLayerColor
    property color rippleColor: root.defaultRippleColor
    property color outlineColor: root.defaultOutlineColor

    readonly property bool isFilled: root.variant === "filled"
    readonly property bool isTonal: root.variant === "tonal"
    readonly property bool isOutlined: root.variant === "outlined"
    readonly property bool isText: root.variant === "text"
    readonly property bool isIconOnly: root.contentMode === "iconOnly" && !root.isText
    readonly property bool showIcon: !root.isText && (root.contentMode === "iconText" || root.contentMode === "iconOnly")
    readonly property bool showLabel: !root.isIconOnly && root.text !== ""

    readonly property QtObject sizeToken: root.size === "small" ? root.smallToken
        : root.size === "large" ? root.largeToken
        : root.size === "extraLarge" ? root.extraLargeToken
        : root.mediumToken

    readonly property real effectiveFontSize: root.fontSize > 0 ? root.fontSize : root.sizeToken.fontPixelSize
    readonly property real effectiveIconSize: root.iconSize > 0 ? root.iconSize : root.sizeToken.iconSize
    readonly property real contentPadding: root.sizeToken.horizontalPadding
    readonly property real contentSpacing: root.sizeToken.spacing
    readonly property real effectiveRadius: root.down ? Appearance.rounding.small : root.height / 2

    readonly property color defaultContainerColor: root.isFilled ? Appearance.colors.colPrimary
        : root.isTonal ? Appearance.colors.colSecondaryContainer : "transparent"
    readonly property color defaultContentColor: root.isFilled ? Appearance.colors.colOnPrimary
        : root.isTonal ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colPrimary
    readonly property color defaultStateLayerColor: root.isFilled ? Appearance.colors.colOnPrimary
        : root.isTonal ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colPrimary
    readonly property color defaultRippleColor: root.isFilled ? Appearance.colors.colOnPrimary
        : root.isTonal ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colPrimary
    readonly property color defaultOutlineColor: Appearance.colors.colOutline

    readonly property color effectiveContainerColor: root.enabled ? root.containerColor
        : (root.isText || root.isOutlined ? "transparent"
           : ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.12))
    readonly property color effectiveContentColor: root.enabled ? root.contentColor
        : ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.38)
    readonly property color effectiveOutlineColor: root.enabled ? root.outlineColor
        : ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.12)

    readonly property QtObject smallToken: QtObject {
        readonly property real height: 32
        readonly property real iconSize: 16
        readonly property real horizontalPadding: 16
        readonly property real spacing: 8
        readonly property QtObject font: Typography.labelLarge
        readonly property real fontPixelSize: Typography.labelLarge.pixelSize
    }
    readonly property QtObject mediumToken: QtObject {
        readonly property real height: 40
        readonly property real iconSize: 18
        readonly property real horizontalPadding: 24
        readonly property real spacing: 8
        readonly property QtObject font: Typography.labelLarge
        readonly property real fontPixelSize: Typography.labelLarge.pixelSize
    }
    readonly property QtObject largeToken: QtObject {
        readonly property real height: 56
        readonly property real iconSize: 24
        readonly property real horizontalPadding: 32
        readonly property real spacing: 8
        readonly property QtObject font: Typography.titleSmall
        readonly property real fontPixelSize: Typography.titleSmall.pixelSize
    }
    readonly property QtObject extraLargeToken: QtObject {
        readonly property real height: 96
        readonly property real iconSize: 32
        readonly property real horizontalPadding: 40
        readonly property real spacing: 12
        readonly property QtObject font: Typography.titleLarge
        readonly property real fontPixelSize: Typography.titleLarge.pixelSize
    }

    implicitHeight: root.sizeToken.height
    implicitWidth: Math.max(64, contentHost.implicitWidth + root.contentPadding * 2)
    padding: 0
    leftPadding: root.contentPadding
    rightPadding: root.contentPadding
    topPadding: 0
    bottomPadding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: root.text
    Accessible.role: Accessible.Button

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
            color: root.rippleColor
            shapeRadius: surface.radius
        }
    }

    contentItem: Item {
        id: contentHost

        readonly property real iconWidth: root.showIcon ? iconSymbol.implicitWidth : 0
        readonly property real labelWidth: root.showLabel ? labelText.implicitWidth : 0
        readonly property real iconHeight: root.showIcon ? iconSymbol.implicitHeight : 0
        readonly property real labelHeight: root.showLabel ? labelText.implicitHeight : 0
        readonly property real gap: root.showIcon && root.showLabel ? root.contentSpacing : 0

        implicitWidth: iconWidth + labelWidth + gap
        implicitHeight: Math.max(iconHeight, labelHeight)

        RowLayout {
            id: contentRow

            width: contentHost.implicitWidth
            height: contentHost.implicitHeight
            anchors.centerIn: parent
            spacing: contentHost.gap

            MaterialSymbol {
                id: iconSymbol
                visible: root.showIcon
                Layout.alignment: Qt.AlignVCenter
                text: root.showIcon ? root.iconName : ""
                iconSize: root.effectiveIconSize
                color: root.effectiveContentColor
            }

            Text {
                id: labelText
                visible: root.showLabel
                Layout.alignment: Qt.AlignVCenter
                text: root.showLabel ? root.text : ""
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
