import QtQuick
import QtTest
import MD3E.Theme
import QtMD3E.Gallery

Item {
    width: 900; height: 560
    Gallery { id: gallery; anchors.fill: parent; currentId: "TimePicker" }
    TestCase {
        name: "GalleryTimePicker"
        when: windowShown

        function get(name) {
            const obj = findChild(gallery.Window.window.contentItem, name);
            verify(!!obj, name);
            return obj;
        }
        function openModal(mode) {
            const picker = get("currentTimePicker");
            verify(picker.valid && picker.modal && get("openTimePicker").visible);
            mouseClick(get("openTimePicker"));
            tryCompare(picker, "opened", true);
            compare(get("timePanel").mode, mode);
            const confirm = get("timeConfirm"), win = gallery.Window.window.contentItem;
            verify(confirm.mapToItem(win, 0, confirm.height).y <= win.height);
        }
        function waitClosed() {
            tryVerify(() => !findChild(gallery.Window.window.contentItem, "timePanel")?.visible);
            verify(!get("currentTimePicker").opened);
        }
        function cleanup() {
            Theme.reset();
        }
        function dragField(field, direction) {
            const start = field.height / 2 + direction * 52;
            mousePress(field, 50, start);
            for (let i = 1; i <= 8; ++i)
                mouseMove(field, 50, start - direction * i * 13, 16, Qt.LeftButton);
            verify(field.moving);
            mouseRelease(field, 50, start - direction * 104);
        }
        function test_preview() {
            verify(gallery.pages.some(page => page.id === "TimePicker"));
            const picker = get("currentTimePicker"), result = get("timeResult");
            const page = get("componentPage");
            tryVerify(() => picker.visible && picker.valid && picker.width > 0);
            verify(!picker.modal && !get("openTimePicker").visible);
            compare(get("timePanel").mode, "scroll");
            compare(picker.hourCycle, "auto");
            compare(picker.time, "19:05");
            for (const mode of ["light", "dark"]) {
                Theme.setThemeMode(mode);
                compare(Theme.dark, mode === "dark");
                compare(result.color, Theme.colors.onSurface);
                tryVerify(() => picker.mapToItem(page, 0, 0).x >= 0
                    && picker.mapToItem(page, picker.width, 0).x <= page.availableWidth + 1);
            }

            // Exercise the real ScrollView: it must not take over a field drag.
            const hour = get("timeHour"), minuteField = get("timeMinute");
            dragField(hour, 1); tryCompare(picker, "time", "21:05");
            dragField(minuteField, -1); tryCompare(picker, "time", "21:03");
            mouseWheel(hour, 50, 74, 0, 240); tryCompare(picker, "time", "19:03");
            mouseWheel(minuteField, 50, 74, 0, -240); tryCompare(picker, "time", "19:05");
            compare(page.contentItem.contentY, 0);

            get("time-english").click();
            compare(picker.locale.name, "en_US");
            get("time-h24").click();
            get("time-input").click();
            compare(picker.hourCycle, "h24");
            tryCompare(get("timePanel"), "mode", "input");
            compare(get("timeHourEdit").text, "19");
            const minute = get("timeMinuteEdit");
            minute.forceActiveFocus();
            minute.selectAll();
            keyClick(Qt.Key_3);
            keyClick(Qt.Key_0);
            tryCompare(picker, "time", "19:30");
            keyClick(Qt.Key_Return);
            verify(!minute.activeFocus && result.text.includes("19:30"));

            get("time-h12").click();
            get("time-modal").click();
            compare(picker.hourCycle, "h12");
            openModal("input");
            mouseClick(get("timeAM"));
            compare(picker.time, "19:30");
            mouseClick(get("timeConfirm"));
            waitClosed();
            compare(picker.time, "07:30");
            verify(result.text.includes("07:30"));
            openModal("input");
            mouseClick(get("timePM"));
            mouseClick(get("timeCancel"));
            waitClosed();
            compare(picker.time, "07:30");

            get("time-scroll").click();
            openModal("scroll");
            keyClick(Qt.Key_Escape);
            waitClosed();
            get("time-modal").click();
            verify(!picker.modal);
            get("time-dial").click();
            get("time-rtl").click();
            verify(picker.mirrored && !get("time-modal").visible);
            openModal("dial");
            verify(get("timeDial").visible);
            mouseClick(get("timeSwitch"));
            tryCompare(get("timePanel"), "mode", "input");
            mouseClick(get("timeCancel"));
            waitClosed();
            get("time-enabled").click();
            picker.open();
            verify(!picker.enabled && !get("openTimePicker").enabled && !picker.opened);
        }
    }
}
