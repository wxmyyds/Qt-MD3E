import QtQuick
import QtQuick.Templates as T
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Color

Rectangle {
    id: scene
    width: 400; height: 390
    color: Theme.colors.surface
    Component {
        id: factory
        Column {
            id: sample
            x: 32; y: 10
            property int choice: 1
            property int requests: 0
            property bool accept: true
            property bool rtl: false
            M.Button { objectName: "before"; onClick: () => {}; Text { text: "Before" } }
            Column {
                LayoutMirroring.enabled: sample.rtl
                LayoutMirroring.childrenInherit: true
                Repeater {
                    model: 4
                    M.RadioButton {
                        required property int index
                        objectName: "option" + index
                        Accessible.name: "Option " + index
                        selected: sample.choice === index
                        enabled: index !== 2
                        onClick: () => {
                            ++sample.requests;
                            if (sample.accept) sample.choice = index;
                        }
                    }
                }
            }
            M.Button { objectName: "after"; onClick: () => {}; Text { text: "After" } }
            T.AbstractButton {
                id: row
                objectName: "row"
                width: 260; height: 48
                hoverEnabled: true
                property int count: 0
                onClicked: ++count
                M.RadioButton {
                    objectName: "passive"
                    anchors.centerIn: parent
                    onClick: null
                    selected: row.count > 0
                    colors.selectedColor: "red"
                    interactionSource: QtObject {
                        property bool hovered: row.hovered
                        property bool focused: row.visualFocus
                        property bool pressed: row.down
                    }
                }
            }
        }
    }
    TestCase {
        name: "RadioButton"
        when: windowShown
        property var sample
        function item(name) { return findChild(sample, name); }
        function option(i) { return item("option" + i); }
        function part(i, name) { return findChild(option(i), "radio" + name); }
        function init() {
            mouseMove(scene, 380, 320);
            sample = createTemporaryObject(factory, scene);
            verify(!!sample);
            tryVerify(() => option(3) && option(3).y === 144);
        }
        function cleanup() { Theme.reset(); }
        function test_tokens_data() { return [{tag:"light"}, {tag:"dark"}]; }
        function test_tokens(data) {
            Theme.setThemeMode(data.tag);
            compare(option(1).width, 48);
            compare(option(1).height, 48);
            compare(part(1,"Ring").width, 20);
            compare(part(1,"Ring").border.width, 2);
            compare(part(1,"Dot").width, 12);
            compare(part(0,"Dot").width, 0);
            compare(part(1,"State").width, 40);
            tryVerify(() => Qt.colorEqual(part(1,"Ring").border.color, Theme.colors.primary));
            tryVerify(() => Qt.colorEqual(part(0,"Ring").border.color, Theme.colors.onSurfaceVariant));
            compare(part(2,"Ring").border.color, ColorScheme.applyAlpha(Theme.colors.onSurface, 0.38));
            const input = part(1,"Input");
            compare(input.Accessible.role, Accessible.RadioButton);
            compare(input.Accessible.name, "Option 1");
            verify(input.Accessible.checkable && input.Accessible.checked);
            option(1).enabled = false;
            compare(part(1,"Ring").border.color, part(2,"Ring").border.color);
            mouseClick(option(1)); compare(sample.requests, 0);
            option(1).colors.disabledSelectedColor = "red";
            verify(Qt.colorEqual(part(1,"Ring").border.color, "red"));
            sample.choice = 0;
            compare(part(1,"Ring").border.color, part(2,"Ring").border.color);
            option(1).enabled = true;
            compare(part(1,"Ring").border.color, Theme.colors.onSurfaceVariant);
        }
        function test_controlled() {
            sample.accept = false;
            mouseClick(option(0), 2, 2);
            compare(sample.requests, 1);
            verify(!option(0).selected && option(1).selected);
            sample.accept = true;
            mouseClick(option(0));
            compare(sample.choice, 0);
            verify(part(0,"Input").Accessible.checked && !part(1,"Input").Accessible.checked);
            verify(!part(0,"Focus").visible);
            mouseClick(option(0)); compare(sample.choice, 0);
            mousePress(option(1)); mouseMove(scene, 350, 250); mouseRelease(scene, 350, 250);
            compare(sample.choice, 0);
        }
        function test_keyboard() {
            item("before").forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab);
            verify(option(1).activeFocus && part(1,"Focus").visible);
            compare(part(1,"Focus").width, 30);
            compare(part(1,"Focus").border.width, 3);
            compare(part(1,"State").activeOpacity, 0.1);
            keyClick(Qt.Key_Space); compare(sample.requests, 0);
            keyClick(Qt.Key_Down); compare(sample.choice, 3);
            keyClick(Qt.Key_Right); compare(sample.choice, 0);
            keyClick(Qt.Key_Up); compare(sample.choice, 3);
            sample.rtl = true;
            keyClick(Qt.Key_Left); compare(sample.choice, 0);
            option(1).visible = false;
            keyClick(Qt.Key_Down); compare(sample.choice, 3);
            keyClick(Qt.Key_Tab); verify(item("after").activeFocus);
            keyClick(Qt.Key_Backtab, Qt.ShiftModifier); verify(option(3).activeFocus);
            keyClick(Qt.Key_Backtab, Qt.ShiftModifier); verify(item("before").activeFocus);
        }
        function test_emptyGroup() {
            sample.choice = -1;
            item("before").forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab); verify(option(0).activeFocus);
            keyClick(Qt.Key_Tab); verify(item("after").activeFocus);
            keyClick(Qt.Key_Backtab, Qt.ShiftModifier); verify(option(3).activeFocus);
            compare(sample.choice, -1);
            keyClick(Qt.Key_Space); compare(sample.choice, 3);
        }
        function test_feedback() {
            const source = item("passive").interactionSource;
            option(0).interactionSource = source;
            const layer = part(0,"State"), ripple = part(0,"Ripple");
            mouseMove(option(0), 20, 20);
            tryVerify(() => source.hovered && layer.activeState === "hovered");
            compare(layer.activeOpacity, 0.08);
            mousePress(option(0), 5, 5);
            verify(source.pressed && ripple.active && !layer.visible && !ripple.bounded);
            compare(ripple.color, Theme.colors.primary);
            compare(ripple.centerX, 24); compare(ripple.radius, 20);
            tryVerify(() => ripple.progress > 0 && ripple.progress < 1);
            mouseRelease(option(0), 5, 5);
            tryCompare(ripple, "active", false);
            mousePress(option(0)); compare(ripple.color, Theme.colors.onSurface);
            option(0).enabled = false;
            verify(!ripple.active && !source.pressed);
            mouseRelease(option(0)); option(0).enabled = true;
            mouseClick(option(0)); verify(ripple.active);
        }
        function test_motion() {
            const dot = part(0,"Dot"), old = part(1,"Dot");
            sample.choice = 0;
            tryVerify(() => dot.width > 0 && dot.width < 12 && old.width > 0 && old.width < 12);
            sample.choice = 3; sample.choice = 1;
            tryCompare(dot, "width", 0); tryCompare(old, "width", 12);
            sample.visible = false; sample.choice = 0; sample.visible = true;
            compare(dot.width, 12); compare(old.width, 0);
            sample.choice = 3; tryCompare(part(3,"Dot"), "width", 12);
        }
        function test_parentInput() {
            const passive = item("passive"), row = item("row");
            compare(passive.width, 24);
            verify(findChild(passive, "radioInput").Accessible.ignored);
            mousePress(passive);
            verify(row.down && findChild(passive, "radioRipple").active);
            mouseRelease(passive);
            compare(row.count, 1);
            tryVerify(() => Qt.colorEqual(findChild(passive, "radioRing").border.color, "red"));
            mouseClick(row, 4, 4); compare(row.count, 2);
        }
    }
}
