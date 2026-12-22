import QtQuick
import QtTest
import MD3E.Components
import MD3E.Theme

Item {
    id: scene
    width: 960
    height: 220

    Component {
        id: factory
        ButtonGroup {
            x: 10
            y: 10
            Button { text: "Day"; variant: "tonal" }
            Button { text: "Week"; variant: "tonal" }
            IconButton { text: "Save"; iconName: "favorite" }
        }
    }
    Component { id: empty; ButtonGroup { variant: "connected"; selectionRequired: true } }
    Component { id: extra; Button { text: "New"; size: "extraSmall"; shape: "square" } }

    TestCase {
        name: "ButtonGroup"
        when: windowShown

        function make(properties) {
            const g = createTemporaryObject(factory, scene, properties);
            verify(g !== null);
            compare(g.buttons.length, 3);
            return g;
        }

        function cleanup() {
            Theme.reset();
        }

        function test_hoverElevation_data() {
            return [{tag: "standard"}, {tag: "connected"}];
        }

        function test_hoverElevation(data) {
            const group = make({variant: data.tag});
            const button = group.buttons[0];
            const shadow = findChild(button, "buttonShadow");
            const layer = findChild(button, "buttonState");
            for (const variant of ["tonal", "filled", "outlined", "elevated"]) {
                mouseMove(scene, scene.width - 1, scene.height - 1);
                tryCompare(button, "hovered", false);
                button.variant = variant;
                const resting = variant === "elevated" ? Appearance.button.restingElevation : 0;
                compare(button.elevation, resting);
                mouseMove(button, button.width / 2, button.height / 2);
                tryCompare(button, "hovered", true);
                compare(button.elevation, resting);
                compare(shadow.targetElevation, resting);
                compare(shadow.visible, resting > 0);
                verify(layer.visible);
                compare(layer.activeState, "hovered");
                compare(layer.activeOpacity, Appearance.interaction.hoverStateLayerOpacity);
            }
        }

        function test_independent() {
            const g = make({});
            const [a, b, c] = g.buttons;
            compare(g.variant, "standard");
            compare(g.selectionMode, "independent");
            compare(g.size, "small");
            compare(g.shape, "round");
            verify(!g.activeFocusOnTab && !g.selectionRequired);
            a.checkable = true;
            a.click();
            b.click();
            verify(a.checked && !b.checked && !c.checkable);
            g.variant = "connected";
            compare(g.selectionMode, "single");
            verify(b.checkable && c.checkable);
            c.click();
            verify(!a.checked && c.checked);
            c.click();
            compare(g.checkedButtons.length, 0);
            g.variant = "standard";
            verify(a.checkable && !b.checkable && !c.checkable);
        }

        function test_selection() {
            const g = make({variant: "connected", selectionRequired: true});
            const [a, b, c] = g.buttons;
            compare(g.checkedButtons[0], a);
            mouseClick(a);
            verify(a.checked);
            mouseClick(c);
            verify(!a.checked && c.checked);
            b.checked = true;
            verify(!c.checked && b.checked);
            b.checked = false;
            verify(b.checked);
            g.selectionMode = "multiple";
            a.click();
            c.click();
            compare(g.checkedButtons.length, 3);
            g.selectionMode = "single";
            compare(g.checkedButtons.length, 1);
            compare(g.checkedButtons[0], a);
            g.selectionMode = "multiple";
            a.click();
            verify(a.checked);
            g.selectionRequired = false;
            a.click();
            compare(g.checkedButtons.length, 0);
            a.enabled = false;
            b.visible = false;
            g.selectionRequired = true;
            compare(g.checkedButtons[0], c);
            c.iconName = "";
            compare(g.checkedButtons.length, 0);
            b.visible = true;
            compare(g.checkedButtons[0], b);
        }

        function test_membership() {
            const g = createTemporaryObject(empty, scene);
            compare(g.implicitWidth, 0);
            compare(g.implicitHeight, 0);
            const a = createTemporaryObject(extra, scene, {x: 21});
            a.parent = g;
            verify(a.checked && a.checkable);
            compare(a.size, "small");
            compare(a.shape, "round");
            const b = createTemporaryObject(extra, g);
            compare(g.buttons.length, 2);
            a.parent = scene;
            compare(g.buttons.length, 1);
            verify(b.checked && !a.checkable);
            compare(a.size, "extraSmall");
            compare(a.shape, "square");
            compare(a.x, 21);
            a.text = "A longer standalone label";
            compare(a.width, a.implicitWidth);
            b.parent = scene;
            compare(g.implicitWidth, 0);
        }

        function test_sizes_data() {
            return [
                {tag: "extraSmall", height: 32, gap: 18, inner: 4},
                {tag: "small", height: 40, gap: 12, inner: 8},
                {tag: "medium", height: 56, gap: 8, inner: 8},
                {tag: "large", height: 96, gap: 8, inner: 16},
                {tag: "extraLarge", height: 136, gap: 8, inner: 20}
            ];
        }

        function test_sizes(data) {
            const g = make({size: data.tag});
            const [a, b, c] = g.buttons;
            compare(g.spacing, data.gap);
            compare(g.implicitHeight, Math.max(48, data.height));
            compare(c.background.height, data.height);
            verify(c.width >= 48 && b.x + b.width <= c.x);
            fuzzyCompare(c.x + c.width, g.implicitWidth, 0.01);
            g.variant = "connected";
            compare(g.spacing, 2);
            compare(a.width, b.width);
            compare(a.width, c.width);
            fuzzyCompare(c.x + c.width, g.implicitWidth, 0.01);
            tryCompare(a.background, "topRightRadius", data.inner);
            tryCompare(a.background, "topLeftRadius", data.height / 2);
            compare(findChild(a, "buttonState").rightRadius, data.inner);
            compare(findChild(a, "buttonRipple").leftRadius, data.height / 2);
            const pressed = {extraSmall: 2, small: 4, medium: 4, large: 12, extraLarge: 16};
            a.down = true;
            tryCompare(a.background, "topRightRadius", pressed[data.tag]);
            compare(a.background.topLeftRadius, data.height / 2);
            a.down = false;
            g.mirrored = true;
            verify(a.x > b.x && b.x > c.x);
            tryCompare(a.background, "topLeftRadius", data.inner);
            tryCompare(a.background, "topRightRadius", data.height / 2);
        }

        function test_expandedRatio() {
            const g = make({size: "medium", expandedRatio: 0});
            const b = g.buttons[1];
            const width = b.width;
            mousePress(b);
            tryCompare(b.background, "pressure", 1);
            compare(b.width, width);
            g.expandedRatio = 0.1;
            fuzzyCompare(b.width, width * 1.1, 0.01);
            mouseRelease(b);
            g.expandedRatio = -1;
            verify(!g.valid);
        }

        function test_standardPress() {
            const g = make({size: "medium"});
            const [a, b, c] = g.buttons;
            const total = g.width;
            const left = a.width;
            const middle = b.width;
            const right = c.width;
            mousePress(b);
            tryCompare(b.background, "pressure", 1);
            fuzzyCompare(b.width, middle * 1.15, 0.01);
            fuzzyCompare(a.width, left - middle * 0.075, 0.01);
            fuzzyCompare(c.width, right - middle * 0.075, 0.01);
            compare(g.width, total);
            fuzzyCompare(c.x + c.width, total, 0.01);
            mouseRelease(b);
            tryCompare(b, "width", middle);
            const touch = touchEvent(a);
            touch.press(0, a, 20, 20).commit();
            tryVerify(() => a.width > left && b.width < middle);
            compare(c.width, right);
            touch.release(0, a, 20, 20).commit();
            tryCompare(a, "width", left);
        }

        function test_connectedPressAndTheme() {
            const g = make({variant: "connected", width: 604, shape: "square"});
            const [a, b, c] = g.buttons;
            compare(a.width, 200);
            compare(b.x, 202);
            compare(c.x, 404);
            tryCompare(a.background, "topLeftRadius", 8);
            mousePress(b);
            tryCompare(b.background, "topRightRadius", 4);
            verify(findChild(b, "buttonRipple").active);
            compare(b.width, 200);
            mouseRelease(b);
            tryCompare(b.background, "topRightRadius", 20);
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                compare(b.containerColor, Theme.colors.secondary);
                compare(b.contentColor, Theme.colors.onSecondary);
                compare(a.containerColor, Theme.colors.secondaryContainer);
            }
            b.visible = false;
            compare(c.width, 301);
            g.width = 60;
            fuzzyCompare(c.x + c.width, g.implicitWidth, 0.01);
            verify(c.width >= a.implicitWidth && c.y === a.y);
        }

        function test_keyboardAndInvalid() {
            const g = make({variant: "connected"});
            const [a, b, c] = g.buttons;
            a.forceActiveFocus(Qt.TabFocusReason);
            b.enabled = false;
            keyClick(Qt.Key_Right);
            verify(c.visualFocus && !c.checked);
            const tip = findChild(c, "iconButtonTooltip");
            tryCompare(tip, "visible", true, 1200);
            compare(tip.text, c.Accessible.name);
            verify(c.Accessible.checkable && !c.Accessible.checked);
            keyClick(Qt.Key_Space);
            verify(c.checked && c.Accessible.checked);
            keyClick(Qt.Key_Down);
            verify(a.visualFocus);
            keyClick(Qt.Key_Return);
            verify(a.checked && !c.checked);
            b.enabled = true;
            g.mirrored = true;
            keyClick(Qt.Key_Left);
            verify(b.visualFocus);
            keyClick(Qt.Key_Enter);
            verify(b.checked);
            a.visible = false;
            keyClick(Qt.Key_Right);
            verify(c.visualFocus);
            keyPress(Qt.Key_Space);
            verify(c.down);
            g.selectionMode = "independent";
            verify(!g.valid && !g.visible && !c.enabled && !c.down && !c.activeFocus);
            keyRelease(Qt.Key_Space);
            g.selectionMode = "single";
            verify(g.valid && b.checked && !c.checked);
            g.size = "unknown";
            verify(!g.valid && !g.visible);
            g.size = "small";
            verify(g.valid && g.visible && c.enabled);
        }
    }
}
