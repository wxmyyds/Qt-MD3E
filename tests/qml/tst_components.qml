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
        compare(layer.color, Theme.colors.onSurface);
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
        tryCompare(rect, "opacity", Appearance.interaction.hoverStateLayerOpacity);
        layer.hovered = false;
        tryCompare(rect, "opacity", 0);
        layer.focused = true;
        tryCompare(rect, "opacity", Appearance.interaction.focusStateLayerOpacity);
        layer.focused = false;
        tryCompare(rect, "opacity", 0);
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

    function test_stateLayerDisabled() {
        const layer = createTemporaryObject(stateLayerComponent, testCase);
        layer.hovered = true;
        layer.enabled = false;
        compare(layer.active, false);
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
