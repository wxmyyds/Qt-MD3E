import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    width: 900; height: 560
    Gallery { id: gallery; anchors.fill: parent; currentId: "DatePicker" }
    TestCase {
        name: "GalleryDatePicker"
        when: windowShown
        function get(name) {
            const obj = findChild(gallery.Window.window.contentItem, name);
            verify(!!obj, name);
            return obj;
        }
        function test_preview() {
            const picker = get("currentDatePicker");
            tryVerify(() => picker.visible && picker.docked);
            picker.date = "2025-03-31";
            mouseClick(get("dateOpen"));
            const last = get("day-2025-03-31");
            tryVerify(() => last.activeFocus && !picker.opened);
            verify(!last.visualFocus);
            verify(last.mapToItem(get("datePages"), 0, 48).y <= get("datePages").height + 1);
            tryCompare(picker, "opened", true);
            const panel = get("datePanel"), pages = get("datePages"), win = gallery.Window.window.contentItem;
            verify(panel.mapToItem(win, 0, 0).y >= picker.mapToItem(win, 0, picker.height).y - 1);
            verify(get("day-2025-03-31").mapToItem(pages, 0, 48).y <= pages.height + 1);
            verify(get("dateConfirm").mapToItem(win, 0, 48).y <= win.height);
            mouseClick(get("dateCancel"));
            tryVerify(() => !findChild(win, "datePanel"));
            picker.date = "2024-02-29";
            compare(get("dateFieldEdit").text, "2024/02/29");
            get("date-english").click();
            compare(get("dateFieldEdit").text, "02/29/2024");
            get("date-modal").click();
            mouseClick(get("openDatePicker"));
            tryCompare(picker, "opened", true);
            mouseClick(get("day-2024-02-15"));
            mouseClick(get("dateConfirm"));
            tryVerify(() => !findChild(gallery.Window.window.contentItem, "datePanel"));
            verify(get("dateResult").text.includes("2024-02-15"));
            get("date-range").click();
            get("date-input").click();
            get("date-rtl").click();
            verify(picker.range && picker.mirrored);
            mouseClick(get("openDatePicker"));
            tryCompare(picker, "opened", true);
            verify(get("dateEndEdit").visible);
            keyClick(Qt.Key_Escape);
            tryCompare(picker, "opened", false);
            get("date-docked").click();
            verify(picker.valid && !picker.range);
            get("dateClear").click();
            compare(picker.date, "");
            picker.date = "1901-02-01";
            get("date-bounded").click();
            verify(picker.valid && picker.visible && !picker.date);
            get("date-enabled").click();
            picker.open();
            verify(!picker.enabled && !picker.opened);
        }
    }
}
