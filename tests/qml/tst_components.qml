import QtQuick
import QtTest
import MD3E.Components
import MD3E.Color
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

    function test_buttonSizesAndFonts() {
        const b = createTemporaryObject(buttonComponent, testCase);
        verify(b);
        compare(b.implicitHeight, 40);
        compare(b.size, "medium");
        compare(b.effectiveFontSize, Typography.labelLarge.pixelSize);
        compare(b.effectiveIconSize, 18);
        compare(b.contentPadding, 24);

        b.size = "small";
        compare(b.implicitHeight, 32);
        compare(b.effectiveFontSize, Typography.labelLarge.pixelSize);
        compare(b.effectiveIconSize, 16);
        compare(b.contentPadding, 16);

        b.size = "large";
        compare(b.implicitHeight, 56);
        compare(b.effectiveFontSize, Typography.titleSmall.pixelSize);
        compare(b.effectiveIconSize, 24);
        compare(b.contentPadding, 32);

        b.size = "extraLarge";
        compare(b.implicitHeight, 96);
        compare(b.effectiveFontSize, Typography.titleLarge.pixelSize);
        compare(b.effectiveIconSize, 32);
        compare(b.contentPadding, 40);

        // Independent overrides keep the size geometry but change glyph metrics.
        b.fontSize = 20;
        b.iconSize = 40;
        compare(b.implicitHeight, 96);
        compare(b.effectiveFontSize, 20);
        compare(b.effectiveIconSize, 40);
    }

    function test_buttonVariantsAndOverrides() {
        const b = createTemporaryObject(buttonComponent, testCase);
        compare(b.variant, "filled");
        compare(b.containerColor, Appearance.colors.colPrimary);
        compare(b.contentColor, Appearance.colors.colOnPrimary);
        compare(b.rippleColor, Appearance.colors.colOnPrimary);

        b.variant = "tonal";
        compare(b.containerColor, Appearance.colors.colSecondaryContainer);
        compare(b.contentColor, Appearance.colors.colOnSecondaryContainer);
        compare(b.stateLayerColor, Appearance.colors.colOnSecondaryContainer);

        b.variant = "text";
        compare(b.containerColor.a, 0);
        compare(b.contentColor, Appearance.colors.colPrimary);
        compare(b.rippleColor, Appearance.colors.colPrimary);

        b.containerColor = "#123456";
        b.contentColor = "#abcdef";
        compare(b.effectiveContainerColor, "#123456");
        compare(b.effectiveContentColor, "#abcdef");

        b.enabled = false;
        compare(b.effectiveContentColor, ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.38));
        b.variant = "filled";
        compare(b.effectiveContainerColor, ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.12));
    }

    function test_buttonPressMorphAndRipple() {
        const b = createTemporaryObject(buttonComponent, testCase);
        compare(b.effectiveRadius, b.height / 2);
        b.down = true;
        compare(b.effectiveRadius, Appearance.rounding.small);
        const surface = b.background;
        // background contains the StateLayer and the RippleEffect.
        verify(surface.children.length >= 2);
        b.down = false;
    }

    function test_rippleLifecycle() {
        const ripple = createTemporaryObject(rippleComponent, testCase);
        verify(ripple);
        compare(ripple.active, false);
        compare(ripple.effectOpacity, Appearance.interaction.rippleOpacity);
        compare(ripple.duration, Appearance.interaction.rippleDuration);
        ripple.startAt(30, 20);
        verify(ripple.active);
        verify(ripple.targetDiameter > 0);
        wait(Appearance.interaction.rippleDuration + 150);
        compare(ripple.active, false);
    }

    Component {
        id: stateLayerComponent
        StateLayer {
            layerRadius: Appearance.rounding.small
        }
    }

    Component {
        id: buttonComponent
        Button {
            text: "Button"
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
