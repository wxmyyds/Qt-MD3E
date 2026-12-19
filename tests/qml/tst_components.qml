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

    function test_rippleLifecycle() {
        const ripple = createTemporaryObject(rippleComponent, testCase);
        verify(ripple);
        compare(ripple.active, false);
        compare(ripple.effectOpacity, Appearance.interaction.rippleOpacity);
        compare(ripple.fadeInDuration, Appearance.interaction.rippleFadeInDuration);
        compare(ripple.expandDuration, Appearance.interaction.rippleExpandDuration);
        compare(ripple.fadeOutDuration, Appearance.interaction.rippleFadeOutDuration);
        compare(ripple.startRadiusFactor, Appearance.interaction.rippleStartRadiusFactor);
        ripple.startAt(30, 20);
        verify(ripple.active);
        compare(ripple.centerX, 30);
        compare(ripple.centerY, 20);
        compare(ripple.radius, Math.max(ripple.width, ripple.height)
            * Appearance.interaction.rippleStartRadiusFactor);
        verify(ripple.targetDiameter > Math.hypot(ripple.width, ripple.height));
        ripple.finish();
        wait(ripple.expandDuration + ripple.fadeOutDuration + 150);
        compare(ripple.active, false);
    }

    function test_rippleExpandsMovesToCenterAndHoldsUntilRelease() {
        const ripple = createTemporaryObject(rippleComponent, testCase);
        ripple.startAt(10, 10);
        tryVerify(function() { return ripple.progress >= 1; }, 500);
        compare(ripple.alpha, 1);
        compare(ripple.centerX, ripple.width / 2);
        compare(ripple.centerY, ripple.height / 2);
        verify(ripple.radius > ripple.width / 2);
        wait(150);
        verify(ripple.active);
        ripple.finish();
        wait(ripple.fadeOutDuration + 120);
        compare(ripple.active, false);
    }

    function test_rippleFinishBeforeExpandFadesAfterExpand() {
        const ripple = createTemporaryObject(rippleComponent, testCase);
        ripple.startAt(10, 10);
        ripple.finish();
        wait(ripple.expandDuration + 40);
        verify(ripple.active);
        wait(ripple.fadeOutDuration + 120);
        compare(ripple.active, false);
    }

    function test_rippleDisabled() {
        const ripple = createTemporaryObject(rippleComponent, testCase);
        ripple.enabled = false;
        ripple.startAt(10, 10);
        verify(!ripple.active);
        ripple.enabled = true;
        ripple.startAt(10, 10);
        verify(ripple.active);
        ripple.enabled = false;
        verify(!ripple.active);
    }

    Component {
        id: stateLayerComponent
        StateLayer {
            layerRadius: Appearance.rounding.small
        }
    }

    Component {
        id: rippleComponent
        RippleEffect {
            width: 120
            height: 48
        }
    }
}
