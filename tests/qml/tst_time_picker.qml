pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Rectangle {
    id: scene
    width: 720; height: 600
    color: Theme.colors.surfaceContainerHigh

    Component {
        id: dialPickerFactory
        M.TimePicker {
            anchors.centerIn: parent
            state: M.TimePickerState {
                initialHour: 19
                initialMinute: 5
                is24hour: false
            }
        }
    }

    Component {
        id: timeInputFactory
        M.TimeInput {
            anchors.centerIn: parent
            state: M.TimePickerState {
                initialHour: 19
                initialMinute: 5
                is24hour: false
            }
        }
    }

    Component {
        id: timeScrollFactory
        M.TimeScroll {
            anchors.centerIn: parent
            state: M.TimePickerState {
                initialHour: 23
                initialMinute: 59
                is24hour: true
            }
        }
    }

    Component {
        id: vibrantDialogFactory
        M.VibrantTimePickerDialog {
            id: vdlg
            property int confirms: 0
            property int dismisses: 0
            property int mode: M.TimePickerDisplayMode.Scroll
            property alias pickerState: dlgState
            onDismissRequest: () => ++dismisses
            modeToggleButton: M.IconButton {
                objectName: "tpModeBtn"
                Accessible.name: "Toggle mode"
                onClick: () => vdlg.mode = (vdlg.mode === M.TimePickerDisplayMode.Scroll ? M.TimePickerDisplayMode.Input : M.TimePickerDisplayMode.Scroll)
                MaterialSymbol { text: vdlg.mode === M.TimePickerDisplayMode.Scroll ? "keyboard" : "schedule" }
            }
            confirmButton: M.TextButton {
                objectName: "tpOk"
                enabled: dlgState.isInputValid
                onClick: () => { ++vdlg.confirms; vdlg.visibleInOverlay = false; }
                Text { text: "OK" }
            }
            dismissButton: M.TextButton {
                objectName: "tpCancel"
                onClick: () => { ++vdlg.dismisses; vdlg.visibleInOverlay = false; }
                Text { text: "Cancel" }
            }
            M.TimeScroll {
                visible: vdlg.mode === M.TimePickerDisplayMode.Scroll
                state: M.TimePickerState {
                    id: dlgState
                    initialHour: 14
                    initialMinute: 30
                }
            }
            M.TimeInput {
                visible: vdlg.mode === M.TimePickerDisplayMode.Input
                state: dlgState
            }
        }
    }

    TestCase {
        name: "TimePicker"
        when: windowShown
        readonly property var win: scene.Window.window

        function cleanup() { Theme.reset(); }
        function get(root, name) {
            const o = findChild(root, name);
            verify(!!o, name);
            return o;
        }

        function test_dialPicker12hAnd24h_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_dialPicker12hAnd24h(data) {
            Theme.setThemeMode(data.tag);
            const p = createTemporaryObject(dialPickerFactory, scene);
            compare(p.state.hour, 19);
            compare(p.state.minute, 5);
            verify(p.state.isPm);

            const hBox = get(p, "timePickerHourBox");
            const mBox = get(p, "timePickerMinuteBox");
            const am = get(p, "timePeriodAM"), pm = get(p, "timePeriodPM");
            compare(hBox.text, "07");
            compare(mBox.text, "05");
            verify(pm.selected && !am.selected);

            // Switch to AM -> hour becomes 7
            mouseClick(am);
            compare(p.state.hour, 7);
            verify(am.selected);

            // Click 3 o'clock on dial -> sets hour 3 and advances to Minute mode
            const dial = get(p, "timePickerDial");
            compare(dial.width, 256);
            verify(get(dial, "timeDialTrack").antialiasing);
            mouseClick(dial, 230, 128);
            compare(p.state.hour, 3);
            compare(p.state.selection, M.TimePickerSelectionMode.Minute);

            // Click 12 o'clock on minute dial -> minute 0
            mouseClick(dial, 128, 26);
            compare(p.state.minute, 0);

            // 24-hour inner ring
            p.state.is24hour = true;
            verify(!am.visible);
            p.state.selection = M.TimePickerSelectionMode.Hour;
            mouseClick(dial, 128, 74); // 12 on inner ring
            compare(p.state.hour, 12);

            // Horizontal layout
            p.layoutType = M.TimePickerLayoutType.Horizontal;
            verify(dial.x > hBox.x);
        }

        function test_dialColorsAndStateLifetime() {
            const p = createTemporaryObject(dialPickerFactory, scene);
            const dial = get(p, "timePickerDial");
            const defaults = p.colors;
            p.colors = M.TimePickerDefaults.colors({clockDialColor: "blue"});
            gc();
            wait(0);
            verify(Qt.colorEqual(dial.colors.clockDialColor, "blue"));
            const colors = Qt.createQmlObject('import MD3E.Components; TimePickerColors { clockDialColor: "red" }', p);
            p.colors = colors;
            p.state.hour = 12;
            colors.destroy();
            tryVerify(() => dial.colors === defaults);
            compare(get(dial, "timeDialFace").color, defaults.clockDialColor);
            const next = Qt.createQmlObject('import MD3E.Components; TimePickerState { initialHour: 8 }', p);
            p.state.hourChanged.connect(() => p.state = next);
            mouseClick(dial, 230, 128);
            compare(p.state, next);
            compare(next.selection, M.TimePickerSelectionMode.Hour);
            next.is24hour = false;
            mousePress(dial, 230, 128);
            next.destroy();
            tryCompare(p, "state", null);
            compare(dial._preview, -1);
            mouseRelease(dial, 230, 128);
        }
        function test_timeDraftAndCommittedValues() {
            const ti = createTemporaryObject(timeInputFactory, scene);
            const s = ti.state;
            s.hour = 7;
            s.hourInput = 13;
            verify(!s.isHourInputValid);
            compare(s.hour, 7);
            s.is24hour = true;
            verify(s.isHourInputValid);
            compare(s.hour, 13);
            s.hourInput = 24;
            s.minuteInput = 60;
            s.hour = 13;
            s.minute = 5;
            verify(s.isInputValid);
            compare(s.hourInput, 13);
            compare(s.minuteInput, 5);
            for (const bad of [-1, 60]) {
                s.hour = bad;
                s.minute = bad;
                compare(s.hour, 13);
                compare(s.minute, 5);
            }
        }
        function test_timeInputValidation() {
            const ti = createTemporaryObject(timeInputFactory, scene);
            const hEd = get(ti, "timeInputHour");
            const mEd = get(ti, "timeInputMinute");
            compare(hEd.text, "07");
            compare(mEd.text, "05");

            // The first digit is a valid PM hour; an invalid second digit must not commit.
            hEd.forceActiveFocus(Qt.TabFocusReason);
            hEd.selectAll();
            for (const c of "13") keyClick(c);
            verify(!ti.state.isHourInputValid && !ti.state.isInputValid);
            compare(ti.state.hour, 13);
            compare(ti.state.hourInput, 25);

            // Valid 12h hour "08" (still PM -> 20)
            hEd.selectAll();
            for (const c of "08") keyClick(c);
            verify(ti.state.isInputValid);
            compare(ti.state.hour, 20);
            compare(ti.state.hourInput, 20);
            verify(mEd.activeFocus);
            compare(ti.state.selection, M.TimePickerSelectionMode.Minute);

            // Invalid minute "60"
            mEd.forceActiveFocus(Qt.TabFocusReason);
            mEd.selectAll();
            for (const c of "60") keyClick(c);
            verify(!ti.state.isMinuteInputValid);

            // Valid minute "45"
            mEd.selectAll();
            for (const c of "45") keyClick(c);
            verify(ti.state.isInputValid);
            compare(ti.state.minute, 45);
            mEd.selectAll();
            keyClick("3");
            compare(mEd.text, "3");
            keyClick("0");
            compare(ti.state.minute, 30);
            ti.state.minuteInput = 62;
            verify(!ti.state.isInputValid);
            compare(ti.state.minute, 30);
            ti.state.minuteInput = 12;
            compare(ti.state.minute, 12);
            compare(mEd.text, "12");
        }

        function test_timeScroll24h() {
            const ts = createTemporaryObject(timeScrollFactory, scene);
            const h = get(ts, "timeScrollHour"), m = get(ts, "timeScrollMinute");
            compare(h.height, 120);
            compare(h.width, 100);
            mouseClick(h, 50, 105);
            tryCompare(ts.state, "hour", 0);
            mouseWheel(m, 50, 50, 0, -120);
            tryCompare(ts.state, "minute", 0);
        }

        function test_timeScrollRebindDuringMotion() {
            const ts = createTemporaryObject(timeScrollFactory, scene);
            const h = get(ts, "timeScrollHour"), m = get(ts, "timeScrollMinute");
            const next = Qt.createQmlObject(
                'import MD3E.Components; TimePickerState { initialHour: 20; initialMinute: 59; is24hour: true }', ts);
            mouseWheel(h, 50, 50, 0, -120);
            mouseWheel(m, 50, 50, 0, -120);
            verify(h.state.isScrollInProgress && m.state.isScrollInProgress);
            ts.state = next;
            verify(!h.state.isScrollInProgress && !m.state.isScrollInProgress);
            compare(h.state.selectedOption, 20);
            compare(m.state.selectedOption, 59);
            mouseWheel(m, 50, 50, 0, -120);
            next.minute = 12;
            compare(m.state.targetOption, 12);
            verify(!m.state.isScrollInProgress);
        }
        function test_vibrantTimePickerDialog() {
            const dlg = createTemporaryObject(vibrantDialogFactory, scene);
            dlg.visibleInOverlay = true;
            tryCompare(dlg, "opened", true);

            const popup = get(dlg, "timePickerDialogPopup");
            tryVerify(() => popup.width >= 216 && popup.height > 120);
            // Toggle from Scroll to Input
            mouseClick(get(win.contentItem, "tpModeBtn"));
            compare(dlg.mode, M.TimePickerDisplayMode.Input);

            mouseClick(get(win.contentItem, "tpOk"));
            tryCompare(dlg, "visibleInOverlay", false);
            compare(dlg.confirms, 1);
        }
    }
}
