import QtQuick
import QtQuick.Controls
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    id: scene
    width: 900; height: 720
    Gallery { id: gallery; anchors.fill: parent; currentId: "TimePicker" }

    TestCase {
        name: "GalleryTimePicker"
        when: windowShown

        function get(name, parent = gallery) {
            const item = findChild(parent, name);
            verify(!!item, name);
            return item;
        }
        function overlay(name) { return get(name, scene.Overlay.overlay); }
        function choose(option) { get("time-" + option).click(); }
        function openModal(name) {
            const dialog = get(name);
            mouseClick(get("openTimePicker"));
            tryCompare(dialog, "opened", true);
            const confirm = overlay("timeConfirm");
            waitForRendering(confirm);
            const popup = get("timePickerDialogPopup", dialog);
            verify(popup.width > 0 && popup.height > 0, "Time picker popup: " + popup.width + " × " + popup.height);
            verify(confirm.mapToItem(scene, 0, confirm.height).y <= scene.height);
            return dialog;
        }
        function cleanup() {
            get("timePickerDialog").visibleInOverlay = false;
            get("timeDialDialog").visibleInOverlay = false;
            const settings = get("componentPage").timePicker;
            settings.variant = "scroll";
            settings.hourCycle = "auto";
            settings.english = settings.modal = settings.rtl = false;
            settings.enabled = true;
            const current = get("currentTimePicker");
            current.hour = 19;
            current.minute = 5;
            Theme.reset();
        }

        function test_scrollAndHourCycle() {
            compare(get("pageHeading").text, "Time pickers 时间选择器");
            const current = get("currentTimePicker"), result = get("timeResult");
            verify(current instanceof M.TimePickerState);
            compare(result.text, "当前时间：19:05");
            const scroll = get("timeScrollView"), page = get("componentPage");
            verify(scroll instanceof M.TimeScroll && scroll.state === current);
            for (const mode of ["light", "dark"]) {
                Theme.setThemeMode(mode);
                compare(result.color, Theme.colors.onSurface);
                tryVerify(() => scroll.mapToItem(page, 0, 0).x >= 0
                    && scroll.mapToItem(page, scroll.width, 0).x <= page.availableWidth + 1);
            }
            const hour = get("timeScrollHour");
            hour.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Down);
            tryCompare(current, "hour", 20);
            mouseWheel(hour, 50, 60, 0, 120);
            tryCompare(current, "hour", 19);
            compare(page.contentItem.contentY, 0);
            choose("english");
            verify(!current.is24hour);
            compare(current.hour, 19);
            choose("h24");
            verify(current.is24hour);
            compare(current.hour, 19);
        }

        function test_keyboardInput() {
            choose("h24");
            choose("input");
            compare(get("timeInputHour").text, "19");
            const minute = get("timeInputMinute");
            minute.forceActiveFocus(Qt.TabFocusReason);
            minute.selectAll();
            for (const c of "30") keyClick(c);
            compare(get("currentTimePicker").minute, 30);
            compare(get("timeResult").text, "当前时间：19:30");
        }

        function test_modalInputCommitAndCancel() {
            choose("input");
            choose("h12");
            choose("modal");
            const current = get("currentTimePicker"), dialog = openModal("timePickerDialog");
            verify(dialog instanceof M.TimePickerDialog);
            mouseClick(overlay("timePeriodAM"));
            compare(overlay("timeInputView").state.hour, 7);
            compare(current.hour, 19);
            mouseClick(overlay("timeConfirm"));
            tryCompare(dialog, "opened", false);
            compare(get("timeResult").text, "当前时间：07:05");
            openModal("timePickerDialog");
            mouseClick(overlay("timePeriodPM"));
            mouseClick(overlay("timeCancel"));
            tryCompare(dialog, "opened", false);
            compare(current.hour, 7);
        }

        function test_modalScrollDismiss() {
            choose("modal");
            const dialog = openModal("timePickerDialog");
            verify(overlay("timeScrollView").visible);
            keyClick(Qt.Key_Escape);
            tryCompare(dialog, "opened", false);
        }

        function test_dialSwitchAndDisable() {
            choose("h12");
            choose("dial");
            choose("rtl");
            const button = get("openTimePicker");
            choose("enabled");
            verify(!button.enabled);
            mouseClick(button);
            verify(!get("timeDialDialog").opened);
            choose("enabled");
            const vibrant = openModal("timeDialDialog");
            verify(vibrant instanceof M.VibrantTimePickerDialog);
            const dial = overlay("timePickerDial");
            verify(overlay("timeDial").LayoutMirroring.enabled);
            mouseClick(dial, dial.width - 24, dial.height / 2);
            compare(dial.state.hour, 15);
            compare(dial.state.selection, M.TimePickerSelectionMode.Minute);
            mouseClick(overlay("timeSwitch"));
            compare(overlay("timeInputHour").text, "03");
            mouseClick(overlay("timeCancel"));
            tryCompare(vibrant, "opened", false);
            compare(get("currentTimePicker").hour, 19);
        }
    }
}
