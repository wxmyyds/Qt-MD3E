import QtQuick
import QtTest
import MD3E.Components
import MD3E.Color
import MD3E.Theme

Item {
    id: host
    width: 720
    height: 240

    Component {
        id: button
        Button {
            x: 16
            y: 16
            text: "Favorite"
            property int clicks: 0
            onClicked: ++clicks
        }
    }

    TestCase {
        name: "Button"
        when: windowShown

        function cleanup() {
            Theme.reset();
        }

        function test_sizes_data() {
            return [
                {tag: "extraSmall", h: 32, pad: 12, icon: 20, gap: 4, font: 14, square: 12, pressed: 8, stroke: 1},
                {tag: "small", h: 40, pad: 16, icon: 20, gap: 8, font: 14, square: 12, pressed: 8, stroke: 1},
                {tag: "medium", h: 56, pad: 24, icon: 24, gap: 8, font: 16, square: 16, pressed: 12, stroke: 1},
                {tag: "large", h: 96, pad: 48, icon: 32, gap: 12, font: 24, square: 28, pressed: 16, stroke: 2},
                {tag: "extraLarge", h: 136, pad: 64, icon: 40, gap: 16, font: 32, square: 28, pressed: 16, stroke: 3}
            ];
        }

        function test_sizes(data) {
            const b = createTemporaryObject(button, host, {size: data.tag, variant: "outlined", iconName: "add"});
            verify(b);
            compare(b.implicitHeight, Math.max(48, data.h));
            compare(b.background.height, data.h);
            compare(b.background.border.width, data.stroke);
            compare(b.effectiveRadius, data.h / 2);
            compare(b.effectiveFontSize, data.font);
            compare(b.effectiveIconSize, data.icon);
            compare(b.contentPadding, data.pad);
            compare(b.contentSpacing, data.gap);
            compare(b.implicitWidth, findChild(b, "buttonLabel").implicitWidth + data.icon + data.gap + 2 * data.pad);
            b.checkable = true;
            for (const shape of ["round", "square"]) {
                b.shape = shape;
                b.checked = false;
                compare(b.effectiveRadius, shape === "round" ? data.h / 2 : data.square);
                b.down = true;
                compare(b.effectiveRadius, data.pressed);
                b.checked = true;
                compare(b.effectiveRadius, data.pressed);
                b.down = false;
                compare(b.effectiveRadius, shape === "round" ? data.square : data.h / 2);
            }
        }

        function test_elevation() {
            const b = createTemporaryObject(button, host);
            const shadow = findChild(b, "buttonShadow");
            for (const [variant, rest, hover] of [["filled", 0, 0], ["tonal", 0, 1], ["elevated", 1, 3],
                                                 ["outlined", 0, 0], ["text", 0, 0]]) {
                mouseMove(host, 1, 1);
                b.variant = variant;
                tryCompare(shadow, "elevation", rest);
                mouseMove(b, 20, 20);
                tryCompare(b, "hovered", true);
                compare(shadow.targetElevation, hover);
                compare(shadow.visible, hover > 0);
                tryCompare(shadow, "elevation", hover);
                mousePress(b);
                tryCompare(shadow, "elevation", rest);
                mouseRelease(b);
                b.focus = false;
                b.forceActiveFocus(Qt.TabFocusReason);
                verify(b.visualFocus);
                tryCompare(shadow, "elevation", rest);
                b.enabled = false;
                verify(!shadow.visible);
                b.enabled = true;
                b.focus = false;
            }
        }

        function test_filledHoverModeChange() {
            const b = createTemporaryObject(button, host);
            const shadow = findChild(b, "buttonShadow");
            const layer = findChild(b, "buttonState");
            mouseMove(b, 20, 20);
            tryCompare(b, "hovered", true);
            for (const toggle of [true, false]) {
                b.checkable = toggle;
                for (const selected of toggle ? [true, false] : [false]) {
                    b.checked = selected;
                    compare(shadow.visible, toggle);
                    compare(shadow.targetElevation, toggle ? Appearance.button.restingElevation : 0);
                    compare(layer.activeState, "hovered");
                    compare(layer.activeOpacity, Appearance.interaction.hoverStateLayerOpacity);
                }
            }
            b.elevation = 3;
            compare(shadow.targetElevation, 3);
            b.enabled = false;
            verify(!shadow.visible);
        }

        function test_colorRoles() {
            mouseMove(host, 1, 1);
            const b = createTemporaryObject(button, host);
            compare(b.variant, "filled");
            compare(b.shape, "round");
            compare(b.size, "small");
            compare(b.checkable, false);
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                const c = Theme.colors;
                const styles = [
                    ["elevated", [c.surfaceContainerLow, c.primary], [c.surfaceContainerLow, c.primary], [c.primary, c.onPrimary]],
                    ["filled", [c.primary, c.onPrimary], [c.surfaceContainer, c.onSurfaceVariant], [c.primary, c.onPrimary]],
                    ["tonal", [c.secondaryContainer, c.onSecondaryContainer], [c.secondaryContainer, c.onSecondaryContainer], [c.secondary, c.onSecondary]],
                    ["outlined", [Qt.rgba(0, 0, 0, 0), c.onSurfaceVariant], [Qt.rgba(0, 0, 0, 0), c.onSurfaceVariant], [c.inverseSurface, c.inverseOnSurface]],
                    ["text", [Qt.rgba(0, 0, 0, 0), c.primary]]
                ];
                for (const style of styles) {
                    b.checkable = false;
                    b.variant = style[0];
                    for (let i = 1; i < style.length; ++i) {
                        b.checkable = i !== 1;
                        b.checked = i === 3;
                        compare(b.containerColor, style[i][0]);
                        compare(b.contentColor, style[i][1]);
                        compare(b.stateLayerColor, b.contentColor);
                        compare(b.rippleColor, b.contentColor);
                        compare(b.background.border.width, b.isOutlined && !b.selected ? 1 : 0);
                        compare(b.background.border.color, c.outlineVariant);
                        compare(findChild(b, "buttonShadow").visible, b.isElevated);
                        b.enabled = false;
                        compare(b.effectiveContentColor, ColorScheme.applyAlpha(c.onSurface, 0.38));
                        compare(b.effectiveContainerColor, b.hasOutline ? Qt.rgba(0, 0, 0, 0) : ColorScheme.applyAlpha(c.onSurface, 0.10));
                        verify(!findChild(b, "buttonShadow").visible);
                        verify(!findChild(b, "buttonState").visible);
                        b.enabled = true;
                    }
                }
            }
        }

        function test_overrides() {
            const b = createTemporaryObject(button, host, {variant: "outlined"});
            b.fontSize = 20;
            b.iconSize = 24;
            compare(b.effectiveFontSize, 20);
            compare(b.effectiveIconSize, 24);
            b.containerColor = "#123456";
            b.contentColor = "#ff0000";
            b.outlineColor = "#abcdef";
            compare(b.effectiveOutlineColor, "#abcdef");
            compare(b.effectiveContainerColor, "#123456");
            compare(findChild(b, "buttonState").color, "#ff0000");
            compare(findChild(b, "buttonRipple").color, "#ff0000");
            b.rippleColor = "#ff0011";
            b.stateLayerColor = "#ff0022";
            b.contentColor = "#00ff00";
            compare(b.rippleColor, "#ff0011");
            compare(b.stateLayerColor, "#ff0022");
        }

        function test_contentAndDirection() {
            const b = createTemporaryObject(button, host, {variant: "text", width: 330});
            const label = findChild(b, "buttonLabel");
            const icon = findChild(b, "buttonIcon");
            compare(b.showIcon, false);
            const w = b.implicitWidth;
            b.iconName = "favorite";
            compare(b.showIcon, true);
            compare(b.implicitWidth, w + 28);
            tryVerify(() => label.x > icon.x);
            fuzzyCompare(icon.mapToItem(b, 0, icon.height / 2).y, b.height / 2, 1);
            fuzzyCompare(label.mapToItem(b, 0, label.height / 2).y, b.height / 2, 1);
            fuzzyCompare(icon.mapToItem(b, 0, 0).x + label.mapToItem(b, label.width, 0).x, b.width, 2);
            b.LayoutMirroring.enabled = true;
            b.LayoutMirroring.childrenInherit = true;
            tryVerify(() => label.x < icon.x);
            b.size = "invalid";
            verify(!b.valid && !b.visible);
            b.size = "small";
            b.text = "two\nlines";
            verify(!b.valid && !b.visible);
            b.text = "";
            verify(!b.showIcon && !b.visible);
            b.text = "Button";
            b.checkable = true;
            verify(!b.valid && !b.visible);
            b.variant = "filled";
            verify(b.valid && b.visible);
            compare(icon.fill, 0);
            b.checked = true;
            compare(icon.fill, 1);
        }

        function test_mouseAndTouchTarget() {
            const b = createTemporaryObject(button, host, {size: "extraSmall"});
            const ripple = findChild(b, "buttonRipple");
            const layer = findChild(b, "buttonState");
            mouseMove(b, 25, 14);
            tryVerify(() => layer.hovered);
            mousePress(b, 25, 14);
            verify(ripple.active && !layer.visible);
            compare(ripple.centerX, 25);
            compare(ripple.centerY, 6);
            mouseRelease(b, 25, 14);
            compare(b.clicks, 1);
            verify(!b.checked);
            tryCompare(ripple, "active", false, 800);
            b.checkable = true;
            mouseClick(b, 12, 2);
            compare(b.clicks, 2);
            verify(b.checked);
            b.enabled = false;
            mouseClick(b, 12, 14);
            compare(b.clicks, 2);
            verify(!ripple.active);
            verify(!layer.visible);
        }

        function test_contentPadding() {
            const b = createTemporaryObject(button, host, {text: "I", contentPadding: 0});
            compare(b.width, 58);
            b.contentPadding = 40;
            compare(b.width, b.contentItem.implicitWidth + 80);
            b.contentPadding = -1;
            verify(!b.valid);
        }

        function test_touchAndCancellation() {
            const b = createTemporaryObject(button, host, {size: "extraSmall", text: "I", checkable: true});
            compare(b.width, 48);
            compare(b.height, 48);
            const touch = touchEvent(b);
            touch.press(0, b, 24, 46).commit();
            tryVerify(() => b.down);
            tryCompare(b.background, "radius", 8);
            touch.release(0, b, 24, 46).commit();
            tryCompare(b, "clicks", 1);
            verify(b.checked);
            tryCompare(b.background, "radius", 12);
            mousePress(b, 24, 20);
            mouseMove(b, 120, 20);
            mouseRelease(b, 120, 20);
            verify(!b.down && b.checked);
            compare(b.clicks, 1);
        }

        function test_keyboard() {
            const b = createTemporaryObject(button, host, {checkable: true});
            const next = createTemporaryObject(button, host, {x: 230});
            b.forceActiveFocus(Qt.TabFocusReason);
            verify(b.visualFocus);
            verify(findChild(b, "buttonFocus").visible);
            mouseMove(b, 16, 16);
            const layer = findChild(b, "buttonState");
            tryVerify(() => layer.hovered && layer.focused);
            compare(layer.activeState, "focused");
            compare(b.Accessible.name, b.text);
            verify(b.Accessible.checkable);
            let clicks = 0;
            for (const key of [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter]) {
                keyClick(key);
                tryCompare(b, "clicks", ++clicks);
                compare(b.checked, clicks % 2 === 1);
                compare(b.Accessible.checked, b.checked);
            }
            const ripple = findChild(b, "buttonRipple");
            for (const key of [Qt.Key_Return, Qt.Key_Enter]) {
                keyClick(key);
                keyClick(key);
                clicks += 2;
                compare(b.clicks, clicks);
                verify(ripple.active);
                fuzzyCompare(ripple.centerX, b.width / 2, 1);
                fuzzyCompare(ripple.centerY, b.background.height / 2, 1);
            }
            keyClick(Qt.Key_Tab);
            tryVerify(() => next.visualFocus);
            verify(!findChild(b, "buttonFocus").visible);
            next.enabled = false;
            keyClick(Qt.Key_Return);
            wait(150);
            compare(next.clicks, 0);
        }
    }
}
