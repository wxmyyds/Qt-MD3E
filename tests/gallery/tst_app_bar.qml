import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    id: scene
    width: 1180
    height: 800
    Gallery { id: gallery; anchors.fill: parent; currentId: "AppBar" }

    TestCase {
        name: "GalleryAppBar"
        when: windowShown

        function get(name, parent = gallery) {
            const item = findChild(parent, name);
            verify(!!item, name);
            return item;
        }

        function choose(option) { get("appbar-" + option).click(); }
        function current() { return get("appBarLoader").item; }

        function cleanup() {
            if (current() instanceof M.SearchTopAppBar) {
                current().state.snapTo(0);
                get("appBarInput", current()).textFieldState.text = "";
            }
            gallery.currentId = "AppBar";
            const settings = get("componentPage").appBar;
            settings.variant = "medium";
            settings.centered = false;
            settings.subtitle = false;
            settings.rtl = false;
            settings.scrollMode = "exitUntilCollapsed";
            get("appBarFlickable").cancelFlick();
            get("appBarFlickable").contentY = 0;
            const sort = get("appBarSort", current());
            if (sort.checked) mouseClick(sort);
            Theme.reset();
        }

        function test_variants_data() {
            return [
                { tag: "small", type: M.TopAppBar, height: 64, withSubtitle: 64 },
                { tag: "medium", type: M.MediumFlexibleTopAppBar, height: 112, withSubtitle: 136 },
                { tag: "large", type: M.LargeFlexibleTopAppBar, height: 120, withSubtitle: 152 }
            ];
        }

        function test_variants(data) {
            compare(get("pageHeading").text, "App bars 应用栏");
            choose(data.tag);
            const bar = current();
            verify(bar instanceof data.type && bar.visible);
            const directory = get("appBarDirectory");
            tryCompare(bar, "height", data.height);
            compare(bar.height, bar.implicitHeight);
            compare(directory.y, bar.expandedHeight);
            compare(bar.titleHorizontalAlignment, Qt.AlignLeft);
            verify(!bar.subtitle);
            choose("subtitle");
            tryCompare(bar, "height", data.withSubtitle);
            compare(directory.y, data.withSubtitle);
            verify(get("appBarSubheading", bar).text.includes(gallery.pages.length));
            const title = get("appBarHeading", bar);
            const home = get("appBarHome", bar);
            const sort = get("appBarSort", bar);
            verify(home instanceof M.IconButton && sort instanceof M.IconToggleButton);
            compare(home.Accessible.name, "打开设计令牌");
            compare(sort.Accessible.name, "反转目录顺序");
            verify(home.mapToItem(bar, 0, 0).x < sort.mapToItem(bar, 0, 0).x);
            choose("rtl");
            verify(home.mapToItem(bar, 0, 0).x > sort.mapToItem(bar, 0, 0).x);
            compare(title.effectiveHorizontalAlignment, Text.AlignRight);
            choose("centered");
            if (data.tag === "small") verify(current() instanceof M.CenterAlignedTopAppBar);
            compare(get("appBarHeading", current()).effectiveHorizontalAlignment, Text.AlignHCenter);
            choose("subtitle");
            tryCompare(directory, "y", data.height);
        }

        function test_actions() {
            const rows = get("appBarRows");
            const first = gallery.pages[0].label;
            const last = gallery.pages[gallery.pages.length - 1].label;
            verify(rows.itemAt(0).text.includes(first));
            const sort = get("appBarSort", current());
            mouseClick(sort);
            verify(sort.checked);
            tryVerify(() => rows.itemAt(0)?.text.includes(last));
            sort.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            verify(!sort.checked);
            tryVerify(() => rows.itemAt(0)?.text.includes(first));
            mouseClick(get("appBarHome", current()));
            compare(gallery.currentId, "tokens");
        }

        function test_scroll() {
            choose("large");
            choose("subtitle");
            const bar = current();
            const list = get("appBarFlickable");
            const directory = get("appBarDirectory");
            const height = list.height;
            const extent = list.contentHeight;
            compare(bar.scrollBehavior.flickable, list);
            compare(list.mapToItem(bar, 0, 0).y, 0);
            verify(extent > height);
            list.flick(0, -950);
            tryVerify(() => list.contentY > 88);
            tryCompare(list, "moving", false);
            tryCompare(bar, "height", 64);
            compare(list.height, height);
            compare(list.contentHeight, extent);
            compare(directory.y, 152);
            list.contentY = 50;
            compare(bar.height, 64);
            list.contentY = 0;
            compare(bar.height, 152);
            choose("pinned");
            list.contentY = 200;
            compare(bar.height, 152);
            verify(bar.scrollBehavior.isPinned);
            choose("enterAlways");
            compare(list.contentY, 0);
            list.contentY = 200;
            compare(bar.height, 64);
            list.contentY = 160;
            compare(bar.height, 104);
            compare(list.contentY, 160);
            choose("exitUntilCollapsed");
            compare(bar.height, 152);
            compare(list.contentY, 0);
        }

        function test_search() {
            Theme.setDark(true);
            choose("search");
            const bar = current();
            verify(bar instanceof M.SearchTopAppBar);
            compare(bar.searchBarWidth, M.SearchBarWidth.Bounded);
            compare(bar.searchBarHorizontalAlignment, Qt.AlignHCenter);
            choose("align-0");
            compare(bar.searchBarHorizontalAlignment, Qt.AlignLeft);
            choose("adaptiveWidth");
            compare(bar.searchBarWidth.maxWidth, Infinity);
            verify(!get("appbar-centered").visible && !get("appbar-subtitle").visible);
            verify(!get("appbar-pinned").visible && get("appbar-rtl").visible);
            choose("rtl");
            const list = get("appBarFlickable");
            compare(bar.height, 64);
            compare(bar.scrollBehavior.flickable, list);
            list.contentY = 180;
            compare(bar.height, 0);
            compare(get("appBarDirectory").y, 64);
            list.contentY = 100;
            compare(bar.height, 64);
            const collapsed = get("appBarInput", bar);
            mouseClick(collapsed);
            tryCompare(bar.state, "progress", 1);
            const overlay = scene.Window.window.contentItem;
            tryVerify(() => scene.Window.window.activeFocusItem?.objectName === "appBarInput");
            const editor = scene.Window.window.activeFocusItem;
            verify(editor !== collapsed && editor.visible);
            compare(editor.textFieldState, collapsed.textFieldState);
            const results = get("appBarResults", overlay);
            verify(results instanceof ListView);
            keyClick(Qt.Key_C);
            keyClick(Qt.Key_H);
            keyClick(Qt.Key_I);
            keyClick(Qt.Key_P);
            tryCompare(results, "count", 1);
            tryVerify(() => results.itemAtIndex(0) instanceof M.ListItem);
            verify(results.itemAtIndex(0).LayoutMirroring.enabled);
            verify(get("listItemHeadline", results.itemAtIndex(0)).item.text.includes("Chip"));
            keyClick(Qt.Key_Return);
            tryVerify(() => results.activeFocus);
            mouseClick(results.itemAtIndex(0));
            tryCompare(gallery, "currentId", "Chip");
            tryCompare(bar.state, "progress", 0);
        }
    }
}
