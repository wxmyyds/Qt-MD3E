import QtQuick
import MD3E.Theme

// Interactive overlay that paints the active interaction state (press, hover,
// focus or selection) over its host surface. The host control owns the state
// flags; this item only renders the resulting tint and opacity.
Item {
    id: root

    property bool hovered: false
    property bool focused: false
    property bool pressed: false
    property bool selected: false
    property bool selectedEnabled: false

    property color color: Appearance.colors.colOnSurface
    property color hoverColor: root.color
    property color focusColor: root.color
    property color pressedColor: root.color
    property color selectedColor: root.color

    property real hoverOpacity: Appearance.interaction.hoverStateLayerOpacity
    property real focusOpacity: Appearance.interaction.focusStateLayerOpacity
    property real pressedOpacity: Appearance.interaction.pressedStateLayerOpacity
    property real selectedOpacity: Appearance.interaction.selectedStateLayerOpacity

    property real layerRadius: 0

    readonly property bool active: root.enabled
        && (root.pressed || root.hovered || root.focused || (root.selectedEnabled && root.selected))

    readonly property color activeColor: {
        if (!root.active)
            return root.color;
        if (root.pressed)
            return root.pressedColor;
        if (root.hovered)
            return root.hoverColor;
        if (root.focused)
            return root.focusColor;
        return root.selectedColor;
    }

    readonly property real activeOpacity: {
        if (!root.active)
            return 0;
        if (root.pressed)
            return root.pressedOpacity;
        if (root.hovered)
            return root.hoverOpacity;
        if (root.focused)
            return root.focusOpacity;
        return root.selectedOpacity;
    }

    Rectangle {
        anchors.fill: parent
        radius: root.layerRadius
        color: root.activeColor
        opacity: root.active ? root.activeOpacity : 0

        Behavior on opacity {
            NumberAnimation {
                duration: root.active
                    ? (root.focused && !root.hovered && !root.pressed
                        ? Appearance.interaction.focusStateLayerDuration
                        : Appearance.interaction.hoverStateLayerDuration)
                    : Appearance.interaction.stateLayerFadeOutDuration
                easing.type: Easing.Linear
            }
        }
    }
}
