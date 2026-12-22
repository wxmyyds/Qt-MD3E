import QtQuick
import QtTest
import MD3E.Components
import MD3E.Color
import MD3E.Theme

Item {
    id: host
    width: 540
    height: 200

    Component {
        id: button
        IconButton {
            x: 16
            y: 16
            iconName: "favorite"
            text: "Favorite"
            property int clicks: 0
            onClicked: ++clicks
        }
    }

    TestCase {
        name: "IconButton"
        when: windowShown

        function cleanup() {
            Theme.reset();
        }

        function test_geometry_data() {
            return [
                {tag: "extraSmall", h: 32, widths: [28, 32, 40], icon: 20, square: 12, pressed: 8, stroke: 1},
                {tag: "small", h: 40, widths: [32, 40, 52], icon: 24, square: 12, pressed: 8, stroke: 1},
                {tag: "medium", h: 56, widths: [48, 56, 72], icon: 24, square: 16, pressed: 12, stroke: 1},
                {tag: "large", h: 96, widths: [64, 96, 128], icon: 32, square: 28, pressed: 16, stroke: 2},
                {tag: "extraLarge", h: 136, widths: [104, 136, 184], icon: 40, square: 28, pressed: 16, stroke: 3}
            ];
        }

        function test_geometry(data) {
            const b = createTemporaryObject(button, host, {size: data.tag, checkable: true, variant: "outlined"});
            verify(b);
            compare(b.height, Math.max(48, data.h));
            compare(b.background.height, data.h);
            compare(b.contentItem.iconSize, data.icon);
            const widths = ["narrow", "uniform", "wide"];
            for (let i = 0; i < widths.length; ++i) {
                b.widthOption = widths[i];
                compare(b.width, Math.max(48, data.widths[i]));
                compare(b.background.width, data.widths[i]);
                compare(b.background.x + b.background.width / 2, b.width / 2);
                compare(b.background.y + b.background.height / 2, b.height / 2);
                const round = Math.min(data.h, data.widths[i]) / 2;
                for (const shape of ["round", "square"]) {
                    b.shape = shape;
                    b.checked = false;
                    compare(b.background.border.width, data.stroke);
                    compare(b.effectiveRadius, shape === "round" ? round : data.square);
                    b.down = true;
                    compare(b.effectiveRadius, data.pressed);
                    b.checked = true;
                    compare(b.background.border.width, 0);
                    compare(b.effectiveRadius, data.pressed);
                    b.down = false;
                    compare(b.effectiveRadius, shape === "round" ? data.square : round);
                }
            }
        }

        function test_iconOnly() {
            const b = createTemporaryObject(button, host);
            compare(b.variant, "filled");
            compare(b.size, "small");
            compare(b.widthOption, "uniform");
            compare(b.shape, "round");
            compare(b.checkable, false);
            compare(b.Accessible.checkable, false);
            b.text = "Add the current item to your favorites";
            compare(b.Accessible.name, b.text);
            compare(b.contentItem.text, "favorite");
            compare(b.implicitWidth, 48);
            b.width = 160;
            compare(b.background.x, 60);
            compare(b.background.width, 40);
            b.iconSize = 28;
            b.iconRotation = 90;
            b.iconFill = 0.5;
            compare(b.contentItem.iconSize, 28);
            compare(b.contentItem.rotation, 90);
            compare(b.contentItem.fill, 0.5);
            for (const [key, value] of [["size", "unknown"], ["widthOption", "toString"], ["shape", "circle"],
                    ["variant", "text"], ["text", " "], ["iconName", ""]]) {
                const original = b[key];
                b[key] = value;
                verify(!b.valid && !b.visible, key);
                b[key] = original;
                verify(b.valid && b.visible, key);
            }
        }

        function test_colors() {
            const b = createTemporaryObject(button, host);
            const clear = Qt.rgba(0, 0, 0, 0);
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                const c = Theme.colors;
                const styles = [
                    ["filled", [c.primary, c.onPrimary], [c.surfaceContainer, c.onSurfaceVariant], [c.primary, c.onPrimary]],
                    ["tonal", [c.secondaryContainer, c.onSecondaryContainer], [c.secondaryContainer, c.onSecondaryContainer], [c.secondary, c.onSecondary]],
                    ["outlined", [clear, c.onSurfaceVariant], [clear, c.onSurfaceVariant], [c.inverseSurface, c.inverseOnSurface]],
                    ["standard", [clear, c.onSurfaceVariant], [clear, c.onSurfaceVariant], [clear, c.primary]]
                ];
                for (const style of styles) {
                    b.variant = style[0];
                    for (let i = 1; i <= 3; ++i) {
                        b.checkable = i !== 1;
                        b.checked = i === 3;
                        compare(b.effectiveContainerColor, style[i][0]);
                        compare(b.contentItem.color, style[i][1]);
                        compare(b.stateLayerColor, b.contentColor);
                        compare(b.rippleColor, b.contentColor);
                        const outline = style[0] === "outlined" && i !== 3;
                        compare(b.background.border.width, outline ? 1 : 0);
                        compare(b.background.border.color, c.outlineVariant);
                        b.enabled = false;
                        compare(b.effectiveContentColor, ColorScheme.applyAlpha(c.onSurface, 0.38));
                        compare(b.contentItem.color.toString(), b.effectiveContentColor.toString());
                        compare(b.effectiveContainerColor, outline || style[0] === "standard" ? clear : ColorScheme.applyAlpha(c.onSurface, 0.10));
                        compare(b.background.border.width, outline ? 1 : 0);
                        verify(!findChild(b, "iconButtonState").visible);
                        b.enabled = true;
                    }
                }
            }
        }

        function test_overlayOverrides() {
            const b = createTemporaryObject(button, host, {variant: "outlined"});
            b.containerColor = "#123456";
            b.contentColor = "#ff0000";
            b.outlineColor = "#abcdef";
            compare(b.effectiveContainerColor, "#123456");
            compare(b.background.border.color, "#abcdef");
            const state = findChild(b, "iconButtonState");
            const ripple = findChild(b, "iconButtonRipple");
            compare(state.color, "#ff0000");
            compare(ripple.color, "#ff0000");
            b.stateLayerColor = "#ff0011";
            b.rippleColor = "#ff0022";
            b.contentColor = "#00ff00";
            compare(state.color, "#ff0011");
            compare(ripple.color, "#ff0022");
        }

        function test_plainTooltipAndAccessibility() {
            const b = createTemporaryObject(button, host);
            const tooltip = findChild(b, "iconButtonTooltip");
            verify(tooltip !== null);
            compare(b.Accessible.name, "Favorite");
            compare(b.Accessible.role, Accessible.Button);
            compare(b.Accessible.checkable, false);
            compare(findChild(b, "iconButtonState").Accessible.ignored, true);
            compare(findChild(b, "iconButtonRipple").Accessible.ignored, true);
            mouseMove(host, b.x + b.width / 2, b.y + b.height / 2);
            tryCompare(b, "hovered", true);
            tryCompare(tooltip, "visible", true, 1000);
            compare(tooltip.text, "Favorite");
            compare(tooltip.contentItem.Accessible.role, Accessible.ToolTip);
            compare(tooltip.contentItem.Accessible.name, "Favorite");
            compare(tooltip.background.color, Theme.colors.inverseSurface);
            compare(findChild(tooltip.contentItem, "tooltipPlainText").color, Theme.colors.inverseOnSurface);
            verify(tooltip.height >= 24);
            compare(tooltip.y, b.background.y + b.background.height + 4);
            mouseMove(host, host.width - 2, host.height - 2);
            tryCompare(b, "hovered", false);
            wait(250);
            verify(tooltip.visible);
            tryCompare(tooltip, "visible", false, 1800);
            b.forceActiveFocus(Qt.TabFocusReason);
            verify(b.visualFocus);
            tryCompare(tooltip, "visible", true, 1000);
            const ring = findChild(b, "iconButtonFocus");
            verify(ring.visible);
            compare(tooltip.y, ring.mapToItem(b, 0, ring.height).y + 4);
            b.y = 100;
            b.size = "extraSmall";
            tryCompare(tooltip, "y", b.topInset - 5 - 4 - tooltip.height);
        }

        function test_touchHoldShowsLabel() {
            mouseMove(host, host.width - 2, host.height - 2);
            const b = createTemporaryObject(button, host);
            const tip = findChild(b, "iconButtonTooltip");
            const touch = touchEvent(b);
            touch.press(0, b, 20, 20).commit();
            tryCompare(tip, "visible", true, 2000);
            touch.release(0, b, 20, 20).commit();
            compare(b.clicks, 0);
            b.enabled = false;
            verify(!tip.visible);
        }

        function test_toggleAndKeys() {
            const b = createTemporaryObject(button, host, {selectedIconName: "check"});
            const next = createTemporaryObject(button, host, {x: 160});
            b.forceActiveFocus(Qt.TabFocusReason);
            verify(findChild(b, "iconButtonFocus").visible);
            mouseMove(b, 16, 16);
            const layer = findChild(b, "iconButtonState");
            tryVerify(() => layer.hovered && layer.focused);
            compare(layer.activeState, "focused");
            keyClick(Qt.Key_Space);
            compare(b.clicks, 1);
            verify(!b.checked && !b.selected);
            b.checkable = true;
            verify(b.Accessible.checkable);
            compare(b.contentItem.fill, 0);
            for (const key of [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter]) {
                const clicks = b.clicks;
                keyClick(key);
                compare(b.clicks, clicks + 1);
                verify(b.checked && b.Accessible.checked && b.selected);
                compare(b.contentItem.text, "check");
                compare(b.contentItem.fill, 1);
                const ripple = findChild(b, "iconButtonRipple");
                compare(ripple.centerX, 20);
                compare(ripple.centerY, 20);
                keyClick(key);
                compare(b.clicks, clicks + 2);
                compare(b.contentItem.text, "favorite");
                compare(b.contentItem.fill, 0);
            }
            b.selectedIconName = "";
            b.checked = true;
            compare(b.contentItem.text, "favorite");
            compare(b.contentItem.fill, 1);
            keyClick(Qt.Key_Tab);
            tryVerify(() => next.visualFocus);
            verify(!findChild(b, "iconButtonFocus").visible);
        }

        function test_pointerAndTouch() {
            const b = createTemporaryObject(button, host, {size: "extraSmall", widthOption: "narrow", checkable: true});
            const state = findChild(b, "iconButtonState");
            const ripple = findChild(b, "iconButtonRipple");
            mouseMove(b, 14, 15);
            tryVerify(() => state.hovered);
            mousePress(b, 14, 15);
            verify(ripple.active && !state.visible);
            compare(ripple.centerX, 4);
            compare(ripple.centerY, 7);
            mouseMove(b, 100, 15);
            mouseRelease(b, 100, 15);
            compare(b.clicks, 0);
            verify(!b.down && !b.checked);
            tryCompare(ripple, "active", false, 800);
            const touch = touchEvent(b);
            touch.press(0, b, 2, 46).commit();
            tryVerify(() => b.down);
            tryCompare(b.background, "radius", 8);
            touch.release(0, b, 2, 46).commit();
            tryCompare(b, "clicks", 1);
            verify(b.checked);
            tryCompare(b.background, "radius", 12);
            mousePress(b, 12, 12);
            b.enabled = false;
            mouseRelease(b, 12, 12);
            mouseClick(b);
            compare(b.clicks, 1);
            verify(!ripple.active && !state.visible);
        }
    }
}
