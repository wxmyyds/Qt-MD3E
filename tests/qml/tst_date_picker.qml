import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 800; height: 720
    Component {
        id: factory
        M.DatePicker {
            x: 120; y: 50
            date: "2024-02-29"
            locale: Qt.locale("en_US")
            property int commits: 0
            property int cancels: 0
            onAccepted: ++commits
            onRejected: ++cancels
        }
    }
    TestCase {
        name: "DatePicker"
        when: windowShown
        property var picker
        function init() {
            picker = createTemporaryObject(factory, scene);
            verify(picker.valid);
        }
        function cleanup() {
            picker.reject();
            tryVerify(() => !findChild(scene.Window.window.contentItem, "datePanel"));
            Theme.reset();
        }
        function get(name) {
            const item = findChild(scene.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }
        function open(mode) {
            picker.variant = mode;
            picker.open();
            tryCompare(picker, "opened", true);
        }
        function type(field, s) {
            field.forceActiveFocus(Qt.TabFocusReason);
            field.selectAll();
            for (const c of s) keyClick(c);
            compare(field.text, s);
        }
        function expectDay(s) {
            tryVerify(() => scene.Window.window.activeFocusItem?.objectName === "day-" + s, 1200);
        }
        function test_valid() {
            for (const d of ["1900-02-29", "2024-04-31", "0000-01-01", "2024-1-01", "2024-00-15"]) {
                picker.date = d;
                verify(!picker.valid && !picker.visible);
            }
            picker.date = "2000-02-29";
            verify(picker.valid);
            picker.selectionMode = "range";
            verify(!picker.valid);
            picker.variant = "modal";
            picker.endDate = "2000-02-28";
            verify(!picker.valid);
            picker.endDate = picker.date;
            verify(picker.valid);
            picker.minimumDate = "2025-01-01";
            verify(!picker.valid);
        }
        function test_entry() {
            const field = get("dateFieldEdit");
            compare(field.text, "02/29/2024");
            mouseClick(field, 28, 20);
            verify(field.activeFocus && !picker.opened);
            type(field, "2.29.2023");
            keyClick(Qt.Key_Return);
            verify(get("dateField").failed);
            compare(picker.commits, 0);
            type(field, "3 2 2024");
            keyClick(Qt.Key_Tab);
            compare(picker.date, "2024-03-02");
            compare(field.text, "03/02/2024");
            picker.locale = Qt.locale("zh_CN");
            compare(field.text, "2024/03/02");
            type(field, "20240229");
            keyClick(Qt.Key_Return);
            compare(picker.date, "2024-02-29");
            compare(picker.commits, 2);
        }
        function test_limitsAndReopen() {
            picker.minimumDate = "2024-02-28";
            picker.maximumDate = "2024-03-01";
            open("input");
            type(get("dateStartEdit"), "03/02/2024");
            keyClick(Qt.Key_Return);
            verify(get("dateStart").failed && !get("dateConfirm").enabled);
            picker.accept();
            verify(picker.opened && picker.commits === 0);
            type(get("dateStartEdit"), "03/01/2024");
            mouseClick(get("dateCancel"));
            tryVerify(() => !findChild(scene.Window.window.contentItem, "datePanel"));
            open("input");
            compare(get("dateStartEdit").text, "02/29/2024");
            type(get("dateStartEdit"), "02/28/2024");
            keyClick(Qt.Key_Return);
            compare(picker.date, "2024-02-28");
            compare(picker.commits, 1);
            compare(picker.cancels, 1);
        }
        function test_docked() {
            mouseClick(get("dateOpen"));
            tryCompare(picker, "opened", true);
            const panel = get("datePanel");
            compare(panel.width, 360);
            compare(panel.height, 412);
            mouseClick(get("day-2024-02-20"));
            compare(picker.date, "2024-02-29");
            mouseClick(get("dateNext"));
            tryCompare(panel, "height", 460);
            mouseClick(get("dateMonthMenu"));
            tryVerify(() => get("dateChoices").activeFocus);
            mouseClick(get("dateOption-1"));
            tryVerify(() => !panel.choosing);
            keyClick(Qt.Key_Y, Qt.ShiftModifier);
            tryVerify(() => panel.years);
            keyClick(Qt.Key_Escape);
            verify(!panel.choosing && picker.opened);
            mouseClick(get("dateCancel"));
            compare(picker.cancels, 1);
            compare(picker.date, "2024-02-29");
        }
        function test_keys() {
            open("modal");
            expectDay("2024-02-29");
            keyClick(Qt.Key_Right);
            expectDay("2024-03-01");
            keyClick(Qt.Key_End);
            expectDay("2024-03-31");
            const pages = get("datePages"), day = get("day-2024-03-31");
            verify(day.mapToItem(pages, 0, 48).y <= pages.height);
            keyClick(Qt.Key_PageUp);
            expectDay("2024-02-29");
            keyClick(Qt.Key_PageDown, Qt.ShiftModifier);
            expectDay("2025-02-28");
            keyClick(Qt.Key_Return);
            compare(picker.date, "2025-02-28");
            compare(picker.commits, 1);
        }
        function test_swipe() {
            open("modal");
            const pages = get("datePages"), panel = get("datePanel"), initial = panel.month;
            const touch = touchEvent(pages);
            touch.press(0, pages, 310, 80).commit();
            for (const x of [280, 250, 190, 110, 40]) {
                touch.move(0, pages, x, 80).commit();
                wait(20);
            }
            touch.release(0, pages, 40, 80).commit();
            tryCompare(panel, "month", initial + 1, 1500);
            compare(panel.calendar.start, "2024-02-29");
            verify(!scene.Window.window.activeFocusItem.objectName.startsWith("day-2024-02-"));
            compare(picker.commits, 0);
        }
        function test_range() {
            picker.variant = "modal"; picker.selectionMode = "range";
            picker.endDate = "2024-03-04";
            open("modal");
            compare(get("datePanel").width, scene.width);
            const pages = get("datePages");
            verify(get("day-2024-02-01").mapToItem(pages, 0, 0).y < 50);
            verify(get("day-2024-03-02").inRange);
            mouseClick(get("day-2024-02-25"));
            verify(!get("dateSave").enabled);
            mouseClick(get("day-2024-02-22"));
            mouseClick(get("day-2024-03-03"));
            verify(get("dateSave").enabled && get("day-2024-02-29").inRange);
            compare(picker.date, "2024-02-29");
            mouseClick(get("dateSave"));
            compare(picker.date, "2024-02-22");
            compare(picker.endDate, "2024-03-03");
        }
        function test_input() {
            picker.variant = "input"; picker.selectionMode = "range";
            open("input");
            type(get("dateEndEdit"), "02/26/2024");
            verify(!get("dateConfirm").enabled);
            type(get("dateStartEdit"), "02-20-2024");
            mouseClick(get("dateSwitch"));
            tryVerify(() => get("datePanel").full);
            tryVerify(() => !!findChild(scene.Window.window.contentItem, "day-2024-02-26"));
            verify(get("day-2024-02-26").selected);
            mouseClick(get("dateSwitch"));
            tryVerify(() => get("dateStartEdit").activeFocus);
            compare(get("dateStartEdit").text, "02/20/2024");
            mouseClick(get("dateConfirm"));
            compare(picker.endDate, "2024-02-26");
            compare(picker.date, "2024-02-20");
        }
        function test_states_data() { return [{tag:"light",dark:false}, {tag:"darkRTL",dark:true}]; }
        function test_states(data) {
            Theme.setDark(data.dark);
            picker.LayoutMirroring.enabled = data.dark;
            picker.minimumDate = "2024-02-20"; picker.maximumDate = "2024-02-29";
            open("modal");
            const selected = get("day-2024-02-29"), other = get("day-2024-02-28");
            compare(selected.width, 48);
            compare(findChild(selected, "dateFace").color, Theme.colors.primary);
            verify(selected.Accessible.name.includes("2024"));
            verify(findChild(selected, "dateFocus").visible);
            verify(!get("day-2024-02-19").enabled && !get("dateNext").enabled);
            compare(selected.mapToItem(scene, 0, 0).x < other.mapToItem(scene, 0, 0).x, data.dark);
            mouseMove(other, 20, 20);
            tryCompare(findChild(other, "dateState"), "activeState", "hovered");
            mousePress(other, 22, 22);
            verify(findChild(other, "dateRipple").active);
            mouseRelease(other, 22, 22);
            mouseClick(scene, 25, 30);
            tryCompare(picker, "cancels", 1);
            compare(picker.date, "2024-02-29");
        }
    }
}
