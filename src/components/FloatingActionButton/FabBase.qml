import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

T.AbstractButton {
    id: root

    required text
    property string iconName
    property bool _showLabel: false
    property var _sizes: Appearance.fab.sizes
    property string size: "medium"
    property string variant: "primaryContainer"
    property real iconSize: -1
    property color containerColor: defaultContainerColor
    property color contentColor: defaultContentColor
    property color stateLayerColor: contentColor
    property color rippleColor: contentColor
    property color focusIndicatorColor: Theme.colors.secondary
    property color shadowColor: Theme.colors.shadow

    readonly property var sizeToken: Object.prototype.hasOwnProperty.call(_sizes, size)
        ? _sizes[size] : null
    readonly property bool valid: text.trim().length > 0 && !/[\r\n\u2028\u2029]/.test(text)
        && (_showLabel || iconName.trim().length > 0) && !!sizeToken
        && ["primary", "secondary", "tertiary", "primaryContainer", "secondaryContainer", "tertiaryContainer"]
            .includes(variant)
    readonly property real effectiveIconSize: sizeToken ? (iconSize > 0 ? iconSize : sizeToken.icon) : 0
    readonly property real effectiveRadius: sizeToken ? sizeToken.radius : 0
    readonly property real fabElevation: !enabled ? 0 : down ? Appearance.fab.pressedElevation
        : hovered ? Appearance.fab.hoveredElevation
        : visualFocus ? Appearance.fab.focusedElevation : Appearance.fab.restingElevation
    readonly property color defaultContainerColor: {
        if (variant === "primary") return Theme.colors.primary;
        if (variant === "secondary") return Theme.colors.secondary;
        if (variant === "tertiary") return Theme.colors.tertiary;
        if (variant === "secondaryContainer") return Theme.colors.secondaryContainer;
        if (variant === "tertiaryContainer") return Theme.colors.tertiaryContainer;
        return Theme.colors.primaryContainer;
    }
    readonly property color defaultContentColor: {
        if (variant === "primary") return Theme.colors.onPrimary;
        if (variant === "secondary") return Theme.colors.onSecondary;
        if (variant === "tertiary") return Theme.colors.onTertiary;
        if (variant === "secondaryContainer") return Theme.colors.onSecondaryContainer;
        if (variant === "tertiaryContainer") return Theme.colors.onTertiaryContainer;
        return Theme.colors.onPrimaryContainer;
    }
    readonly property color effectiveContainerColor: enabled ? containerColor
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.fab.disabledContainerOpacity)
    readonly property color effectiveContentColor: enabled ? contentColor
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.fab.disabledContentOpacity)

    visible: valid
    checkable: false
    implicitHeight: Math.max(Appearance.fab.minimumTarget, sizeToken ? sizeToken.height : 0)
    implicitWidth: implicitHeight
    width: implicitWidth
    height: implicitHeight
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: text
    Accessible.role: Accessible.Button
    Accessible.checkable: false
    Keys.forwardTo: [surface]

    Tooltip {
        objectName: "fabTooltip"
        target: root._showLabel ? null : root
        text: root.text
        placement: "below"
        gap: Appearance.tooltip.gap + surface.focusOutset
    }

    QtObject {
        id: elevationMotion
        property real value: root.fabElevation
        Behavior on value {
            NumberAnimation {
                duration: Appearance.animation.expressiveFastSpatial.duration
                easing.type: Appearance.animation.expressiveFastSpatial.type
                easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
            }
        }
    }

    background: ButtonSurface {
        id: surface
        objectName: "fabSurface"
        control: root
        valid: root.valid
        tokens: Appearance.fab
        focusIndicatorColor: root.focusIndicatorColor
        stateLayerColor: root.stateLayerColor
        rippleColor: root.rippleColor
        radius: root.effectiveRadius
        color: root.effectiveContainerColor

        Canvas {
            id: shadow
            objectName: "fabShadow"
            anchors.fill: parent
            anchors.margins: -Appearance.fab.shadowBlur
            z: -1
            readonly property real elevation: elevationMotion.value
            readonly property real corner: Math.min(surface.radius, surface.width / 2, surface.height / 2)
            readonly property color tint: root.shadowColor
            onElevationChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onCornerChanged: requestPaint()
            onTintChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                ctx.clearRect(0, 0, width, height);
                if (elevation <= 0 || surface.width <= 0 || surface.height <= 0)
                    return;
                ctx.beginPath();
                ctx.roundedRect(Appearance.fab.shadowBlur,
                                Appearance.fab.shadowBlur,
                                surface.width,
                                surface.height,
                                corner,
                                corner);
                ctx.shadowColor = tint;
                ctx.shadowOffsetY = Appearance.fab.shadowOffsetY * elevation / Appearance.fab.restingElevation;
                ctx.shadowBlur = Appearance.fab.shadowBlur * elevation / Appearance.fab.restingElevation;
                ctx.globalAlpha = 0.22;
                ctx.fill();
            }
        }
    }

    Behavior on containerColor {
        ColorAnimation {
            duration: Appearance.animation.expressiveEffects.duration
            easing.type: Appearance.animation.expressiveEffects.type
            easing.bezierCurve: Appearance.animation.expressiveEffects.bezierCurve
        }
    }
}
