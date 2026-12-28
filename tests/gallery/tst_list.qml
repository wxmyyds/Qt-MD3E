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
            verify(list instanceof ListView);
            tryVerify(() => !!list.itemAtIndex(0));
            const row = list.itemAtIndex(0);
            const first = get("readingItem-0");
            verify(first instanceof M.SegmentedListItem);
            compare(list.spacing, M.ListItemDefaults.segmentedGap);
            const label = findChild(first, "listLabel");
            tryVerify(() => label.visible && label.height > 0 && first.height === 72);
            compare(label.text, "阅读计划");
            mouseClick(first);
            tryVerify(() => row.height > first.height && findChild(row, "readingPlan").visible);
            mouseClick(first, 20, 20);
            tryVerify(() => row.height === first.height);
            choose("standard");
            choose("dividers");
            const item = get("readingItem-0");
            verify(item instanceof M.ListItem && findChild(row, "readingDivider").visible);
            choose("multiSelect");
            mouseClick(item);
            verify(item.checked && get("listResult").text === "已选：1 项");
            mouseClick(get("readingItem-1"));
            verify(item.checked && get("readingItem-1").checked);
            choose("singleSelect");
            compare(get("listResult").text, "已选：0 项");
            mouseClick(item);
            verify(item.selected);
            mouseClick(get("readingItem-1"));
            verify(!item.selected && get("readingItem-1").selected);
            keyClick(Qt.Key_Up);
            compare(list.currentIndex, 0);
            keyClick(Qt.Key_Space);
            verify(item.selected && !get("readingItem-1").selected);
            choose("multiAction");
            const share = findChild(item, "listAction1");
            tryVerify(() => share.x > 0 && share.mapToItem(item, 0, 0).x + share.width <= item.width);
            mouseClick(share);
            compare(get("listResult").text, "分享：阅读计划");
            choose("rtl");
            const mirrored = get("readingItem-0");
            tryVerify(() => findChild(mirrored, "listAction1").mapToItem(mirrored, 0, 0).x < mirrored.width / 2);
            choose("disabled");
            verify(!get("readingItem-2").enabled);
            choose("dragged");
            verify(get("readingItem-1").interactionSource.dragged);
            choose("readOnly");
            verify(mirrored.onClick === null && mirrored.onCheckedChange === null);
            mouseClick(mirrored);
            compare(get("listResult").text, "只读列表");
            choose("longList");
            tryCompare(list, "count", 200);
            list.positionViewAtEnd();
            tryVerify(() => !!list.itemAtIndex(199));
            compare(findChild(list.itemAtIndex(199), "listLabel").text, "归档 200");
        }
    }
}
