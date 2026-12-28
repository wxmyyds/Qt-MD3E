import QtQuick
import QtQuick.Layouts
import QtTest
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    id: scene
    width: 540; height: 420
    color: Theme.colors.surfaceContainer
    Component {
        id: sample
        M.ScrollField {
            x: 80; y: 80
            locale: Qt.locale("en_US")
            state: M.ScrollFieldState { itemCount: 60; index: 7 }
            contentDescription: "Seconds, 0 to 59"
            interactionSource: QtObject {
                property bool hovered
                property bool focused
                property bool pressed
            }
        }
    }
    Component {
        id: custom
        Text {
            required property int index
            required property bool selected
            objectName: "unit-" + index
            text: "unit " + index
        }
    }
    TestCase {
        name: "ScrollField"
        when: windowShown
        property var wheel
        function init() {
            mouseMove(scene, 5, 5);
            wheel = createTemporaryObject(sample, scene);
            verify(!!wheel);
        }
        function cleanup() { Theme.reset(); }
        function label(index) { return findChild(wheel, "scrollValue-" + index); }
        function settled(n) {
            tryCompare(wheel.state, "isScrollInProgress", false);
            compare(wheel.state.selectedOption, n);
            compare(wheel.state.targetOption, n);
        }
        function test_state() {
            const s = wheel.state;
            settled(7);
            s.selectedOption = 61; settled(59);
            s.scrollToOption(-2); settled(0);
            s.animateScrollToOption(20);
            verify(s.isScrollInProgress); compare(s.targetOption, 20);
            compare(wheel.Accessible.description, "20");
            tryVerify(() => s.selectedOption > 0 && s.selectedOption < 20);
            s.animateScrollToOption(3); settled(3);
            s.animateScrollToOption(59); s.scrollToOption(4); settled(4);
            s.itemCount = 3; settled(2);
            s.itemCount = 1; settled(0);
            mouseWheel(wheel, 40, 100, 0, -120); settled(0);
            s.itemCount = 0; verify(!wheel.visible);
            s.itemCount = 10; verify(wheel.visible); settled(0);
        }
        function test_geometry() {
            compare(wheel.height, 120); compare(M.ScrollFieldDefaults.scrollFieldHeight, 120); compare(wheel.Layout.minimumHeight, 120);
            compare(wheel.background.radius, 16);
            compare(label(7).text, "07"); compare(label(7).font.pixelSize, 57);
            compare(label(8).font.pixelSize, 45);
            compare(label(8).parent.y - label(7).parent.y, 52);
            for (const [count, width] of [[100,100],[1000,120],[10000,186]]) {
                wheel.state.itemCount = count;
                compare(wheel.Layout.minimumWidth, width);
                verify(wheel.implicitWidth >= width);
            }
            wheel.state.scrollToOption(2027);
            compare(label(2027).text, "2027");
            wheel.locale = Qt.locale("ar_EG"); wheel.state.scrollToOption(3);
            compare(label(3).text[0], wheel.locale.zeroDigit);
        }
        function test_input() {
            const s = wheel.state;
            wheel.height = 120;
            mouseClick(scene, wheel.x + 45, wheel.y - 12); settled(6);
            mouseClick(scene, wheel.x + 45, wheel.y + 132); settled(7);
            mouseWheel(wheel, 50, 60, 0, -60); settled(7);
            mouseWheel(wheel, 50, 60, 0, -60); settled(8);
            s.scrollToOption(59);
            keyClick(Qt.Key_Down); compare(s.targetOption, 0);
            keyClick(Qt.Key_Down); compare(s.targetOption, 1);
            keyClick(Qt.Key_Up); settled(0);
            keyClick(Qt.Key_Up); settled(59);
            verify(wheel.interactionSource.focused);
            verify(findChild(wheel, "scrollFocus").visible);
            mouseClick(wheel); verify(!findChild(wheel, "scrollFocus").visible);
            compare(wheel.Accessible.role, Accessible.SpinBox);
            wheel.Accessible.increaseAction(); settled(0);
            wheel.Accessible.decreaseAction(); settled(59);
        }
        function test_touch() {
            const touch = touchEvent(wheel);
            touch.press(0, wheel, 45, 114).commit();
            for (const y of [85, 50, 20]) touch.move(0, wheel, 45, y).commit();
            tryVerify(() => wheel.state.isScrollInProgress);
            tryCompare(wheel.state, "selectedOption", 9);
            touch.release(0, wheel, 45, 20).commit(); settled(9);
        }
        function test_custom() {
            wheel.contentDescription = null;
            wheel.fieldAccessibilityDescription = i => "unit " + i;
            wheel.field = custom;
            wait(0);
            compare(wheel.Accessible.name, ""); compare(wheel.Accessible.description, "unit 7");
            const next = findChild(wheel, "unit-8");
            verify(next && !next.selected && next.Accessible.ignored);
            mouseClick(wheel, 50, 112); settled(8); verify(next.selected);
            wheel.enabled = false; verify(!next.enabled);
        }
        function test_feedback_data() { return [{tag:"light"},{tag:"dark"}]; }
        function test_feedback(data) {
            Theme.setThemeMode(data.tag);
            compare(wheel.background.color, Theme.colors.surfaceContainerLowest);
            tryCompare(label(7), "color", Theme.colors.onSurface);
            tryCompare(label(6), "color", Theme.colors.outline);
            mouseMove(wheel, 45, 60); tryCompare(wheel.interactionSource, "hovered", true);
            mousePress(wheel, 45, 112); verify(wheel.interactionSource.pressed);
            const next = label(8);
            let intermediate = false;
            next.emphasisChanged.connect(() => { if (next.emphasis > 0 && next.emphasis < 1) intermediate = true; });
            mouseRelease(wheel, 45, 112); settled(8);
            tryCompare(next, "emphasis", 1); verify(intermediate);
            wheel.enabled = false;
            // Text stores RGBA with eight bits per channel.
            compare(next.color.toString(), wheel.colors.disabledSelectedContentColor.toString());
            fuzzyCompare(next.color.a, 0.38, 0.005);
            mouseClick(wheel, 50, 112); settled(8);
            wheel.colors.disabledSelectedContentColor = "tomato";
            verify(Qt.colorEqual(next.color, "tomato"));
            wheel.colors.selectedContentColor = "blue";
            wheel.enabled = true;
            tryVerify(() => Qt.colorEqual(next.color, "blue"));
            mouseClick(wheel, 45, 8); settled(7);
        }
    }
}
