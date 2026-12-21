import QtQuick
import QtTest
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 900; height: 560
    Gallery { id: gallery; anchors.fill: parent; currentId: "List" }
    TestCase {
        name: "GalleryLists"
        when: windowShown
        function get(name) {
            const obj = findChild(gallery, name);
            verify(!!obj, name);
            return obj;
        }
        function choose(name) { get("list-" + name).click(); }
        function test_preview() {
            compare(get("pageHeading").text, "Lists 列表");
            const list = get("currentList");
            verify(list instanceof M.List);
            tryVerify(() => list.itemAtIndex(0) instanceof M.ListItem);
            const first = list.itemAtIndex(0);
            compare(list.variant, "segmented"); verify(first.expandable);
            const label = findChild(first, "listLabel");
            tryVerify(() => label.visible && label.height > 0 && first.headerHeight === 64);
            compare(label.text, "阅读计划");
            mouseClick(first); tryVerify(() => first.height > first.headerHeight);
            mouseClick(first, 20, 20); tryCompare(first, "height", first.headerHeight);
            choose("standard"); choose("dividers"); verify(list.valid && list.dividers);
            choose("multiSelect"); mouseClick(first); compare(list.selectedIndexes, [0]);
            choose("singleSelect"); compare(list.selectedIndexes, []);
            choose("multiAction"); tryCompare(first, "actionCount", 2);
            const share = findChild(first, "listAction1");
            tryVerify(() => share.x > 0 && share.mapToItem(first, 0, 0).x + share.width <= first.width);
            mouseClick(share); verify(get("listResult").text.includes("分享"));
            choose("rtl"); tryVerify(() => list.itemAtIndex(0)?.rtl);
            choose("disabled"); verify(!list.itemAtIndex(2).enabled);
            choose("dragged"); verify(list.itemAtIndex(1).dragged);
            choose("readOnly"); verify(!list.itemAtIndex(0).interactive);
            choose("longList"); tryCompare(list, "count", 200);
        }
    }
}
