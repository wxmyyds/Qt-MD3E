import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

FocusScope {
    id: root

    default property alias content: body.contentItem
    property string variant: "filled"
    property bool clickable: false
    property bool dragged: false
    property alias padding: body.padding
    property real radius: Appearance.card.radius
    property real outlineWidth: Appearance.card.outlineWidth
    property color containerColor: elevated ? Theme.colors.surfaceContainerLow
        : outlined ? Theme.colors.surface : Theme.colors.surfaceContainerHighest
    property color contentColor: Theme.colors.onSurface
    property color outlineColor: visualFocus ? Theme.colors.onSurface : Theme.colors.outlineVariant
    property color stateLayerColor: Theme.colors.onSurface
    property color rippleColor: stateLayerColor
    property color focusIndicatorColor: Theme.colors.secondary
    property color shadowColor: Theme.colors.shadow
    property color disabledContainerColor: elevated || outlined ? Theme.colors.surface
        : ColorScheme.mix(containerColor, Theme.colors.surface, Appearance.card.disabledContainerOpacity)
    property color disabledOutlineColor: ColorScheme.applyAlpha(Theme.colors.outline, Appearance.card.disabledOutlineOpacity)

    readonly property bool elevated: variant === "elevated"
    readonly property bool outlined: variant === "outlined"
    readonly property bool valid: (variant === "filled" || elevated || outlined)
        && (!clickable || Accessible.name.trim().length > 0)
    readonly property bool hovered: action.enabled && action.hovered
    readonly property bool pressed: action.enabled && action.down
    readonly property bool visualFocus: action.enabled && action.visualFocus
    readonly property real elevation: {
        if (enabled && dragged)
            return elevated ? Appearance.card.draggedElevation : Appearance.card.flatDraggedElevation;
        if (hovered && !pressed && !visualFocus)
            return elevated ? Appearance.card.hoveredElevation : Appearance.card.flatHoveredElevation;
        return elevated ? Appearance.card.restingElevation : 0;
    }
    signal clicked()

    visible: valid
    implicitWidth: Math.max(body.implicitContentWidth + 2 * padding, clickable ? Appearance.card.minimumTarget : 0)
    implicitHeight: Math.max(body.implicitContentHeight + 2 * padding, clickable ? Appearance.card.minimumTarget : 0)
    Layout.minimumWidth: clickable ? Appearance.card.minimumTarget : 0
    Layout.minimumHeight: clickable ? Appearance.card.minimumTarget : 0
    Accessible.ignored: true

    Rectangle {
        id: surface
        objectName: "cardSurface"
        anchors.fill: parent
        radius: Math.max(0, Math.min(root.radius, width / 2, height / 2))
        color: root.enabled ? root.containerColor : root.disabledContainerColor
        border.width: root.outlined ? root.outlineWidth : 0
        border.color: root.enabled ? root.outlineColor : root.disabledOutlineColor

        SurfaceShadow {
            objectName: "cardShadow"
            targetElevation: root.elevation
            leftCorner: surface.radius
            tint: root.shadowColor
        }
    }

    // Keep the content and primary action separate: only one can receive input.
    T.Control {
        id: body
        anchors.fill: parent
        padding: Appearance.card.padding
        focusPolicy: Qt.NoFocus
        enabled: !root.clickable && !root.dragged
        opacity: root.enabled ? 1 : Appearance.card.disabledContentOpacity
        Accessible.ignored: true
    }

    T.Button {
        id: action
        objectName: "cardAction"
        anchors.fill: parent
        visible: root.clickable && root.valid
        enabled: visible && !root.dragged
        focusPolicy: Qt.StrongFocus
        hoverEnabled: true
        Accessible.name: root.Accessible.name
        Accessible.role: Accessible.Button
        Accessible.ignored: !visible
        onClicked: root.clicked()
        onDownChanged: {
            if (down)
                ripple.startAt(pressX, pressY);
            else
                ripple.finish();
        }
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                event.accepted = true;
                if (!event.isAutoRepeat)
                    action.click();
            }
        }
    }

    StateLayer {
        objectName: "cardState"
        anchors.fill: parent
        layerRadius: surface.radius
        visible: !ripple.active && root.enabled
        hovered: root.hovered
        focused: root.visualFocus
        dragged: root.dragged
        color: root.stateLayerColor
    }
    RippleEffect {
        id: ripple
        objectName: "cardRipple"
        anchors.fill: parent
        enabled: action.enabled
        color: root.rippleColor
        shapeRadius: surface.radius
    }
    Rectangle {
        objectName: "cardFocus"
        visible: root.visualFocus
        anchors.fill: parent
        anchors.margins: -Appearance.card.focusOffset - border.width
        radius: surface.radius - anchors.margins
        color: "transparent"
        border.width: Appearance.card.focusThickness
        border.color: root.focusIndicatorColor
        Accessible.ignored: true
    }
}
