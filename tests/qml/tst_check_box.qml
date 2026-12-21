import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Color

Item {
    id: scene
    width: 420
    height: 240
    M.CheckBox { id: before; text: "Before" }
    Component {
        id: factory
        M.CheckBox {
            x: 60; y: 80
            text: "Notify me"
            property int clicks: 0
            property int toggles: 0
            onClicked: ++clicks
            onToggled: ++toggles
        }
    }
    TestCase {
        name: "CheckBox"
        when: windowShown
        property var box
        function part(name) { return findChild(box, "checkBox" + name); }
        function init() {
            mouseMove(scene, 390, 210);
            box = createTemporaryObject(factory, scene);
            verify(box !== null);
        }
        function cleanup() { Theme.reset(); }
        function test_target() {
            verify(box.valid && !box.tristate && !box.checked);
            compare(box.height, 48);
            compare(box.indicator.width, 48);
            compare(box.contentItem.x, 48);
            compare(box.font.pixelSize, Typography.bodyLarge.pixelSize);
            compare(box.Accessible.name, box.text);
            compare(box.Accessible.role, Accessible.CheckBox);
            verify(box.Accessible.checkable);
            compare(part("State").width, 40);
            compare(part("Container").width, 18);
            compare(part("Container").radius, 2);
            compare(part("Container").border.width, 2);
            mouseClick(box, box.width - 6, 24);
            verify(box.checked && box.Accessible.checked && !box.visualFocus);
            mouseClick(box, 2, 2);
            compare(box.checkState, Qt.Unchecked);
            compare(box.toggles, 2);
            compare(box.clicks, 2);
        }
        function test_standalone() {
            box.text = "";
            verify(!box.valid && !box.visible);
            box.Accessible.name = "Receive updates";
            verify(box.valid && box.visible);
            compare(box.width, 48);
            mouseClick(box);
            verify(box.checked);
            box.Accessible.name = "   ";
            verify(!box.visible && !box.activeFocus);
        }
        function test_keyboard() {
            before.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab);
            tryVerify(() => box.visualFocus && part("Focus").visible);
            compare(part("Focus").border.color, Theme.colors.secondary);
            compare(part("Focus").border.width, 3);
            compare(part("Focus").width, 50);
            compare(part("State").activeState, "focused");
            keyPress(Qt.Key_Space);
            verify(box.down && part("Ripple").active);
            keyRelease(Qt.Key_Space);
            verify(box.checked);
            keyClick(Qt.Key_Return);
            verify(!box.checked);
            keyClick(Qt.Key_Enter);
            compare(box.clicks, 3);
            compare(box.toggles, 3);
            keyClick(Qt.Key_Backtab, Qt.ShiftModifier);
            verify(before.activeFocus && !part("Focus").visible);
            box.enabled = false;
            keyClick(Qt.Key_Tab);
            verify(!box.activeFocus);
        }
        function test_mixed() {
            box.tristate = true;
            box.checkState = Qt.PartiallyChecked;
            verify(box.selected && !box.checked && box.Accessible.checkStateMixed);
            tryCompare(part("Mark"), "tick", 0);
            compare(part("Container").border.width, 0);
            mouseClick(box, 24, 24);
            compare(box.checkState, Qt.Checked);
            verify(!box.Accessible.checkStateMixed && box.Accessible.checked);
            tryCompare(part("Mark"), "tick", 1);
            box.click();
            compare(box.checkState, Qt.Unchecked);
            box.click();
            compare(box.checkState, Qt.Checked);
            compare(box.clicks, 3);
            box.nextCheckState = () => Qt.PartiallyChecked;
            box.click();
            compare(box.checkState, Qt.PartiallyChecked);
        }
        function test_feedback_data() {
            return [{tag: "light", dark: false}, {tag: "dark", dark: true}];
        }
        function test_feedback(data) {
            Theme.setDark(data.dark);
            const surface = part("Container"), state = part("State"), ripple = part("Ripple");
            compare(surface.border.color, Theme.colors.onSurfaceVariant);
            mouseMove(box, box.width - 4, 24);
            tryCompare(state, "activeState", "hovered");
            compare(state.activeColor, Theme.colors.onSurface);
            compare(state.activeOpacity, 0.08);
            compare(surface.border.color, Theme.colors.onSurface);
            verify(!part("Focus").visible);
            mousePress(box, box.width - 4, 24);
            verify(ripple.active && !state.visible);
            compare(ripple.color, Theme.colors.primary);
            compare(ripple.centerX, 20);
            compare(ripple.shapeRadius, 20);
            mouseRelease(box, box.width - 4, 24);
            tryCompare(ripple, "active", false);
            compare(state.activeColor, Theme.colors.primary);
            compare(ripple.color, Theme.colors.onSurface);
            compare(surface.color, Theme.colors.primary);
            compare(part("Mark").stroke, Theme.colors.onPrimary);
            box.error = true;
            tryCompare(surface, "color", Theme.colors.error);
            compare(part("Mark").stroke, Theme.colors.onError);
            compare(box.contentItem.color, Theme.colors.onSurface);
            compare(state.activeColor, Theme.colors.error);
            compare(ripple.color, Theme.colors.error);
            box.enabled = false;
            const disabled = ColorScheme.applyAlpha(Theme.colors.onSurface, 0.38);
            compare(surface.color, disabled);
            compare(part("Mark").stroke, Theme.colors.surface);
            // Text stores the label color at 8 bits per channel.
            compare(box.contentItem.color.toString(), disabled.toString());
            mouseClick(box);
            verify(box.checked && !ripple.active && !state.active);
            box.checked = false;
            compare(surface.border.color, disabled);
            box.enabled = true;
            compare(surface.border.color, Theme.colors.error);
        }
        function test_rtlAndOverrides() {
            box.LayoutMirroring.enabled = true;
            box.width = 220;
            compare(box.indicator.x, 172);
            compare(box.contentItem.x, 0);
            compare(box.contentItem.width, 172);
            compare(box.contentItem.effectiveHorizontalAlignment, Text.AlignRight);
            box.containerColor = "#8e2341";
            box.markColor = "#c2ffcd";
            mouseClick(box, 145, 24);
            tryCompare(part("Container"), "color", box.containerColor);
            compare(part("Mark").stroke, box.markColor);
        }
        function test_cancellation() {
            box.forceActiveFocus(Qt.TabFocusReason);
            keyPress(Qt.Key_Space);
            box.visible = false;
            keyRelease(Qt.Key_Space);
            verify(!box.activeFocus && !box.down && !part("Ripple").active);
            compare(box.clicks, 0);
            box.visible = true;
            mousePress(box, 24, 24);
            mouseMove(scene, 360, 200);
            mouseRelease(scene, 360, 200);
            compare(box.clicks, 0);
        }
    }
}
