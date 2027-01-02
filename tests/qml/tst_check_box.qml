import QtQuick
import QtQuick.Templates as T
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Color

Rectangle {
    id: scene
    width: 420; height: 320
    color: Theme.colors.surface

    Component {
        id: factory
        Column {
            id: sample
            x: 32; y: 16
            property bool checkedState: false
            property int triState: M.ToggleableState.Off
            property int clicks: 0
            property int triClicks: 0
            property bool accept: true

            M.Button { objectName: "before"; onClick: () => {}; Text { text: "Before" } }

            M.Checkbox {
                id: box
                objectName: "box"
                Accessible.name: "Notify me"
                checked: sample.checkedState
                onCheckedChange: v => {
                    ++sample.clicks;
                    if (sample.accept) sample.checkedState = v;
                }
                interactionSource: QtObject {
                    property bool hovered: false
                    property bool focused: false
                    property bool pressed: false
                }
            }

            M.TriStateCheckbox {
                id: tri
                objectName: "tri"
                Accessible.name: "Select all"
                state: sample.triState
                onClick: () => {
                    ++sample.triClicks;
                    if (!sample.accept) return;
                    sample.triState = sample.triState === M.ToggleableState.Off
                        ? M.ToggleableState.Indeterminate
                        : sample.triState === M.ToggleableState.Indeterminate
                        ? M.ToggleableState.On : M.ToggleableState.Off;
                }
            }

            T.AbstractButton {
                id: row
                objectName: "row"
                width: 240; height: 48
                hoverEnabled: true
                property bool val: false
                onClicked: val = !val
                M.Checkbox {
                    objectName: "passive"
                    anchors.centerIn: parent
                    checked: row.val
                    onCheckedChange: null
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
        name: "Checkbox"
        when: windowShown
        property var sample

        function item(name) { return findChild(sample, name); }
        function part(target, name) { return findChild(target, "checkbox" + name); }

        function init() {
            mouseMove(scene, 400, 300);
            sample = createTemporaryObject(factory, scene);
            verify(!!sample);
        }
        function cleanup() { Theme.reset(); }

        function test_defaultsAndGeometry_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_defaultsAndGeometry(data) {
            Theme.setThemeMode(data.tag);
            const box = item("box");
            compare(box.width, 48);
            compare(box.height, 48);
            const c = part(box, "Box");
            compare(c.width, 18);
            compare(c.height, 18);
            compare(c.radius, 2);
            compare(c.border.width, 2);
            compare(c.border.color, Theme.colors.onSurfaceVariant);
            compare(part(box, "State").width, 40);
            const input = part(box, "Input");
            compare(input.Accessible.role, Accessible.CheckBox);
            compare(input.Accessible.name, "Notify me");
            verify(!input.Accessible.checked);
        }

        function test_disableOnRelease() {
            const box = item("box"), source = box.interactionSource;
            const disable = () => { if (!source.pressed) box.enabled = false; };
            source.pressedChanged.connect(disable);
            mouseClick(box);
            verify(!box.enabled && !box.checked);
            compare(sample.clicks, 0);
            source.pressedChanged.disconnect(disable);
            box.enabled = true;
            mouseClick(box);
            compare(sample.clicks, 1);
        }

        function test_controlledUnidirectional() {
            const box = item("box");
            sample.accept = false;
            mouseClick(box);
            compare(sample.clicks, 1);
            verify(!box.checked);
            sample.accept = true;
            mouseClick(box);
            compare(sample.clicks, 2);
            verify(box.checked);
            tryVerify(() => Qt.colorEqual(part(box, "Box").color, Theme.colors.primary));
        }

        function test_triState() {
            const tri = item("tri");
            const input = part(tri, "Input");
            compare(tri.state, M.ToggleableState.Off);
            verify(!input.Accessible.checked && !input.Accessible.checkStateMixed);
            mouseClick(tri);
            compare(tri.state, M.ToggleableState.Indeterminate);
            verify(input.Accessible.checkStateMixed);
            mouseClick(tri);
            compare(tri.state, M.ToggleableState.On);
            verify(input.Accessible.checked && !input.Accessible.checkStateMixed);
            mouseClick(tri);
            compare(tri.state, M.ToggleableState.Off);
        }

        function test_feedbackAndColors() {
            const box = item("box");
            const state = part(box, "State"), ripple = part(box, "Ripple");
            mouseMove(box, 24, 24);
            tryVerify(() => box.interactionSource.hovered && state.activeState === "hovered");
            compare(state.activeOpacity, 0.08);
            mousePress(box, 24, 24);
            verify(box.interactionSource.pressed && ripple.active && !ripple.bounded);
            mouseRelease(box, 24, 24);
            verify(box.checked);
            tryCompare(ripple, "active", false);

            const custom = M.CheckboxDefaults.colors({ checkedBoxColor: "#ff0000", checkedCheckmarkColor: "#00ff00" });
            verify(custom instanceof M.CheckboxColors);
            const copied = custom.copy({ uncheckedBorderColor: "#0000ff" });
            box.colors = copied;
            tryVerify(() => Qt.colorEqual(part(box, "Box").color, "#ff0000"));
            sample.checkedState = false;
            tryVerify(() => Qt.colorEqual(part(box, "Box").border.color, "#0000ff"));

            box.enabled = false;
            const prev = sample.clicks;
            mouseClick(box);
            compare(sample.clicks, prev);
        }

        function test_passive() {
            const passive = item("passive"), row = item("row");
            compare(passive.width, 22);
            verify(part(passive, "Input").Accessible.ignored);
            mouseClick(row, 10, 24);
            verify(row.val && passive.checked);
        }
    }
}
