import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import QtMD3E.Gallery

Item {
    id: scene
    width: 900; height: 560
    Component { id: preview; Gallery { anchors.fill: parent; currentId: "List" } }
    TestCase {
        name: "GalleryLists"
        when: windowShown
        property Item gallery
        function init() {
            gallery = createTemporaryObject(preview, scene);
            verify(waitForRendering(gallery));
            tryVerify(() => !!findChild(gallery, "readingItem-0"));
        }
        function cleanup() { Theme.reset(); }
        function get(name) {
            const obj = findChild(gallery, name);
            verify(!!obj, name);
            return obj;
        }
        function choose(name) { get("list-" + name).click(); }
        function test_expandedSurface_data() {
            return [
                { tag: "segmented-light", mode: "light", variant: "segmented" },
                { tag: "segmented-dark", mode: "dark", variant: "segmented" },
                { tag: "standard-light", mode: "light", variant: "standard" },
                { tag: "standard-dark", mode: "dark", variant: "standard" }
            ];
        }
        function test_expandedSurface(data) {
            Theme.setThemeMode(data.mode);
            choose(data.variant);
            const list = get("currentList");
            tryVerify(() => !!list.itemAtIndex(0));
            const parent = get("readingItem-0");
            const input = findChild(parent, "listItemInput");
            const indicator = get("readingExpandIndicator");
            const segmented = data.variant === "segmented";
            const gap = segmented ? M.ListItemDefaults.segmentedGap : 0;
            const inner = segmented ? Appearance.list.innerRadius : 0;
            function sample(image, item) {
                // Sample the top padding, clear of text and icons even without the symbol font.
                const p = item.mapToItem(gallery, item.width / 2, item.contentPadding.top / 2);
                return image.pixel(Math.round(p.x), Math.round(p.y));
            }
            mouseMove(gallery, 1, 1);
            tryVerify(() => Qt.colorEqual(sample(grabImage(gallery), parent), Theme.colors.surface));
            compare(input.Accessible.description, "本周的书单与笔记，已收起");
            compare(indicator.color, Theme.colors.surface);
            compare(indicator.radius, indicator.width / 2);
            mouseClick(indicator);
            mouseMove(gallery, 1, 1);
            tryVerify(() => !!findChild(gallery, "readingBook-0") && !!findChild(gallery, "readingBook-1"));
            const first = get("readingBook-0");
            const last = get("readingBook-1");
            for (const book of [first, last]) {
                verify(segmented ? book instanceof M.SegmentedListItem : book instanceof M.ListItem);
                compare(book.colors.containerColor, parent.colors.containerColor);
                compare(findChild(book, "listItemSurface").topLeftRadius, inner);
            }
            compare(findChild(parent, "listItemSupporting").item.text, "本周的书单与笔记");
            compare(input.Accessible.description, "本周的书单与笔记，已展开");
            compare(indicator.color, Theme.colors.surfaceContainer);
            compare(findChild(first, "listLabel").text, "飞鸟集");
            compare(findChild(last, "listItemSupporting").item.text, "第 6 章");
            tryCompare(findChild(parent, "listItemSurface"), "bottomLeftRadius", inner);
            tryCompare(findChild(last, "listItemSurface"), "bottomLeftRadius", Appearance.list.outerRadius);
            tryVerify(() => first.mapToItem(parent, 0, 0).y === parent.height + gap
                && last.mapToItem(first, 0, 0).y === first.height + gap);
            tryVerify(() => Qt.colorEqual(sample(grabImage(gallery), parent), Theme.colors.surface));
            const image = grabImage(gallery);
            compare(sample(image, first), Theme.colors.surface);
            compare(sample(image, last), Theme.colors.surface);
            mouseMove(first, 60, 20);
            tryVerify(() => !Qt.colorEqual(sample(grabImage(gallery), first), Theme.colors.surface));
            const hover = grabImage(gallery);
            compare(sample(hover, parent), Theme.colors.surface);
            compare(sample(hover, last), Theme.colors.surface);
            mouseClick(first);
            compare(get("listResult").text, "已操作：飞鸟集");
            verify(first.activeFocus);
            keyClick(Qt.Key_Down);
            verify(last.activeFocus);
            keyClick(Qt.Key_Return);
            compare(get("listResult").text, "已操作：小王子");
            keyClick(Qt.Key_Down);
            verify(get("readingItem-1").activeFocus);
            keyClick(Qt.Key_Up);
            verify(last.activeFocus);
            keyClick(Qt.Key_Up);
            keyClick(Qt.Key_Up);
            keyClick(Qt.Key_Space);
            mouseMove(gallery, 1, 1);
            tryCompare(get("readingPlan-0"), "height", 0);
            tryVerify(() => !findChild(gallery, "readingBook-0"));
            compare(list.currentIndex, 0);
            compare(input.Accessible.description, "本周的书单与笔记，已收起");
            compare(indicator.color, Theme.colors.surface);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Space);
            compare(get("listResult").text, "已操作：山间来信");
        }
        function test_expansionSpring() {
            const header = get("readingItem-0");
            const viewport = get("readingPlan-0");
            const next = get("readingItem-1");
            const start = next.mapToItem(header, 0, 0).y;
            let peak = 0;
            function track() { peak = Math.max(peak, viewport.height); }
            viewport.heightChanged.connect(track);
            mouseClick(header);
            const first = get("readingBook-0");
            const last = get("readingBook-1");
            const gap = M.ListItemDefaults.segmentedGap;
            const target = first.height + last.height + 2 * gap;
            tryVerify(() => peak > target && viewport.height === target);
            verify(peak >= target * 1.05 && peak <= Math.ceil(target * 1.10));
            tryVerify(() => next.mapToItem(header, 0, 0).y === start + target);
            viewport.heightChanged.disconnect(track);
            compare(last.mapToItem(first, 0, 0).y, first.height + gap);
        }
        function test_interruptExpansion() {
            const list = get("currentList");
            const parent = get("readingItem-0");
            const viewport = get("readingPlan-0");
            const input = findChild(parent, "listItemInput");
            const motion = get("readingExpansionMotion");
            mouseClick(parent);
            // A late frame can skip the peak entirely. Sample the same spring
            // at 60 Hz across the reversal, then let the real clock finish it.
            motion.pause();
            motion.advance(1 / 60);
            motion.advance(1 / 60);
            tryVerify(() => viewport.height >= parent.height / 2);
            const reversedAt = viewport.height;
            const velocity = motion.velocity;
            verify(velocity > 0);
            input.click();
            compare(motion.velocity, velocity);
            motion.advance(1 / 60);
            verify(motion.velocity > 0 && motion.velocity < velocity);
            verify(viewport.height > reversedAt, "反向后应保留速度，先减速再收起");
            motion.resume();
            tryVerify(() => !motion.running && viewport.height === 0);
            mouseClick(parent);
            mouseClick(parent);
            mouseClick(parent);
            tryVerify(() => viewport.height > parent.height);
            choose("longList");
            tryCompare(list, "count", 200);
            tryVerify(() => !!list.itemAtIndex(1));
            compare(findChild(list.itemAtIndex(1), "listLabel").text, "山间来信 2");
            choose("longList");
            choose("rtl");
            const mirrored = get("readingItem-0");
            tryVerify(() => get("readingExpandIndicator").mapToItem(mirrored, 0, 0).x < mirrored.width / 2);
            const book = get("readingBook-0");
            tryVerify(() => book.mapToItem(mirrored, 0, 0).y >= mirrored.height);
            mouseClick(book);
            verify(book.activeFocus);
            choose("expandable");
            tryVerify(() => !findChild(gallery, "readingBook-0"));
            compare(list.currentIndex, 0);
            const mirroredInput = findChild(mirrored, "listItemInput");
            compare(mirroredInput.Accessible.description, "本周的书单与笔记");
            choose("expandable");
            mouseClick(mirrored);
            choose("singleSelect");
            tryCompare(get("readingPlan-0"), "height", 0);
            verify(!findChild(gallery, "readingExpandIndicator"));
            choose("singleAction");
            compare(mirroredInput.Accessible.description, "本周的书单与笔记，已收起");
        }
        function test_preview() {
            compare(get("pageHeading").text, "Lists 列表");
            const list = get("currentList");
            verify(list instanceof ListView);
            tryVerify(() => !!list.itemAtIndex(0));
            const row = list.itemAtIndex(0);
            const first = get("readingItem-0");
            verify(first instanceof M.SegmentedListItem);
            compare(get("readingItem-1").mapToItem(first, 0, 0).y - first.height, M.ListItemDefaults.segmentedGap);
            const label = findChild(first, "listLabel");
            tryVerify(() => label.visible && label.height > 0 && first.height === 72);
            compare(label.text, "阅读计划");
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
