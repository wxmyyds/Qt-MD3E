pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 800; height: 720

    Component {
        id: singlePickerFactory
        M.DatePicker {
            x: 20; y: 20
            state: M.DatePickerState {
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

        function test_inputModeAndValidation() {
            const p = createTemporaryObject(singlePickerFactory, scene);
            p.state.selectableDates = Qt.createQmlObject(
                'import MD3E.Components; SelectableDates { function isSelectableYear(y) { return y >= 2020 && y <= 2030; } }', p);

            mouseClick(get(p, "dateModeToggle"));
            compare(p.state.displayMode, M.DisplayMode.Input);
            const field = get(p, "dateStartField");
            const editor = findChild(field, "fieldEditor");
            compare(editor.text, "2024-02-29");

            // Invalid non-leap Feb 29 -> error state
            editor.forceActiveFocus(Qt.TabFocusReason);
            editor.selectAll();
            for (const ch of "2023-02-29") keyClick(ch);
            verify(field.isError);

            // Out-of-range year (2019 < 2020) -> error state
            editor.selectAll();
            for (const ch of "2019-06-15") keyClick(ch);
            verify(field.isError);

            // Valid date -> updates state
            editor.selectAll();
            for (const ch of "2024-03-15") keyClick(ch);
            verify(!field.isError);
            compare(p.state.selectedDateMillis, Date.UTC(2024, 2, 15));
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
            mouseClick(get(rp, "dateModeToggle"));
            const endField = get(rp, "dateEndField");
            const endEd = findChild(endField, "fieldEditor");
            endEd.forceActiveFocus(Qt.TabFocusReason);
            endEd.selectAll();
            for (const ch of "2024-02-22") keyClick(ch);
            verify(!endField.isError);
            compare(rp.state.selectedEndDateMillis, Date.UTC(2024, 1, 22));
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
                const image = grabImage(win.contentItem);
                const origin = panel.mapToItem(win.contentItem, 0, 0);
                const pixel = (x, y) => image.pixel(Math.round(origin.x + x), Math.round(origin.y + y));
                compare(pixel(panel.width / 2, 2), fill);
                for (const x of [2, panel.width - 3])
                    compare(Qt.colorEqual(pixel(x, 2), fill), !rounded);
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
