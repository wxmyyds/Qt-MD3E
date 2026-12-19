import QtQuick
import QtTest
import MD3E.Components

Item {
    width: 400
    height: 200
    Item { id: pane; anchors.fill: parent }
    Component { id: button; Button { text: "Save"; checkable: true } }
    Component { id: icon; IconButton { text: "Save"; iconName: "save"; checkable: true } }
    SignalSpy { id: clicks; signalName: "clicked" }

    TestCase {
        name: "ButtonInput"
        when: windowShown
        property bool allow: true

        function cleanup() {
            pane.visible = true;
            allow = true;
            clicks.target = null;
            clicks.clear();
        }

        function test_interrupt_data() {
            const cases = [];
            for (const type of [button, icon]) {
                for (const mode of ["hide", "parent", "invalid", "forcedVisible", "disable"]) {
                    for (const hold of [true, false]) {
                        cases.push({tag: (type === button ? "button-" : "icon-") + mode + (hold ? "-hold" : ""),
                                    type: type, mode: mode, hold: hold});
                    }
                }
            }
            return cases;
        }

        function test_interrupt(data) {
            const b = createTemporaryObject(data.type, pane);
            b.enabled = Qt.binding(() => allow);
            clicks.target = b;
            b.forceActiveFocus(Qt.TabFocusReason);
            verify(b.activeFocus);
            if (data.hold) {
                keyPress(Qt.Key_Space);
                verify(b.pressed && b.down);
            }
            switch (data.mode) {
            case "hide": b.visible = false; break;
            case "parent": pane.visible = false; break;
            case "invalid": b.text = ""; break;
            case "forcedVisible": b.visible = true; b.text = ""; break;
            case "disable": allow = false; break;
            }
            verify(!b.activeFocus, "focus retained");
            verify(!b.pressed && !b.down, "press retained");
            const ripple = findChild(b, data.type === button ? "buttonRipple" : "iconButtonRipple");
            verify(!ripple.active);
            if (!data.hold) {
                if (data.mode === "forcedVisible") {
                    verify(b.visible && !b.enabled);
                    mouseClick(b);
                }
                b.forceActiveFocus(Qt.TabFocusReason);
                verify(!b.activeFocus);
                for (const key of [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter])
                    keyClick(key);
            }
            pane.visible = true;
            if (!b.valid)
                allow = false;
            b.text = "Save";
            compare(b.enabled, allow);
            if (data.mode === "hide")
                b.visible = true;
            allow = true;
            if (data.hold)
                keyRelease(Qt.Key_Space);
            compare(clicks.count, 0);
            verify(!b.checked);
            allow = false;
            verify(!b.enabled);
            allow = true;
            b.forceActiveFocus(Qt.TabFocusReason);
            keyPress(Qt.Key_Space);
            verify(b.pressed && b.down);
            keyRelease(Qt.Key_Space);
            compare(clicks.count, 1);
            verify(b.checked);
        }
    }
}
