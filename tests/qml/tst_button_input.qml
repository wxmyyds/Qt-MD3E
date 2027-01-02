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

        Component {
            id: action
            M.Button {
                id: button
                property int clicks: 0
                property int cancels: 0
                onClick: () => ++button.clicks
                onCanceled: ++cancels
            }
        }

        function test_cancelDuringPointerSetup() {
            const b = createTemporaryObject(action, pane);
            b.pressXChanged.connect(() => b.enabled = false);
            mousePress(b);
            mouseRelease(b);
            compare(b.cancels, 1);
            verify(!b.pressed && !b.down);
            compare(b.clicks, 0);
            b.enabled = true;
            mouseClick(b);
            compare(b.clicks, 1);
        }

        function test_reentrantCancellation() {
            const b = createTemporaryObject(action, pane);
            b.pressedChanged.connect(() => {
                if (b.pressed && !b.cancels)
                    b.enabled = false;
            });
            b.click();
            compare(b.cancels, 1);
            compare(b.clicks, 0);
            verify(!b.down);
            b.enabled = true;
            b.cancels = 0;
            b.canceled.connect(() => {
                b.enabled = true;
                b.animateClick();
            });
            b.click();
            compare(b.cancels, 1);
            verify(b.down);
            compare(b.clicks, 0);
            tryCompare(b, "clicks", 1);
            verify(!b.down);
        }

        function test_destroyFocusedInput() {
            for (const type of [action, toggleBtn, iconToggleBtn]) {
                const b = type.createObject(pane);
                b.forceActiveFocus(Qt.TabFocusReason);
                verify(b.visualFocus);
                keyPress(Qt.Key_Space);
                verify(b.down);
                b.destroy();
                tryCompare(pane.children, "length", 0);
                keyRelease(Qt.Key_Space);
            }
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
