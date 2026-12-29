import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Icons

Item {
    width: 400; height: 200
    Item { id: pane; anchors.fill: parent }
    Component {
        id: toggleBtn
        M.ToggleButton {
            id: tb
            property bool stateVal: false
            property int count: 0
            checked: stateVal
            onCheckedChange: v => { ++tb.count; tb.stateVal = v; }
            Text { text: "Save" }
        }
    }
    Component {
        id: iconToggleBtn
        M.FilledIconToggleButton {
            id: itb
            property bool stateVal: false
            property int count: 0
            checked: stateVal
            onCheckedChange: v => { ++itb.count; itb.stateVal = v; }
            MaterialSymbol { text: "save" }
        }
    }

    TestCase {
        name: "ButtonInput"
        when: windowShown
        property bool allow: true

        function cleanup() {
            pane.visible = true;
            allow = true;
        }

        function test_interrupt_data() {
            const cases = [];
            for (const [tag, type] of [["button", toggleBtn], ["icon", iconToggleBtn]]) {
                for (const mode of ["hide", "parent", "disable"]) {
                    for (const hold of [true, false]) {
                        cases.push({ tag: tag + "-" + mode + (hold ? "-hold" : ""), type, mode, hold });
                    }
                }
            }
            return cases;
        }

        function test_interrupt(data) {
            const b = createTemporaryObject(data.type, pane);
            b.enabled = Qt.binding(() => allow);
            b.forceActiveFocus(Qt.TabFocusReason);
            verify(b.activeFocus);
            if (data.hold) {
                keyPress(Qt.Key_Space);
                verify(b.down);
            }
            switch (data.mode) {
            case "hide": b.visible = false; break;
            case "parent": pane.visible = false; break;
            case "disable": allow = false; break;
            }
            verify(!b.activeFocus, "focus retained");
            verify(!b.down, "press retained");
            pane.visible = true;
            if (data.mode === "hide") b.visible = true;
            allow = true;
            if (data.hold) keyRelease(Qt.Key_Space);
            compare(b.count, 0);
            verify(!b.checked);

            b.forceActiveFocus(Qt.TabFocusReason);
            keyPress(Qt.Key_Space);
            verify(b.down);
            keyRelease(Qt.Key_Space);
            compare(b.count, 1);
            verify(b.checked);
        }
    }
}
