import QtQuick
import MD3E.Theme

Item {
    id: root

    Accessible.ignored: true

    property bool hovered: false
    property bool focused: false
    property bool pressed: false
    property bool dragged: false

    property color color: Theme.colors.onSurface
    property color hoverColor: color
    property color focusColor: color
    property color pressedColor: color
    property color draggedColor: color

    property real hoverOpacity: Appearance.interaction.hoverStateLayerOpacity
    property real focusOpacity: Appearance.interaction.focusStateLayerOpacity
    property real pressedOpacity: Appearance.interaction.pressedStateLayerOpacity
    property real draggedOpacity: Appearance.interaction.draggedStateLayerOpacity
    property real layerRadius: 0
    property real leftRadius: layerRadius
    property real rightRadius: layerRadius
    property real topLeftRadius: leftRadius
    property real bottomLeftRadius: leftRadius
    property real topRightRadius: rightRadius
    property real bottomRightRadius: rightRadius

    property string _previousState: "none"
    readonly property string activeState: !enabled ? "none" : dragged ? "dragged"
        : pressed ? "pressed" : focused ? "focused" : hovered ? "hovered" : "none"
    readonly property bool active: activeState !== "none"
    readonly property color activeColor: {
        switch (activeState) {
        case "hovered": return hoverColor;
        case "focused": return focusColor;
        case "pressed": return pressedColor;
        case "dragged": return draggedColor;
        default: return color;
        }
    }
    readonly property real activeOpacity: {
        switch (activeState) {
        case "hovered": return hoverOpacity;
        case "focused": return focusOpacity;
        case "pressed": return pressedOpacity;
        case "dragged": return draggedOpacity;
        default: return 0;
        }
    }

    onActiveStateChanged: {
        if (!enabled) {
            _previousState = "none";
            return;
        }
        fade.duration = (function() {
            switch (root.activeState) {
            case "hovered": return Appearance.interaction.hoverStateLayerDuration;
            case "focused": return Appearance.interaction.focusStateLayerDuration;
            case "pressed": return Appearance.interaction.pressedStateLayerDuration;
            case "dragged": return Appearance.interaction.draggedStateLayerDuration;
            default:
                return root._previousState === "dragged"
                    ? Appearance.interaction.draggedStateLayerFadeOutDuration
                    : Appearance.interaction.stateLayerFadeOutDuration;
            }
        })();
        _previousState = activeState;
    }

    onActiveOpacityChanged: {
        if (enabled) {
            fade.to = activeOpacity;
            fade.restart();
        }
    }
    onEnabledChanged: {
        if (!enabled) {
            _previousState = "none";
            fade.stop();
            overlay.opacity = 0;
        }
    }

    Rectangle {
        id: overlay
        anchors.fill: parent
        radius: root.layerRadius
        topLeftRadius: root.topLeftRadius
        bottomLeftRadius: root.bottomLeftRadius
        topRightRadius: root.topRightRadius
        bottomRightRadius: root.bottomRightRadius
        color: root.activeColor
        opacity: 0
    }

    NumberAnimation {
        id: fade
        target: overlay
        property: "opacity"
        duration: Appearance.interaction.stateLayerFadeOutDuration
        easing.type: Easing.Linear
    }
}
