import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 760
    height: 550
    Component {
        id: factory
        M.SplitButton {
            x: 220
            y: 100
            text: "Send"
            menuText: "More sending options"
            items: [{text: "Schedule"}, {text: "Options", children: [{text: "Encrypt"}]}]
            property int clicks: 0
            property var paths: []
            onClicked: ++clicks
            onTriggered: path => paths.push(path)
        }
    }
    TestCase {
        name: "SplitButton"
        when: windowShown
        property var split
        property var main
        property var tail
        property var menu

        function init() {
            mouseMove(scene, 5, 5);
            split = createTemporaryObject(factory, scene);
            verify(split !== null);
            main = findChild(split, "splitLeading");
            tail = findChild(split, "splitTrailing");
            menu = findChild(split, "splitMenu");
        }
        function cleanup() {
            split.close();
            tryCompare(split, "expanded", false);
            Theme.reset();
        }
        function panel() {
            tryCompare(menu, "opened", true);
            return findChild(scene.Window.window.contentItem, "menuPanel-0");
        }
        function test_sizes_data() {
            return [
                {tag: "extraSmall", h: 32, w: 48, end: 10, arrow: 22, shift: 1, inner: 4, active: 8},
                {tag: "small", h: 40, w: 48, end: 12, arrow: 22, shift: 1, inner: 4, active: 12},
                {tag: "medium", h: 56, w: 56, end: 24, arrow: 26, shift: 2, inner: 4, active: 12},
                {tag: "large", h: 96, w: 96, end: 48, arrow: 38, shift: 3, inner: 8, active: 20},
                {tag: "extraLarge", h: 136, w: 136, end: 64, arrow: 50, shift: 6, inner: 12, active: 20}
            ];
        }
        function test_sizes(data) {
            split.size = data.tag;
            split.iconName = "send";
            compare(split.height, Math.max(48, data.h));
            compare(main.background.height, data.h);
            compare(tail.background.height, data.h);
            compare(tail.width, data.w);
            compare(tail.x - main.width, 2);
            compare(tail.x, Math.round(tail.x));
            compare(main.rightPadding, data.end);
            compare(tail.effectiveIconSize, data.arrow);
            const arrow = findChild(tail, "buttonIcon");
            tryCompare(main.background, "topLeftRadius", data.h / 2);
            tryCompare(main.background, "topRightRadius", data.inner);
            tryCompare(tail.background, "topLeftRadius", data.inner);
            fuzzyCompare(arrow.mapToItem(tail, arrow.width / 2, 0).x, data.w / 2 - data.shift, 0.5);
            mouseMove(main, 20, 20);
            tryCompare(main.background, "topRightRadius", data.active);
            compare(tail.background.topLeftRadius, data.inner);
            mousePress(tail, 15, 15);
            tryCompare(tail.background, "topLeftRadius", data.active);
            verify(findChild(tail, "buttonRipple").active);
            mouseRelease(tail, 15, 15);
            panel();
            tryCompare(tail.background, "topLeftRadius", data.h / 2);
            tryCompare(arrow, "rotation", 180);
            fuzzyCompare(arrow.mapToItem(tail, arrow.width / 2, 0).x, data.w / 2, 0.5);
        }
        function test_spacing() {
            const original = split.width;
            split.spacing = 6;
            compare(tail.x - main.width, 6);
            compare(split.width, original + 4);
            split.spacing = -1;
            verify(!split.valid);
        }

        function test_actions() {
            verify(split.valid);
            compare(split.size, "small");
            compare(split.variant, "filled");
            compare(main.Accessible.role, Accessible.Button);
            compare(tail.Accessible.role, Accessible.Button);
            compare(main.Accessible.name, split.text);
            compare(tail.Accessible.name, split.menuText);
            const description = tail.Accessible.description;
            mouseClick(main, 5, 2);
            compare(split.clicks, 1);
            verify(!split.expanded);
            mouseClick(tail, 7, 2);
            const p = panel();
            compare(p.Accessible.name, split.menuText);
            const origin = tail.background.mapToItem(null, 0, tail.background.height);
            compare(p.x, Math.round(origin.x));
            compare(p.y, Math.round(origin.y + 4));
            verify(tail.Accessible.description !== description);
            compare(tail.containerColor, main.containerColor);
            const layer = findChild(tail, "buttonState");
            tryCompare(layer, "visible", true);
            compare(layer.activeOpacity, 0.1);
            mouseClick(findChild(p, "menuItem-0"));
            tryCompare(split, "expanded", false);
            compare(split.paths, [[0]]);
            compare(split.clicks, 1);
            compare(tail.Accessible.description, description);
            verify(tail.activeFocus && !tail.visualFocus);
        }
        function test_styles() {
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                for (const variant of ["filled", "tonal", "outlined", "elevated"]) {
                    split.variant = variant;
                    for (const b of [main, tail]) {
                        mouseMove(b, 15, 15);
                        tryCompare(b, "hovered", true);
                        compare(b.containerColor, b.defaultContainerColor);
                        compare(b.contentColor, b.defaultContentColor);
                        compare(b.background.border.width, variant === "outlined" ? 1 : 0);
                        const expectedElevation = variant === "elevated" ? Appearance.button.hoveredElevation
                            : variant === "tonal" ? Appearance.button.restingElevation : 0;
                        compare(findChild(b, "buttonShadow").targetElevation, expectedElevation);
                        compare(findChild(b, "buttonState").activeState, "hovered");
                    }
                }
            }
            split.containerColor = "red";
            split.contentColor = "white";
            compare(tail.containerColor, Qt.rgba(1, 0, 0, 1));
            compare(main.contentColor, tail.contentColor);
            split.enabled = false;
            verify(!findChild(tail, "buttonShadow").visible);
            compare(main.effectiveContainerColor, tail.effectiveContainerColor);
            mouseClick(main);
            mouseClick(tail);
            split.open();
            verify(!split.expanded);
            compare(split.clicks, 0);
        }
        function test_iconAndTouch() {
            verify(!findChild(main, "splitTooltip").available);
            split.size = "extraSmall";
            split.iconName = "send";
            split.iconOnly = true;
            compare(main.width, 48);
            compare(main.height, 48);
            verify(!findChild(main, "buttonLabel").visible);
            verify(findChild(main, "splitTooltip").available);
            const touch = touchEvent(tail);
            touch.press(0, tail, 9, 46).commit();
            touch.release(0, tail, 9, 46).commit();
            const p = panel();
            verify(!findChild(tail, "splitTooltip").available);
            compare(p.y, split.y + 44);
            mouseClick(tail);
            tryCompare(split, "expanded", false);
            compare(split.clicks, 0);
        }
        function test_rtlAndEdges() {
            split.LayoutMirroring.enabled = true;
            split.y = scene.height - 60;
            compare(tail.x, 0);
            compare(main.x, tail.width + 2);
            tryCompare(main.background, "topLeftRadius", 4);
            tryCompare(tail.background, "topLeftRadius", 20);
            split.open();
            const p = panel();
            compare(p.x + p.width, split.x + tail.width);
            compare(p.y + p.height, split.y + tail.topInset - 4);
            tryCompare(findChild(tail, "buttonIcon"), "rotation", -180);
            split.close();
            tryCompare(split, "expanded", false);
            split.x = 8;
            split.open();
            compare(panel().x, 8);
        }
        function test_selectionAndInvalidation() {
            split.menuVariant = "vibrant";
            split.selectionMode = "multiple";
            split.items = [{text: "Read", selected: true}, {text: "Write"}];
            split.open();
            const p = panel();
            mouseClick(findChild(p, "menuItem-1"));
            compare(split.selectedPaths, [[0], [1]]);
            compare(split.paths, [[1]]);
            verify(split.expanded);
            split.items = [{text: "New"}];
            tryCompare(split, "expanded", false);
            compare(split.selectedPaths, []);
            for (const key of ["enabled", "visible"]) {
                split.open();
                panel();
                split[key] = false;
                tryCompare(split, "expanded", false);
                split[key] = true;
            }
        }
        function test_invalid() {
            for (const [key, value] of [["text", " "], ["menuText", "a\nb"], ["items", []],
                ["variant", "text"], ["size", "bad"], ["menuVariant", "bad"],
                ["selectionMode", "bad"], ["iconOnly", true]]) {
                const original = split[key];
                split[key] = value;
                verify(!split.valid && !split.visible, key);
                split.open();
                verify(!split.expanded);
                split[key] = original;
                verify(split.valid && main.enabled && tail.enabled, key);
            }
        }
        function test_reverse() {
            const arrow = findChild(tail, "buttonIcon");
            split.open();
            tryVerify(() => arrow.rotation > 0 && arrow.rotation < 180);
            split.close();
            tryCompare(split, "expanded", false);
            tryCompare(arrow, "rotation", 0);
            tryCompare(tail.background, "topLeftRadius", 4);
        }
        function test_keyboard() {
            main.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Return);
            compare(split.clicks, 1);
            keyClick(Qt.Key_Tab);
            verify(tail.visualFocus);
            keyClick(Qt.Key_Space);
            panel();
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Right);
            keyClick(Qt.Key_Return);
            tryCompare(split, "expanded", false);
            compare(split.paths, [[1, 0]]);
            verify(tail.visualFocus);
            keyClick(Qt.Key_Down);
            panel();
            keyClick(Qt.Key_Escape);
            tryCompare(split, "expanded", false);
            keyClick(Qt.Key_Backtab);
            verify(main.visualFocus);
        }
    }
}
