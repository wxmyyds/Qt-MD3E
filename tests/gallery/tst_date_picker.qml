import QtQuick
import QtQuick.Controls
import QtTest
import MD3E.Components as M
import MD3E.Theme
import QtMD3E.Gallery

Item {
    id: scene
    width: 900; height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "DatePicker" }
    TestCase {
        name: "GalleryDatePicker"
        when: windowShown
        readonly property int year: new Date().getFullYear()
        function get(name, parent = gallery) {
            const item = findChild(parent, name);
            verify(!!item, name);
            return item;
        }
        function overlay(name) { return get(name, scene.Overlay.overlay); }
        function choose(name) { get("date-" + name).click(); }
        function openModal() {
            mouseClick(get("openDatePicker"));
            tryCompare(get("datePickerDialog"), "opened", true);
            return overlay("currentDatePicker");
        }
        function cleanup() {
            get("datePanel").close();
            get("datePickerDialog").visibleInOverlay = false;
            scene.Window.window.height = 840;
            Theme.reset();
        }

        function test_compactDocked() {
            const win = scene.Window.window;
            win.height = 560;
            const panel = get("datePanel"), button = get("dateOpen");
            button.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            tryCompare(panel, "opened", true);
            const pages = overlay("datePages");
            tryVerify(() => pages.height > 0 && pages.contentHeight > pages.height);
            const confirm = overlay("dateConfirm");
            verify(confirm.mapToItem(scene, 0, confirm.height).y <= win.height);
            mouseWheel(pages, pages.width / 2, pages.height / 2, 0, -480);
            tryVerify(() => pages.contentY > 0);
            keyClick(Qt.Key_Escape);
            tryCompare(panel, "opened", false);
        }

        function test_compactModal_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_compactModal(data) {
            Theme.setThemeMode(data.tag);
            scene.Window.window.height = 480;
            choose("modal");
            const picker = openModal();
            picker.state.displayedMonthMillis = Date.UTC(2026, 2, 1);
            const viewport = overlay("dateDialogViewport"), confirm = overlay("dateConfirm");
            const last = overlay("day-31");
            tryVerify(() => viewport.interactive && viewport.height > 0);
            const y = confirm.mapToItem(scene, 0, 0).y;
            verify(y + confirm.height <= scene.Window.window.height);
            mouseWheel(viewport, viewport.width / 2, viewport.height / 2, 0, -720);
            tryVerify(() => !viewport.moving && last.mapToItem(viewport, 0, last.height).y <= viewport.height);
            compare(confirm.mapToItem(scene, 0, 0).y, y);
            mouseClick(last);
            compare(picker.state.selectedDateMillis, Date.UTC(2026, 2, 31));
            last.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Home);
            verify(overlay("day-1").activeFocus);
            keyClick(Qt.Key_End);
            verify(last.activeFocus && last.mapToItem(viewport, 0, last.height).y <= viewport.height);
            mouseClick(overlay("dateCancel"));
            choose("docked");
        }

        function test_invalidSubmission_data() {
            return [{ tag: "light", range: false }, { tag: "dark", range: true }];
        }
        function test_invalidSubmission(data) {
            Theme.setThemeMode(data.tag);
            choose("input");
            if (get("date-range").checked !== data.range) choose("range");
            const original = get("dateResult").text;
            const picker = openModal();
            function typeDate(field, text) {
                const editor = get("fieldEditor", field);
                editor.forceActiveFocus(Qt.TabFocusReason);
                editor.selectAll();
                for (const ch of text) keyClick(ch);
            }
            if (data.range) typeDate(overlay("dateStartField"), "2023-02-01");
            const field = overlay(data.range ? "dateEndField" : "dateStartField");
            typeDate(field, "2023-02-29");
            verify(field.isError);
            compare(data.range ? picker.state.selectedEndDateMillis : picker.state.selectedDateMillis, null);
            const confirm = overlay("dateConfirm");
            verify(!confirm.enabled);
            mouseClick(confirm);
            verify(get("datePickerDialog").opened);
            compare(get("dateResult").text, original);
            typeDate(field, "2023-02-28");
            verify(!field.isError && confirm.enabled);
            mouseClick(overlay("dateCancel"));
            if (data.range) choose("range");
            choose("docked");
        }

        function test_panelCorners_data() {
            return [{ tag: "light" }, { tag: "dark" }];
        }
        function test_panelCorners(data) {
            Theme.setThemeMode(data.tag);
            function check(picker, radius) {
                tryVerify(() => picker.width > 0 && picker.height > 0);
                waitForRendering(picker);
                const origin = picker.mapToItem(scene, 0, 0);
                const image = grabImage(scene);
                const pixel = (x, y) => image.pixel(Math.round(origin.x + x), Math.round(origin.y + y));
                const fill = Theme.colors.surfaceContainerHigh;
                compare(pixel(picker.width / 2, 2), fill);
                for (const x of [2, picker.width - 3]) {
                    verify(!Qt.colorEqual(pixel(x, 2), fill), "Missing top corner at x=" + x);
                    compare(pixel(x, radius + 2), fill);
                }
            }
            choose("docked");
            mouseClick(get("dateOpen"));
            const panel = get("datePanel");
            tryCompare(panel, "opened", true);
            compare(panel.background.radius, Appearance.datePicker.dockedRadius);
            check(overlay("currentDatePicker"), Appearance.datePicker.dockedRadius);
            panel.close();
            tryCompare(panel, "opened", false);
            for (const variant of ["modal", "input"]) {
                choose(variant);
                for (const range of [false, true]) {
                    if (get("date-range").checked !== range) choose("range");
                    const picker = openModal();
                    compare(picker instanceof M.DateRangePicker, range);
                    compare(picker.state.displayMode, variant === "input" ? M.DisplayMode.Input : M.DisplayMode.Picker);
                    check(picker, M.DatePickerDefaults.shape);
                    get("datePickerDialog").close();
                    tryCompare(get("datePickerDialog"), "opened", false);
                }
            }
            choose("range");
            choose("docked");
        }

        function test_preview() {
            compare(get("pageHeading").text, "Date pickers 日期选择器");
            const field = get("dateField"), result = get("dateResult");
            verify(field instanceof M.OutlinedTextField);
            compare(field.state.text, year + "/01/01");
            mouseClick(get("dateOpen"));
            const panel = get("datePanel");
            tryCompare(panel, "opened", true);
            const docked = overlay("currentDatePicker");
            verify(docked instanceof M.DatePicker);
            tryVerify(() => docked.width > 0 && docked.mapToItem(field, 0, 0).y >= field.height);
            waitForRendering(docked);
            const confirm = overlay("dateConfirm");
            verify(confirm.mapToItem(scene, 0, confirm.height).y <= scene.height);
            mouseClick(overlay("day-12"));
            compare(docked.state.selectedDateMillis, Date.UTC(year, 0, 12));
            mouseClick(confirm);
            tryCompare(panel, "opened", false);
            compare(field.state.text, year + "/01/12");
            choose("english");
            compare(field.state.text, "01/12/" + year);
            mouseClick(get("dateOpen"));
            tryCompare(panel, "opened", true);
            waitForRendering(overlay("currentDatePicker"));
            mouseClick(overlay("day-8"));
            mouseClick(overlay("dateCancel"));
            tryCompare(panel, "opened", false);
            compare(field.state.text, "01/12/" + year);

            Theme.setThemeMode("dark");
            choose("modal");
            const modal = openModal();
            compare(modal.state.locale.name, "en_US");
            mouseClick(overlay("datePrevMonth"));
            mouseClick(overlay("day-15"));
            compare(modal.state.selectedDateMillis, Date.UTC(year - 1, 11, 15));
            mouseClick(overlay("dateConfirm"));
            tryCompare(get("datePickerDialog"), "opened", false);
            compare(result.text, "已提交：" + (year - 1) + "-12-15");
            compare(result.color, Theme.colors.onSurface);
            choose("bounded");
            compare(result.text, "已提交：未选择");
            choose("input");
            choose("range");
            choose("rtl");
            const range = openModal();
            verify(range instanceof M.DateRangePicker && range.LayoutMirroring.enabled);
            compare(range.state.yearRange.first, year);
            compare(range.state.yearRange.last, year);
            compare(range.state.displayMode, M.DisplayMode.Input);
            verify(overlay("dateStartField").visible && overlay("dateEndField").visible);
            verify(!overlay("dateConfirm").enabled);
            for (const name of ["dateStartField", "dateEndField"]) {
                const editor = get("fieldEditor", overlay(name));
                editor.forceActiveFocus(Qt.TabFocusReason);
                for (const c of String(year) + (name === "dateStartField" ? "-03-12" : "-03-16")) keyClick(c);
            }
            compare(range.state.selectedStartDateMillis, Date.UTC(year, 2, 12));
            compare(range.state.selectedEndDateMillis, Date.UTC(year, 2, 16));
            mouseClick(overlay("dateConfirm"));
            tryCompare(get("datePickerDialog"), "opened", false);
            compare(result.text, "已提交：" + year + "-03-12 至 " + year + "-03-16");
            openModal();
            mouseClick(overlay("dateModeToggle"));
            verify(overlay("dateRangeMonthList").visible);
            keyClick(Qt.Key_Escape);
            tryCompare(get("datePickerDialog"), "opened", false);
            choose("docked");
            compare(field.state.text, "03/12/" + year);
            compare(result.text, "已提交：" + year + "-03-12");
            mouseClick(get("dateClear"));
            compare(field.state.text, "");
            choose("enabled");
            mouseClick(get("dateOpen"));
            verify(!field.enabled && !panel.opened);
        }
    }
}
