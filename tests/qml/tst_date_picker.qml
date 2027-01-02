pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import "../support"
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 800; height: 720

    WindowCapture { id: capture }

    Component {
        id: singlePickerFactory
        M.DatePicker {
            x: 20; y: 20
            property alias initialMode: singleState.initialDisplayMode
            state: M.DatePickerState {
                id: singleState
                initialSelectedDateMillis: Date.UTC(2024, 1, 29)
                locale: Qt.locale("en_US")
            }
        }
    }

    Component {
        id: rangePickerFactory
        M.DateRangePicker {
            x: 20; y: 20; height: 500
            state: M.DateRangePickerState {
                initialSelectedStartDateMillis: Date.UTC(2024, 1, 10)
                initialSelectedEndDateMillis: Date.UTC(2024, 1, 15)
                locale: Qt.locale("en_US")
            }
        }
    }

    Component {
        id: dialogFactory
        M.DatePickerDialog {
            id: dlg
            property int confirms: 0
            property int dismisses: 0
            property alias pickerState: pState
            onDismissRequest: () => ++dismisses
            confirmButton: M.TextButton {
                objectName: "dlgOk"
                onClick: () => { ++dlg.confirms; dlg.visibleInOverlay = false; }
                Text { text: "OK" }
            }
            dismissButton: M.TextButton {
                objectName: "dlgCancel"
                onClick: () => { ++dlg.dismisses; dlg.visibleInOverlay = false; }
                Text { text: "Cancel" }
            }
            M.DatePicker {
                state: M.DatePickerState {
                    id: pState
                    initialSelectedDateMillis: Date.UTC(2024, 1, 29)
                    locale: Qt.locale("en_US")
                }
            }
        }
    }


    TestCase {
        name: "DatePicker"
        when: windowShown
        readonly property var win: scene.Window.window

        function cleanup() { Theme.reset(); }
        function get(root, name) {
            const o = findChild(root, name);
            verify(!!o, name);
            return o;
        }


        function replaceText(field, value) {
            const editor = get(field, "fieldEditor");
            editor.forceActiveFocus(Qt.TabFocusReason);
            editor.selectAll();
            for (const ch of value) keyClick(ch);
            compare(editor.text, value);
        }

        function test_singleDatePickerSelectionAndMonthNav_data() {
            return [{ tag: "light" }, { tag: "dark" }];
        }
        function test_singleDatePickerSelectionAndMonthNav(data) {
            Theme.setThemeMode(data.tag);
            const p = createTemporaryObject(singlePickerFactory, scene);
            compare(p.width, 360);
            compare(p.state.selectedDateMillis, Date.UTC(2024, 1, 29));
            compare(get(p, "datePickerContainer").color, Theme.colors.surfaceContainerHigh);

            const day29 = get(p, "day-29");
            verify(day29.isSelected);
            compare(day29.inkColor, Theme.colors.onPrimary);

            // Pick Feb 20, 2024
            const day20 = get(p, "day-20");
            mouseClick(day20);
            compare(p.state.selectedDateMillis, Date.UTC(2024, 1, 20));
            verify(day20.isSelected && !day29.isSelected);

            // Navigate to March 2024
            mouseClick(get(p, "dateNextMonth"));
            compare(p._displayedYear, 2024);
            compare(p._displayedMonth0, 2);

            // Toggle Year selection grid
            mouseClick(get(p, "dateYearMenuButton"));
            verify(p._yearMode);
            const yGrid = get(p, "dateYearGrid");
            verify(yGrid.visible);
            const idx2025 = 2025 - p._firstYear;
            yGrid.positionViewAtIndex(idx2025, GridView.Center);
            tryVerify(() => !!yGrid.itemAtIndex(idx2025));
            mouseClick(findChild(yGrid.itemAtIndex(idx2025), "dateYear-2025"));
            verify(!p._yearMode);
            compare(p._displayedYear, 2025);
        }

        function test_firstModeSwitch_data() { return test_singleDatePickerSelectionAndMonthNav_data(); }
        function test_firstModeSwitch(data) {
            Theme.setThemeMode(data.tag);
            const p = createTemporaryObject(singlePickerFactory, scene, { initialMode: M.DisplayMode.Input });
            const field = get(p, "dateStartField");
            compare(get(field, "fieldEditor").text, "2024-02-29");
            compare(get(field, "fieldLabel").labelMinimizedProgress, 1);
            verify(!findChild(p, "dateEndField"));
            verify(!findChild(p, "dateYearMenuButton"));
            verify(!findChild(p, "dateMonthGrid"));
            verify(!findChild(p, "day-29"));

            const toggle = get(p, "dateModeToggle");
            mouseClick(toggle);
            const day = get(p, "day-29");
            verify(day.isSelected && day.visible && !field.visible);
            const chosen = get(p, "day-20");
            mouseClick(chosen);
            compare(p.state.selectedDateMillis, Date.UTC(2024, 1, 20));
            mouseMove(scene, 4, 4);
            tryVerify(() => Qt.colorEqual(capture.pixel(grabImage(capture), chosen, 9, chosen.height / 2),
                                         p.colors.selectedDayContainerColor));
            mouseClick(toggle);
            verify(get(p, "dateStartField") === field);
            compare(get(field, "fieldEditor").text, "2024-02-20");
            replaceText(field, "2024-03-01");
            mouseClick(toggle);
            compare(p.state.displayedMonthMillis, Date.UTC(2024, 2, 1));
            verify(get(p, "day-1").isSelected);
            p.state.displayedMonthMillis = Date.UTC(2024, 1, 1);
            verify(get(p, "day-29") === day);
        }

        function test_inputModeAndValidation() {
            const p = createTemporaryObject(singlePickerFactory, scene);
            const field = get(p, "dateStartField");
            verify(!field.visible && !findChild(p, "dateEndField"));
            p.state.selectableDates = Qt.createQmlObject(
                'import MD3E.Components; SelectableDates { function isSelectableYear(y) { return y >= 2020 && y <= 2030; } }', p);

            mouseClick(get(p, "dateModeToggle"));
            compare(p.state.displayMode, M.DisplayMode.Input);
            verify(field.visible);
            compare(get(field, "fieldEditor").text, "2024-02-29");
            for (const value of ["2023-02-29", "2019-06-15", "2024-02-"]) {
                replaceText(field, value);
                verify(field.isError);
                compare(p.state.selectedDateMillis, null);
            }
            replaceText(field, "2024-03-15");
            verify(!field.isError);
            compare(p.state.selectedDateMillis, Date.UTC(2024, 2, 15));
            mouseClick(get(p, "dateModeToggle"));
            compare(p.state.displayedMonthMillis, Date.UTC(2024, 2, 1));
        }

        function test_constraintsRevalidateDraft() {
            const p = createTemporaryObject(singlePickerFactory, scene);
            p.state.displayMode = M.DisplayMode.Input;
            const field = get(p, "dateStartField");
            replaceText(field, "2024-03-15");
            p.state.selectableDates.isSelectableDateFn = ms => ms !== Date.UTC(2024, 2, 15);
            verify(field.isError);
            compare(p.state.selectedDateMillis, null);
            compare(get(field, "fieldEditor").text, "2024-03-15");
            p.state.selectableDates.isSelectableDateFn = null;
            verify(!field.isError);
            compare(p.state.selectedDateMillis, Date.UTC(2024, 2, 15));
            p.state.yearRange = { first: 2025, last: 2026 };
            verify(field.isError);
            compare(p.state.selectedDateMillis, null);
        }
        function test_runtimeDatesUseUtcBoundaries() {
            const p = createTemporaryObject(singlePickerFactory, scene);
            p.state.selectedDateMillis = -1;
            compare(p.state.selectedDateMillis, Date.UTC(1969, 11, 31));
            p.state.displayedMonthMillis = -1;
            compare(p.state.displayedMonthMillis, Date.UTC(1969, 11, 1));
            verify(get(p, "day-31").isSelected);
            const range = createTemporaryObject(rangePickerFactory, scene);
            range.state.selectedStartDateMillis = Date.UTC(2024, 1, 11, 10);
            range.state.selectedEndDateMillis = Date.UTC(2024, 1, 15, 12);
            compare(range.state.selectedStartDateMillis, Date.UTC(2024, 1, 11));
            compare(range.state.selectedEndDateMillis, Date.UTC(2024, 1, 15));
        }
        function test_skipDisabledYears() {
            const p = createTemporaryObject(singlePickerFactory, scene);
            p.state.yearRange = {first: 2024, last: 2030};
            p.state.displayedMonthMillis = Date.UTC(2024, 11, 1);
            let calls = 0;
            p.state.selectableDates.isSelectableYearFn = y => { ++calls; return y === 2024; };
            const last = get(p, "day-31");
            last.forceActiveFocus(Qt.TabFocusReason);
            calls = 0;
            keyClick(Qt.Key_Right);
            verify(last.activeFocus);
            compare(calls, 6);
            p.state.selectableDates.isSelectableYearFn = y => y !== 2025;
            keyClick(Qt.Key_Down);
            compare(p.state.displayedMonthMillis, Date.UTC(2026, 0, 1));
            verify(get(p, "day-6").activeFocus);
        }
        function test_inputCentury() {
            const p = createTemporaryObject(singlePickerFactory, scene);
            p.state.displayMode = M.DisplayMode.Input;
            const field = get(p, "dateStartField");
            replaceText(field, "0025-04-12");
            verify(field.isError);
            compare(p.state.selectedDateMillis, null);
            p.state.yearRange = { first: 1, last: 99 };
            replaceText(field, "0025-04-12");
            verify(!field.isError);
            compare(new Date(p.state.selectedDateMillis).getUTCFullYear(), 25);
            p.state.displayMode = M.DisplayMode.Picker;
            compare(new Date(p.state.displayedMonthMillis).getUTCFullYear(), 25);
            verify(get(p, "day-12").isSelected);
        }

        function test_dayKeys_data() {
            return [{ tag: "light", rtl: false }, { tag: "dark", rtl: true }];
        }
        function test_dayKeys(data) {
            Theme.setThemeMode(data.tag);
            const p = createTemporaryObject(singlePickerFactory, scene);
            p.LayoutMirroring.enabled = data.rtl;
            p.state.yearRange = { first: 2024, last: 2025 };
            p.state.selectableDates.isSelectableDateFn = ms => ms !== Date.UTC(2024, 2, 1);
            get(p, "day-29").forceActiveFocus(Qt.TabFocusReason);
            function move(key, month, day, modifiers = Qt.NoModifier) {
                keyClick(key, modifiers);
                compare(p.state.displayedMonthMillis, month);
                verify(get(p, "day-" + day).activeFocus, "Expected focus on day " + day);
            }
            move(data.rtl ? Qt.Key_Left : Qt.Key_Right, Date.UTC(2024, 2, 1), 2);
            move(data.rtl ? Qt.Key_Right : Qt.Key_Left, Date.UTC(2024, 1, 1), 29);
            move(Qt.Key_PageDown, Date.UTC(2025, 1, 1), 28, Qt.ShiftModifier);
            move(Qt.Key_PageDown, Date.UTC(2025, 1, 1), 28, Qt.ShiftModifier);
            move(Qt.Key_PageUp, Date.UTC(2025, 0, 1), 28);
            move(Qt.Key_Home, Date.UTC(2025, 0, 1), 1);
            move(Qt.Key_Down, Date.UTC(2025, 0, 1), 8);
            move(Qt.Key_Up, Date.UTC(2025, 0, 1), 1);
            move(Qt.Key_End, Date.UTC(2025, 0, 1), 31);
            move(Qt.Key_PageDown, Date.UTC(2025, 1, 1), 28);
            compare(p.state.selectedDateMillis, Date.UTC(2024, 1, 29));
            keyClick(Qt.Key_Return);
            compare(p.state.selectedDateMillis, Date.UTC(2025, 1, 28));
        }

        function test_dateRangePicker() {
            const rp = createTemporaryObject(rangePickerFactory, scene);
            compare(rp.state.selectedStartDateMillis, Date.UTC(2024, 1, 10));
            compare(rp.state.selectedEndDateMillis, Date.UTC(2024, 1, 15));

            let threw = false;
            try { rp.state.setSelection(Date.UTC(2024, 1, 20), Date.UTC(2024, 1, 10)); }
            catch (e) { threw = e instanceof RangeError; }
            verify(threw);

            // Switch to input mode & edit end date
            const endField = get(rp, "dateEndField");
            const startField = get(rp, "dateStartField");
            verify(!startField.visible && !endField.visible);
            verify(waitForRendering(rp));
            mouseClick(get(rp, "dateModeToggle"));
            verify(startField.visible && endField.visible);
            compare(endField.x, startField.width + 12);
            verify(waitForRendering(rp));
            const firstFrame = grabImage(capture);
            for (const field of [startField, endField]) {
                const border = get(field, "fieldOutline");
                compare(capture.pixel(firstFrame, border, 0, border.height / 2), border.strokeColor);
            }
            replaceText(endField, "2024-02-09");
            verify(endField.isError);
            compare(rp.state.selectedEndDateMillis, null);
            replaceText(endField, "2024-02-22");
            verify(!endField.isError);
            compare(rp.state.selectedEndDateMillis, Date.UTC(2024, 1, 22));
            replaceText(startField, "2024-02-23");
            verify(startField.isError);
            compare(rp.state.selectedStartDateMillis, null);
            compare(rp.state.selectedEndDateMillis, null);
            compare(get(endField, "fieldEditor").text, "2024-02-22");
            replaceText(startField, "2024-02-22");
            verify(!startField.isError && !endField.isError);
            compare(rp.state.selectedStartDateMillis, Date.UTC(2024, 1, 22));
            compare(rp.state.selectedEndDateMillis, Date.UTC(2024, 1, 22));
        }

        function test_rangeMonthSync() {
            const rp = createTemporaryObject(rangePickerFactory, scene);
            const list = get(rp, "dateRangeMonthList");
            function firstMonth() {
                const index = list.indexAt(10, list.contentY + 0.5);
                return Date.UTC(rp.state.yearRange.first, index, 1);
            }
            const target = Date.UTC(2037, 5, 1);
            rp.state.displayedMonthMillis = target;
            tryVerify(() => firstMonth() === target);
            // Cross the month boundary with one wheel notch, independent of flick velocity.
            const month = list.itemAt(10, list.contentY + 0.5);
            list.contentY = month.y + month.height - 1;
            compare(firstMonth(), target);
            mouseWheel(list, list.width / 2, list.height / 2, 0, -120, Qt.NoButton);
            tryVerify(() => firstMonth() > target && !list.moving);
            compare(rp.state.displayedMonthMillis, firstMonth());
            const scrolled = firstMonth();
            rp.state.setSelection(null, null);
            rp.state.displayMode = M.DisplayMode.Input;
            rp.state.displayMode = M.DisplayMode.Picker;
            tryVerify(() => firstMonth() === scrolled);
            rp.state.setSelection(Date.UTC(2024, 1, 10), null);
            mouseClick(get(rp, "dateModeToggle"));
            mouseClick(get(rp, "dateModeToggle"));
            tryVerify(() => firstMonth() === Date.UTC(2024, 1, 1));
            get(rp, "rangeDay-" + Date.UTC(2024, 1, 29)).forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            const next = get(rp, "rangeDay-" + Date.UTC(2024, 2, 1));
            verify(next.activeFocus);
            verify(next.mapToItem(list, 0, next.height).y <= list.height);
            keyClick(Qt.Key_PageDown, Qt.ShiftModifier);
            keyClick(Qt.Key_Space);
            compare(rp.state.selectedEndDateMillis, Date.UTC(2025, 2, 1));
        }

        function test_dialogSurface_data() { return [{tag: "light"}, {tag: "dark"}]; }
        function test_dialogSurface(data) {
            Theme.setThemeMode(data.tag);
            const dlg = createTemporaryObject(dialogFactory, scene);
            dlg.open();
            tryCompare(dlg, "opened", true);
            const panel = get(win.contentItem, "datePickerContainer");
            function checkCorners(rounded, fill) {
                waitForRendering(panel.parent);
                const image = grabImage(capture);
                compare(capture.pixel(image, panel, panel.width / 2, 2), fill);
                for (const x of [2, panel.width - 3])
                    compare(Qt.colorEqual(capture.pixel(image, panel, x, 2), fill), !rounded);
            }
            checkCorners(true, Theme.colors.surfaceContainerHigh);
            dlg.shape = 0;
            checkCorners(false, Theme.colors.surfaceContainerHigh);
            dlg.shape = 36;
            panel.parent.colors.containerColor = Theme.colors.primaryContainer;
            checkCorners(true, Theme.colors.primaryContainer);
            dlg.close();
            tryCompare(dlg, "opened", false);
        }

        function test_datePickerDialog() {
            const dlg = createTemporaryObject(dialogFactory, scene);
            dlg.visibleInOverlay = true;
            tryCompare(dlg, "opened", true);
            const popup = get(win.contentItem, "datePickerDialogPopup");
            compare(popup.width, 360);

            keyClick(Qt.Key_Escape);
            tryCompare(dlg, "visibleInOverlay", false);
            compare(dlg.dismisses, 1);

            dlg.visibleInOverlay = true;
            tryCompare(dlg, "opened", true);
            mouseClick(get(win.contentItem, "dlgOk"));
            tryCompare(dlg, "visibleInOverlay", false);
            compare(dlg.confirms, 1);
        }
    }
}
