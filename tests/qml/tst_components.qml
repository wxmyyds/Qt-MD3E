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

        b.variant = "outlined";
        compare(b.containerColor.a, 0);
        compare(b.contentColor, Appearance.colors.colOnSurfaceVariant);
        compare(b.stateLayerColor, Appearance.colors.colOnSurfaceVariant);
        compare(b.rippleColor, Appearance.colors.colOnSurfaceVariant);
        compare(b.background.border.width, 1);
        compare(b.background.border.color, Appearance.colors.colOutline);
        b.outlineColor = "#654321";
        compare(b.effectiveOutlineColor, "#654321");

        b.variant = "text";
        compare(b.containerColor.a, 0);
        compare(b.contentColor, Appearance.colors.colPrimary);
        compare(b.rippleColor, Appearance.colors.colPrimary);
        compare(b.background.border.width, 0);
        b.contentMode = "iconText";
        b.iconName = "add";
        b.text = "纯文本";
        compare(b.showIcon, false);

        b.variant = "outlined";
        b.enabled = false;
        compare(b.effectiveContainerColor.a, 0);
        compare(b.effectiveOutlineColor, ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.12));
        b.enabled = true;
        b.variant = "filled";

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
        const ripple = surface.children[1];
        verify(ripple.active);
        b.down = false;
        tryCompare(ripple, "active", false, 600);
    }

    function test_buttonRippleUsesPressPoint() {
        const b = createTemporaryObject(buttonComponent, testCase);
        b.forceActiveFocus();
        b.down = true;
        const ripple = b.background.children[1];
        verify(ripple.active);
        compare(ripple.centerX, b.pressX);
        compare(ripple.centerY, b.pressY);
        b.down = false;
        tryCompare(ripple, "active", false, 600);
    }

    function test_buttonStateLayerHoverAndFocus() {
        const b = createTemporaryObject(buttonComponent, testCase);
        const layer = b.background.children[0];
        // hovered is read-only on AbstractButton; the layer must follow the
        // button's own hovered flag rather than a separate handler.
        mouseMove(b, 10, 10);
        compare(layer.hovered, b.hovered);
        mouseMove(b, b.width + 50, b.height + 50);
        compare(layer.hovered, b.hovered);
        b.forceActiveFocus();
        compare(layer.focused, b.visualFocus);
    }

    function test_buttonDisabledBlocksRipple() {
        const b = createTemporaryObject(buttonComponent, testCase);
        b.enabled = false;
        b.down = true;
        const ripple = b.background.children[1];
        verify(!ripple.active);
        compare(ripple.enabled, false);
        b.down = false;
    }

    function test_buttonIconSpacing() {
        const b = createTemporaryObject(buttonComponent, testCase);
        compare(b.contentMode, "text");
        b.text = "Button";
        b.iconName = "add";
        compare(b.showIcon, false);
        b.contentMode = "iconText";
        compare(b.showIcon, true);
        b.variant = "text";
        compare(b.showIcon, false);
        b.variant = "filled";
        b.contentMode = "text";
        compare(b.showIcon, false);
    }

    function test_buttonIconOnlyMode() {
        const b = createTemporaryObject(buttonComponent, testCase);
        b.text = "执行";
        b.iconName = "play_arrow";
        compare(b.contentMode, "text");
        compare(b.showIcon, false);
        compare(b.showLabel, true);
        b.contentMode = "iconOnly";
        compare(b.isIconOnly, true);
        compare(b.showIcon, true);
        compare(b.showLabel, false);
        compare(b.contentItem.labelWidth, 0);
        verify(b.contentItem.iconWidth > 0);
        compare(b.implicitWidth, Math.max(64, b.contentItem.iconWidth + b.contentPadding * 2));
        compare(b.implicitHeight, 40);
        const iconOnlyWidth = b.implicitWidth;
        b.size = "small";
        compare(b.contentItem.labelWidth, 0);
        compare(b.implicitWidth, Math.max(64, b.contentItem.iconWidth + b.contentPadding * 2));
        compare(b.implicitHeight, 32);
        b.size = "extraLarge";
        compare(b.implicitWidth, Math.max(64, b.contentItem.iconWidth + b.contentPadding * 2));
        compare(b.implicitHeight, 96);
        b.size = "medium";
        b.contentMode = "iconText";
        compare(b.showIcon, true);
        compare(b.showLabel, true);
        verify(b.contentItem.labelWidth > 0);
        verify(b.implicitWidth > iconOnlyWidth);
        b.variant = "text";
        b.contentMode = "iconOnly";
        compare(b.showIcon, false);
        compare(b.showLabel, true);
        compare(b.contentItem.iconWidth, 0);
        verify(b.contentItem.labelWidth > 0);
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

    function test_iconButtonSizesAndShape() {
        const b = createTemporaryObject(iconButtonComponent, testCase);
        verify(b);
        compare(b.size, "medium");
        compare(b.variant, "standard");
        compare(b.shape, "circle");
        compare(b.implicitWidth, 40);
        compare(b.implicitHeight, 40);
        compare(b.effectiveIconSize, 18);
        compare(b.effectiveFontSize, Typography.labelLarge.pixelSize);
        compare(b.effectiveRadius, 20);
        b.down = true;
        compare(b.effectiveRadius, Appearance.rounding.small);
        b.down = false;
        compare(b.effectiveRadius, 20);

        b.shape = "square";
        compare(b.effectiveRadius, Appearance.rounding.normal);
        b.down = true;
        compare(b.effectiveRadius, Appearance.rounding.normal - 4);
        b.down = false;
        compare(b.effectiveRadius, Appearance.rounding.normal);

        b.size = "small";
        compare(b.implicitWidth, 32);
        compare(b.effectiveIconSize, 16);
        compare(b.effectiveFontSize, Typography.labelMedium.pixelSize);
        compare(b.effectiveRadius, Appearance.rounding.small);
        b.shape = "circle";
        compare(b.effectiveRadius, 16);

        b.shape = "square";
        b.size = "large";
        compare(b.implicitWidth, 56);
        compare(b.effectiveIconSize, 24);
        compare(b.effectiveFontSize, Typography.titleSmall.pixelSize);
        compare(b.effectiveRadius, Appearance.rounding.large);

        b.size = "extraLarge";
        compare(b.implicitWidth, 96);
        compare(b.effectiveIconSize, 32);
        compare(b.effectiveFontSize, Typography.titleLarge.pixelSize);
        compare(b.effectiveRadius, Appearance.rounding.extraLarge);

        b.iconSize = 40;
        b.fontSize = 22;
        compare(b.implicitWidth, 96);
        compare(b.effectiveIconSize, 40);
        compare(b.effectiveFontSize, 22);
    }

    function test_iconButtonVariantsAndSelected() {
        const b = createTemporaryObject(iconButtonComponent, testCase);
        compare(b.containerColor.a, 0);
        compare(b.contentColor, Appearance.colors.colOnSurfaceVariant);
        compare(b.effectiveContainerColor.a, 0);

        b.variant = "outlined";
        compare(b.effectiveContainerColor.a, 0);
        compare(b.background.border.width, 1);
        compare(b.contentColor, Appearance.colors.colOnSurfaceVariant);
        compare(b.rippleColor, Appearance.colors.colOnSurfaceVariant);

        b.selected = true;
        compare(b.contentColor, Appearance.colors.colPrimary);
        compare(b.effectiveContentColor, Appearance.colors.colPrimary);
        compare(b.rippleColor, Appearance.colors.colPrimary);
        compare(b.background.border.width, 1);

        b.variant = "filled";
        compare(b.containerColor, Appearance.colors.colPrimary);
        compare(b.contentColor, Appearance.colors.colOnPrimary);
        compare(b.rippleColor, Appearance.colors.colOnPrimary);
        compare(b.background.border.width, 0);

        b.variant = "tonal";
        compare(b.containerColor, Appearance.colors.colSecondaryContainer);
        compare(b.contentColor, Appearance.colors.colOnSecondaryContainer);
        compare(b.stateLayerColor, Appearance.colors.colOnSecondaryContainer);

        b.selected = false;
        compare(b.contentColor, Appearance.colors.colOnSecondaryContainer);

        b.containerColor = "#123456";
        b.contentColor = "#abcdef";
        compare(b.effectiveContainerColor, "#123456");
        compare(b.effectiveContentColor, "#abcdef");
    }

    function test_iconButtonSelectedIconAndToggle() {
        const b = createTemporaryObject(iconButtonComponent, testCase, { iconName: "favorite_border", selectedIconName: "favorite" });
        compare(b.effectiveIconName, "favorite_border");
        b.selected = true;
        compare(b.effectiveIconName, "favorite");
        compare(b.checked, true);
        b.checked = false;
        compare(b.selected, false);
        b.selected = true;
        compare(b.checked, true);
        compare(b.effectiveIconName, "favorite");
        b.selectedIconName = "";
        compare(b.effectiveIconName, "favorite_border");
    }

    function test_iconButtonDisabled() {
        const b = createTemporaryObject(iconButtonComponent, testCase);
        b.enabled = false;
        compare(b.effectiveContainerColor, ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.12));
        compare(b.effectiveContentColor, ColorScheme.applyAlpha(Appearance.colors.colOnSurface, 0.38));
        compare(b.effectiveRippleColor.a, 0);
        compare(b.background.border.width, 0);
        b.variant = "outlined";
        compare(b.background.border.width, 0);
        b.down = true;
        const ripple = b.background.children[1];
        verify(!ripple.active);
        b.down = false;
    }

    function test_iconButtonRippleAndStateLayer() {
        const b = createTemporaryObject(iconButtonComponent, testCase);
        b.down = true;
        const ripple = b.background.children[1];
        verify(ripple.active);
        compare(ripple.centerX, b.pressX);
        compare(ripple.centerY, b.pressY);
        b.down = false;
        tryCompare(ripple, "active", false, 600);

        b.forceActiveFocus();
        const layer = b.background.children[0];
        compare(layer.focused, b.visualFocus);
        b.toggle();
        compare(b.selected, true);
    }

    function test_iconButtonIconAndTextSpacing() {
        const b = createTemporaryObject(iconButtonComponent, testCase, { iconName: "add", text: "Add" });
        verify(b.contentItem.implicitWidth > 0);
        const withText = b.contentItem.implicitWidth;
        b.text = "";
        verify(b.contentItem.implicitWidth < withText);
        compare(b.effectiveAccessibleName, "");
        b.text = "Add";
        compare(b.effectiveAccessibleName, "Add");
        b.accessibleName = "Add item";
        compare(b.effectiveAccessibleName, "Add item");
        b.iconName = "add";
        b.text = "文字";
        b.size = "medium";
        verify(b.implicitWidth > 40);
        compare(b.implicitHeight, 40);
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
            width: 200
            height: 40
            text: "Button"
        }
    }

    Component {
        id: iconButtonComponent
        IconButton {
            iconName: "add"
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
