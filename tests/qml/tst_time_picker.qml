import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    id: scene
    width: 720; height: 600; color: Theme.colors.surfaceContainerHigh
    Component {
        id: factory
        M.TimePicker {
            anchors.centerIn: parent
            locale: Qt.locale("en_US")
            time: "19:05"
            property int commits: 0
            property int cancels: 0
            onAccepted: ++commits
            onRejected: ++cancels
        }
    }
    TestCase {
        name: "TimePicker"
        when: windowShown
        property var picker
        function init() { picker = createTemporaryObject(factory, scene); verify(picker.valid); }
        function cleanup() {
            if (picker.modal) { picker.reject(); closed(); }
            Theme.reset();
        }
        function get(name) {
            const item = findChild(scene.Window.window.contentItem, "time" + name);
            verify(!!item, name);
            return item;
        }
        function open(mode) {
            picker.modal = true; picker.variant = mode; picker.open();
            tryCompare(picker, "opened", true);
            compare(get("Panel").mode, mode);
        }
        function closed() { tryVerify(() => !findChild(scene.Window.window.contentItem, "timePanel")); }
        function type(field, s) {
            field.forceActiveFocus(Qt.TabFocusReason); field.selectAll();
            for (const c of s) keyClick(c);
            compare(field.text, s);
        }
        function test_valid() {
            for (const t of ["", "9:30", "24:00", "23:60", "12:05:00", "12:60", "12:ab"]) {
                picker.time = t; verify(!picker.valid);
            }
            picker.time = "00:00"; verify(picker.valid);
            picker.variant = "dial"; verify(!picker.valid);
            picker.modal = true; verify(picker.valid);
            picker.enabled = false; picker.open(); verify(!picker.opened);
            picker.hourCycle = "other"; verify(!picker.valid);
        }
        function test_period() {
            verify(picker.twelve); compare(get("Hour").value, 7);
            compare(get("AM").Accessible.role, Accessible.RadioButton);
            verify(get("PM").Accessible.checked);
            picker.time = "00:00"; compare(get("Hour").value, 12);
            mouseClick(get("PM")); compare(picker.time, "12:00");
            keyClick(Qt.Key_Up); compare(picker.time, "00:00");
            compare(picker.commits, 2);
            picker.locale = Qt.locale("zh_CN"); verify(!picker.twelve && !get("PM").visible);
            picker.hourCycle = "h12"; verify(get("AM").visible);
        }
        function test_periodLabels() {
            picker.locale = Qt.locale("zh_CN");
            picker.hourCycle = "h12";
            for (const mode of ["scroll", "input", "dial"]) {
                if (mode === "dial") open(mode);
                else picker.variant = mode;
                compare(get("Panel").mode, mode);
                for (const label of ["AM", "PM"]) {
                    const button = get(label);
                    verify(button.visible);
                    compare(button.contentItem.text, label);
                    compare(button.Accessible.name, label);
                }
            }
        }
        function test_scroll() {
            picker.hourCycle = "h24"; picker.time = "23:59";
            const h = get("Hour"), m = get("Minute");
            compare(h.height, 148); compare(h.width, 100); compare(h.Accessible.role, Accessible.SpinBox);
            mouseClick(h, 50, 130);
            tryVerify(() => h.position > 23 && h.position < 24);
            compare(picker.commits, 0); tryCompare(picker, "time", "00:59");
            mouseWheel(m, 50, 50, 0, -120); tryCompare(picker, "time", "00:00");
            h.forceActiveFocus(Qt.TabFocusReason); keyClick(Qt.Key_Up); tryCompare(picker, "time", "23:00");
            keyClick(Qt.Key_Right); verify(m.activeFocus); keyClick(Qt.Key_Down); tryCompare(picker, "time", "23:01");
            compare(picker.commits, 4);
        }
        function test_interruptInlineScroll() {
            const h = get("Hour"), m = get("Minute");
            for (const prop of ["enabled", "visible"]) {
                mouseClick(h, 50, 130);
                mouseWheel(m, 50, 50, 0, -120);
                verify(h.moving && m.moving);
                picker[prop] = false;
                if (prop === "enabled") h.Accessible.increaseAction();
                verify(!h.moving && !m.moving);
                picker[prop] = true;
                compare(h.position, 7); compare(m.position, 5);
                compare(picker.time, "19:05"); compare(picker.commits, 0);
            }
            mouseClick(h, 50, 130);
            picker.variant = "input";
            picker.variant = "scroll";
            compare(h.position, 7); compare(picker.commits, 0);
            mouseClick(h, 50, 130);
            tryCompare(picker, "time", "20:05");
            compare(picker.commits, 1);
        }
        function test_touch() {
            const m = get("Minute"), touch = touchEvent(m);
            touch.press(0, m, 50, 120).commit();
            for (const y of [100, 80, 60, 30, 16]) { touch.move(0, m, 50, y).commit(); wait(16); }
            compare(picker.commits, 0);
            touch.release(0, m, 50, 16).commit();
            tryCompare(picker, "time", "19:07"); compare(picker.commits, 1);
        }
        function test_input() {
            picker.variant = "input"; picker.hourCycle = "h24";
            const h = get("HourEdit"), m = get("MinuteEdit");
            type(m, "30"); compare(picker.time, "19:30");
            type(h, "08"); compare(picker.time, "08:30");
            keyClick(Qt.Key_Return); verify(m.activeFocus);
            mouseClick(get("Switch")); compare(get("Panel").mode, "scroll");
            compare(get("Hour").position, 8); compare(get("Minute").position, 30);
        }
        function test_minuteReturn() {
            picker.variant = "input";
            const h = get("HourEdit"), m = get("MinuteEdit");
            type(h, "08"); keyClick(Qt.Key_Return); verify(m.activeFocus);
            type(m, "60"); keyClick(Qt.Key_Return);
            verify(m.activeFocus && get("Error").visible);
            type(m, "7"); compare(picker.time, "20:07");
            const commits = picker.commits;
            keyClick(Qt.Key_Return);
            compare(m.text, "07"); verify(!m.activeFocus && !m.cursorVisible);
            verify(!get("Minute").selected); compare(picker.commits, commits);
            mouseClick(m); verify(m.activeFocus);

            open("input");
            type(get("MinuteEdit"), "23"); keyClick(Qt.Key_Enter);
            closed(); compare(picker.time, "20:23"); compare(picker.commits, commits + 1);
        }
        function test_invalidInput() {
            open("input"); const p = get("Panel"); compare(p.width, 304); compare(p.height, 200);
            const h = get("HourEdit"); type(h, "00");
            verify(get("Error").visible && !get("Confirm").enabled && !get("Switch").enabled);
            picker.accept(); verify(picker.opened); compare(picker.time, "19:05");
            type(h, "12"); type(get("MinuteEdit"), "60"); verify(!p.ready);
            type(get("MinuteEdit"), "59"); mouseClick(get("AM"));
            picker.accept(); closed(); compare(picker.time, "00:59"); compare(picker.commits, 1);
        }
        function test_dial() {
            open("dial"); const p = get("Panel"), dial = get("Dial");
            compare(p.width, 304); compare(p.height, 472); compare(dial.width, 256);
            verify(get("Track").antialiasing);
            verify(get("Hour").activeFocus && !get("Hour").visualFocus);
            mouseClick(dial, 230, 128); compare(p.hour, 15); verify(!p.hours);
            mouseClick(dial, 139, 26); compare(p.minute, 0);
            mouseClick(dial, 170, 35); compare(p.minute, 5);
            mousePress(dial, 180, 39); mouseMove(dial, 139, 26); mouseRelease(dial, 139, 26);
            compare(p.minute, 1); compare(picker.time, "19:05");
            mouseClick(get("Hour")); verify(p.hours);
            mouseClick(get("Switch")); tryVerify(() => p.height > 200 && p.height < 472);
            tryCompare(p, "height", 200); compare(get("HourEdit").text, "03");
            mouseClick(get("Switch")); tryCompare(p, "height", 472);
            compare(p.result, "15:01"); picker.accept(); closed(); compare(picker.time, "15:01");
        }
        function test_rings() {
            picker.hourCycle = "h24"; open("dial");
            const dial = get("Dial"), p = get("Panel");
            verify(!get("AM").visible);
            mouseClick(dial, 128, 74); compare(p.hour, 12);
            mouseClick(get("Hour")); mouseClick(dial, 128, 26); compare(p.hour, 0);
            mouseClick(get("Hour")); mousePress(dial, 230, 128); mouseMove(dial, 74, 128); mouseRelease(dial, 74, 128);
            compare(p.hour, 21); verify(!p.hours);
            mouseClick(dial, 26, 128); compare(p.minute, 45);
            keyClick(Qt.Key_Escape); closed(); compare(picker.time, "19:05"); compare(picker.cancels, 1);
            open("dial"); compare(get("Panel").result, "19:05");
            mouseClick(scene, 5, 5); closed(); compare(picker.cancels, 2);
        }
        function test_resize() {
            const win = scene.Window.window;
            const w = win.width, h = win.height;
            try {
                win.width = 920; win.height = 520;
                open("dial");
                const panel = get("Panel"), dial = get("Dial");
                compare(panel.width, 572); compare(panel.height, 376);
                mouseClick(dial, 230, 128); compare(panel.result, "15:05");
                mouseClick(get("Switch"));
                verify(!dial.visible);
                tryCompare(panel, "height", 200);
                mouseClick(get("Switch"));
                tryVerify(() => panel.height > 200 && panel.height < 376);
                verify(get("AM").y + get("AM").height <= get("Switch").y);
                tryCompare(panel, "height", 376);
                verify(dial.visible && dial.x > get("Minute").x + get("Minute").width);
                win.height = 320;
                tryCompare(panel, "mode", "input");
                tryCompare(panel, "height", 200);
                compare(get("HourEdit").text, "03");
                verify(!get("Switch").visible);
                tryVerify(() => get("HourEdit").activeFocus);
                keyClick(Qt.Key_Tab);
                verify(get("MinuteEdit").activeFocus);
                win.width = w; win.height = h;
                tryCompare(panel, "height", 472);
                compare(panel.result, "15:05");
            } finally { win.width = w; win.height = h; }
        }
        function test_keys() {
            open("dial"); const dial = get("Dial"), p = get("Panel");
            keyClick(Qt.Key_Return); verify(dial.visualFocus); compare(dial.cursor, 0);
            keyClick(Qt.Key_Left); compare(dial.cursor, 11); keyClick(Qt.Key_Space);
            compare(p.hour, 23); compare(dial.cursor, 0);
            keyClick(Qt.Key_Up); keyClick(Qt.Key_Return); compare(p.minute, 59);
            verify(get("Minute").activeFocus); compare(picker.commits, 0);
        }
        function test_style_data() { return [{tag: "light", rtl: false}, {tag: "dark", rtl: true}]; }
        function test_style(data) {
            Theme.setThemeMode(data.tag); picker.LayoutMirroring.enabled = data.rtl;
            const h = get("Hour"), m = get("Minute");
            compare(h.x > m.x, data.rtl); compare(h.background.color, Theme.colors.surfaceContainerLowest);
            picker.width = 360; compare(h.width, m.width); verify(h.width > 100);
            picker.fieldColor = "tomato"; compare(h.background.color, picker.fieldColor);
            picker.enabled = false; mouseClick(h, 50, 120); wait(200); compare(picker.commits, 0);
        }
    }
}
