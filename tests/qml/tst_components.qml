import QtQuick
import QtTest
import MD3E.Components
import MD3E.Theme

TestCase {
    id: testCase
    name: "Components"

    function test_stateLayerDefaults() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        compare(layer.color, Theme.colors.onSurface);
        compare(layer.activeState, "none");
        verify(!layer.active);
        compare(layer.activeOpacity, 0);
        compare(layer.hoverOpacity, 0.08);
        compare(layer.focusOpacity, 0.10);
        compare(layer.pressedOpacity, 0.10);
        compare(layer.draggedOpacity, 0.16);
        layer.color = "#123456";
        compare(layer.activeColor, layer.color);
        compare(layer.hoverColor, layer.color);
        compare(layer.focusColor, layer.color);
        compare(layer.pressedColor, layer.color);
        compare(layer.draggedColor, layer.color);
    }

    function test_stateLayerCombinations() {
        const layer = createTemporaryObject(stateLayerComponent, testCase, {
            color: "#123456", hoverColor: "red", focusColor: "green", pressedColor: "blue", draggedColor: "yellow",
            hoverOpacity: 0.12, focusOpacity: 0.24, pressedOpacity: 0.36, draggedOpacity: 0.48
        });
        const states = ["none", "hovered", "focused", "pressed", "dragged"];
        const colors = [layer.color, layer.hoverColor, layer.focusColor, layer.pressedColor, layer.draggedColor];
        const opacities = [0, 0.12, 0.24, 0.36, 0.48];
        const expected = [0, 1, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4];
        for (let mask = 0; mask < expected.length; ++mask) {
            layer.hovered = !!(mask & 1);
            layer.focused = !!(mask & 2);
            layer.pressed = !!(mask & 4);
            layer.dragged = !!(mask & 8);
            for (const enabled of [false, true]) {
                layer.enabled = enabled;
                const index = enabled ? expected[mask] : 0;
                compare(layer.activeState, states[index]);
                compare(layer.active, index !== 0);
                compare(layer.activeColor, colors[index]);
                compare(layer.activeOpacity, opacities[index]);
            }
        }
    }

    function test_stateLayerDisableDuringFade() {
        const layer = createTemporaryObject(stateLayerComponent, testCase, { dragged: true });
        const rect = layer.children[0];
        tryCompare(rect, "opacity", 0.16);
        layer.dragged = false;
        layer.enabled = false;
        compare(rect.opacity, 0);
        layer.enabled = true;
        compare(rect.opacity, 0);
        layer.focused = true;
        layer.enabled = false;
        layer.hovered = true;
        wait(80);
        compare(rect.opacity, 0);
        layer.enabled = true;
        tryCompare(rect, "opacity", 0.10);
    }

    function test_stateLayerTransitions() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        compare(layer.children.length, 1);
        const rect = layer.children[0];
        compare(rect.radius, Appearance.rounding.small);
        layer.layerRadius = 28;
        compare(rect.radius, 28);
        compare(rect.opacity, 0);
        layer.hovered = true;
        tryCompare(rect, "opacity", 0.08);
        layer.focused = true;
        tryCompare(rect, "opacity", 0.10);
        layer.pressedColor = "#ff0000";
        layer.pressed = true;
        compare(rect.color, layer.pressedColor);
        layer.dragged = true;
        tryCompare(rect, "opacity", 0.16);
        layer.enabled = false;
        compare(rect.opacity, 0);
        layer.dragged = false;
        layer.pressed = false;
        layer.focused = false;
        layer.hovered = false;
        layer.enabled = true;
        compare(rect.opacity, 0);
        layer.hovered = true;
        layer.focused = true;
        tryCompare(rect, "opacity", 0.10);
        layer.focused = false;
        tryCompare(rect, "opacity", 0.08);
        layer.hovered = false;
        tryCompare(rect, "opacity", 0);
    }

    Component {
        id: stateLayerComponent
        StateLayer {
            layerRadius: Appearance.rounding.small
        }
    }
}
