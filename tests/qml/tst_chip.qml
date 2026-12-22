import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Color

Item {
    id: scene
    width: 540
    height: 260
    Component {
        id: factory
        M.Chip {
            text: "Ed"
            x: 40; y: 80
            property int clicks: 0
            property int toggles: 0
            property int removals: 0
            property int menus: 0
            onClicked: ++clicks
            onToggled: ++toggles
            onRemoveRequested: ++removals
            onMenuRequested: ++menus
        }
    }
    TestCase {
        name: "Chip"
        when: windowShown
        property var chip
        function part(name) { return findChild(chip, "chip" + name); }
        function init() {
            mouseMove(scene, 500, 220);
            chip = createTemporaryObject(factory, scene);
            verify(chip.valid);
        }
        function cleanup() { Theme.reset(); }
        function test_filter() {
            compare(chip.height, 48);
            compare(chip.background.height, 32);
            compare(chip.background.radius, 12);
            compare(chip.background.border.width, 1);
            compare(chip.font.pixelSize, Typography.labelLarge.pixelSize);
            compare(chip.Accessible.name, "Ed");
            compare(chip.Accessible.role, Accessible.Button);
            verify(!chip.split && !chip.leading);
            mouseClick(chip, 12, 2);
            verify(chip.checked && chip.Accessible.checked && !chip.visualFocus);
            compare(part("Leading").text, "check");
            tryCompare(chip.background, "radius", 16);
            chip.showCheckmark = false;
            verify(!chip.leading);
            chip.iconName = "folder";
            compare(part("Leading").text, "folder");
            chip.width = 120;
            chip.text = "A very long label for a small chip";
            tryVerify(() => part("Label").truncated);
            compare(chip.Accessible.name, chip.text);
        }
        function test_split_data() { return [{tag: "ltr", rtl: false}, {tag: "rtl", rtl: true}]; }
        function test_split(data) {
            chip.variant = "input";
            chip.LayoutMirroring.enabled = data.rtl;
            const tail = part("Action");
            compare(chip.width, 96);
            compare(chip.background.width, 88);
            compare(tail.width, 48);
            compare(tail.height, 48);
            compare(tail.x, data.rtl ? 0 : 48);
            verify(tail.Accessible.name.includes(chip.text));
            const bodyX = data.rtl ? 48 : 47, endX = data.rtl ? 47 : 48;
            mouseClick(chip, bodyX, 2);
            compare(chip.toggles, 1);
            mouseClick(chip, endX, 46);
            compare(chip.removals, 1);
            verify(chip.checked);
            mousePress(chip, bodyX, 22);
            mouseMove(chip, tail.x + 24, 22);
            mouseRelease(chip, tail.x + 24, 22);
            compare(chip.removals, 1);
            compare(chip.clicks, 1);
            verify(part("Trailing").x >= tail.x && part("Trailing").x + 18 <= tail.x + 48);
        }
        function test_menu() {
            chip.trailingAction = "menu";
            mouseClick(part("Action"));
            compare(chip.menus, 1);
            compare(chip.clicks, 0);
            chip.compactMenu = true;
            verify(!part("Action").visible && !chip.checkable);
            mouseClick(chip, 3, 24);
            mouseClick(chip, chip.width - 3, 24);
            compare(chip.menus, 3);
            compare(chip.toggles, 0);
        }
        function test_keyboard() {
            chip.variant = "input";
            const tail = part("Action");
            const skip = createTemporaryObject(factory, scene, {x: 180, enabled: false});
            const next = createTemporaryObject(factory, scene, {x: 300});
            chip.forceActiveFocus(Qt.TabFocusReason);
            verify(part("Focus").visible);
            keyClick(Qt.Key_Return);
            keyClick(Qt.Key_Space);
            compare(chip.toggles, 2);
            keyClick(Qt.Key_Delete);
            keyClick(Qt.Key_Backspace);
            compare(chip.removals, 2);
            keyClick(Qt.Key_Tab);
            verify(tail.visualFocus && part("ActionFocus").visible && !part("Focus").visible);
            keyClick(Qt.Key_Enter);
            compare(chip.removals, 3);
            keyClick(Qt.Key_Right);
            verify(next.visualFocus && !skip.activeFocus);
            next.LayoutMirroring.enabled = true;
            keyClick(Qt.Key_Right);
            verify(chip.visualFocus);
            keyPress(Qt.Key_Space);
            chip.visible = false;
            keyRelease(Qt.Key_Space);
            verify(!chip.activeFocus && !part("Ripple").active);
            compare(chip.toggles, 2);
        }
        function test_feedback_data() { return [{tag: "light", dark: false}, {tag: "dark", dark: true}]; }
        function test_feedback(data) {
            Theme.setDark(data.dark);
            const bg = chip.background, shadow = part("Shadow"), state = part("State");
            compare(bg.border.color, Theme.colors.outlineVariant);
            compare(chip.contentColor, Theme.colors.onSurfaceVariant);
            mouseMove(chip, 24, 24);
            tryCompare(state, "activeState", "hovered");
            verify(!shadow.visible && !part("Focus").visible);
            chip.elevated = true;
            tryCompare(bg, "color", Theme.colors.surfaceContainerLow);
            compare(shadow.targetElevation, Appearance.chip.hoveredElevation);
            mousePress(chip, 24, 24);
            verify(part("Ripple").active && !state.visible);
            compare(shadow.targetElevation, Appearance.chip.restingElevation);
            tryCompare(bg, "radius", 8);
            mouseRelease(chip, 24, 24);
            tryCompare(bg, "color", Theme.colors.secondaryContainer);
            compare(chip.contentColor, Theme.colors.onSecondaryContainer);
            compare(bg.border.width, 0);
            chip.dragged = true;
            compare(state.activeState, "dragged");
            compare(shadow.targetElevation, Appearance.chip.draggedElevation);
            mouseClick(chip);
            compare(chip.clicks, 1);
            chip.dragged = false;
            chip.enabled = false;
            compare(bg.color, ColorScheme.applyAlpha(Theme.colors.onSurface, 0.12));
            chip.elevated = false;
            compare(bg.color, ColorScheme.applyAlpha(Theme.colors.onSurface, 0.10));
            chip.checked = false;
            compare(bg.border.color, ColorScheme.applyAlpha(Theme.colors.onSurface, 0.10));
            compare(chip.effectiveContentColor, ColorScheme.applyAlpha(Theme.colors.onSurface, 0.38));
            verify(!shadow.visible && !state.active);
            mouseClick(chip);
            compare(chip.clicks, 1);
        }
        function test_avatar() {
            chip.variant = "input";
            chip.avatarSource = Qt.resolvedUrl("../data/mcu_seed_image.png");
            tryCompare(chip.background, "radius", 16);
            compare(part("Avatar").width, 24);
            chip.checked = true;
            tryVerify(() => chip.showTick && !part("Avatar"));
            chip.iconName = "folder";
            verify(!chip.valid);
        }
        function test_invalid() {
            for (const props of [{text: " "}, {text: "a\nb"}, {variant: "assist"}, {variant: "input", elevated: true},
                                 {variant: "input", trailingAction: "none"}, {trailingAction: "other"}, {compactMenu: true},
                                 {avatarSource: "portrait.png"}, {trailingAction: "menu", trailingText: ""}]) {
                const invalid = createTemporaryObject(factory, scene, props);
                verify(!invalid.valid && !invalid.visible, JSON.stringify(props));
            }
        }
    }
}
