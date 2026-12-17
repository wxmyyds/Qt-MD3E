import QtQuick
import QtTest
import MD3E.Components
import MD3E.Theme

TestCase {
    id: testCase
    name: "Components"

    function test_stateLayerProperties() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        verify(layer);
        compare(layer.color, Appearance.colors.colOnSurface);
        compare(layer.active, false);
        compare(layer.hovered, false);
        compare(layer.selected, false);
        compare(layer.hoverOpacity, Appearance.interaction.hoverStateLayerOpacity);
        compare(layer.pressedOpacity, Appearance.interaction.pressedStateLayerOpacity);
    }

    function test_stateLayerActiveChain() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        layer.hovered = true;
        compare(layer.active, true);
        compare(layer.activeColor, layer.hoverColor);
        compare(layer.activeOpacity, layer.hoverOpacity);

        layer.pressed = true;
        compare(layer.activeColor, layer.pressedColor);
        compare(layer.activeOpacity, layer.pressedOpacity);

        layer.pressed = false;
        layer.hovered = false;
        layer.focused = true;
        compare(layer.active, true);
        compare(layer.activeColor, layer.focusColor);
        compare(layer.activeOpacity, layer.focusOpacity);

        layer.focused = false;
        layer.selected = true;
        compare(layer.active, false);
        layer.selectedEnabled = true;
        compare(layer.active, true);
        compare(layer.activeColor, layer.selectedColor);
        compare(layer.activeOpacity, layer.selectedOpacity);
    }

    function test_stateLayerInactivePublicValues() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        layer.color = "#123456";
        compare(layer.hoverColor, "#123456");
        compare(layer.focusColor, "#123456");
        compare(layer.pressedColor, "#123456");
        compare(layer.selectedColor, "#123456");
        compare(layer.activeColor, "#123456");
        compare(layer.activeOpacity, 0);
    }

    function test_stateLayerMotionAndRadius() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        const rect = layer.children[0];
        compare(rect.radius, Appearance.rounding.small);
        compare(rect.opacity, 0);
        layer.hovered = true;
        wait(40);
        verify(rect.opacity > 0 && rect.opacity < Appearance.interaction.hoverStateLayerOpacity);
        tryCompare(rect, "opacity", Appearance.interaction.hoverStateLayerOpacity);
    }

    function test_stateLayerDisabled() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        layer.hovered = true;
        layer.enabled = false;
        compare(layer.active, false);
    }

    function test_stateLayerColorOverrides() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        layer.hovered = true;
        layer.hoverColor = "#ff0000";
        layer.focusColor = "#00ff00";
        layer.pressedColor = "#0000ff";
        layer.selectedColor = "#ffff00";
        compare(layer.activeColor, "#ff0000");
    }

    Component {
        id: stateLayerComponent
        StateLayer {
            layerRadius: Appearance.rounding.small
        }
    }
}
