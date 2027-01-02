import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    id: scene
    width: 1180
    height: 800
    Gallery { id: gallery; anchors.fill: parent; currentId: "Search" }

    TestCase {
        name: "GallerySearch"
        when: windowShown

        function get(name) {
            const item = findChild(scene.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function choose(option) { get("search-" + option).click(); }

        function waitForState(value) {
            const state = get("currentSearchBar").state;
            tryVerify(() => state.targetValue === value && state.currentValue === value && !state.isAnimating);
        }

        function openSearch() {
            const bar = get("currentSearchBar");
            const collapsed = findChild(bar, "searchInput");
            verify(collapsed.visible);
            mouseClick(bar);
            waitForState(M.SearchBarState.Expanded);
            const field = findChild(get("searchHeader"), "searchInput");
            verify(field.visible && !collapsed.visible && field !== collapsed);
            tryCompare(scene.Window.window, "activeFocusItem", field);
            return field;
        }

        function cleanup() {
            const bar = get("currentSearchBar");
            bar.state.animateToCollapsed();
            waitForState(M.SearchBarState.Collapsed);
            findChild(bar, "searchInput").textFieldState.text = "";
            get("searchPreview").contained = true;
            const settings = get("componentPage").search;
            settings.enabled = true;
            settings.rtl = false;
            settings.layout = "auto";
            Theme.reset();
        }

        function test_dockedSelection() {
            Theme.setDark(false);
            compare(get("pageHeading").text, "Search 搜索");
            const bar = get("currentSearchBar");
            verify(bar instanceof M.SearchBar);
            const preview = get("searchPreview");
            tryCompare(bar, "width", preview.width - 48);
            compare(bar.mapToItem(preview, 0, 0).x, 24);
            const layout = get("searchLayout");
            verify(layout.active && layout.item instanceof M.ExpandedDockedSearchBarWithGap);
            const input = openSearch();
            const list = get("searchResults");
            verify(list instanceof ListView);
            tryVerify(() => list.itemAtIndex(0) instanceof M.ListItem);
            const status = get("searchStatus");
            verify(status.text.startsWith("搜索历史"));
            const term = findChild(list.itemAtIndex(0), "listItemHeadline").item.text;
            mouseClick(list.itemAtIndex(0));
            tryCompare(input, "text", term);
            tryVerify(() => status.text === "搜索结果 · " + list.count + " 条" && list.count > 0);
            tryVerify(() => !!list.itemAtIndex(0)?.supportingContent);
            const label = findChild(list.itemAtIndex(0), "listItemHeadline").item.text;
            mouseClick(list.itemAtIndex(0));
            waitForState(M.SearchBarState.Collapsed);
            compare(findChild(bar, "searchInput").text, label);
            verify(get("searchSelection").text.includes("已选择：" + label));
        }

        function test_fullScreenKeyboard() {
            Theme.setDark(true);
            choose("fullScreen");
            choose("rtl");
            const layout = get("searchLayout");
            verify(layout.item instanceof M.ExpandedFullScreenContainedSearchBar);
            const input = openSearch();
            const status = get("searchStatus");
            const list = get("searchResults");
            keyClick(Qt.Key_C);
            keyClick(Qt.Key_A);
            keyClick(Qt.Key_R);
            tryCompare(list, "count", 2);
            compare(status.text, "搜索建议 · 2 条");
            tryVerify(() => !!list.itemAtIndex(0));
            verify(list.itemAtIndex(0).LayoutMirroring.enabled);
            keyClick(Qt.Key_Return);
            tryCompare(status, "text", "搜索结果 · 2 条");
            compare(input.text, "car");
            tryVerify(() => !input.activeFocus);
            const clear = findChild(input, "searchClear");
            verify(clear instanceof M.IconButton && clear.visible);
            mouseClick(clear);
            tryVerify(() => input.activeFocus && input.text === "");
            tryVerify(() => list.itemAtIndex(0)?.modelData.label === "car");
            keyClick(Qt.Key_Z);
            tryCompare(list, "count", 0);
            verify(get("searchEmpty").visible);
            keyClick(Qt.Key_Tab);
            tryVerify(() => findChild(input, "searchBack")?.activeFocus);
            keyClick(Qt.Key_Tab);
            tryVerify(() => findChild(input, "searchClear")?.activeFocus);
            keyClick(Qt.Key_Space);
            tryVerify(() => input.activeFocus && input.text === "");
            keyClick(Qt.Key_Down);
            tryVerify(() => list.activeFocus);
            keyClick(Qt.Key_Escape);
            waitForState(M.SearchBarState.Collapsed);
            choose("docked");
            verify(layout.item instanceof M.ExpandedDockedSearchBarWithGap);
            const docked = openSearch();
            mouseClick(findChild(docked, "searchBack"));
            waitForState(M.SearchBarState.Collapsed);
        }

        function test_autoLayoutUsesPreviewWidth() {
            const layout = get("searchLayout");
            const originalWidth = scene.width;
            try {
                scene.width = 900;
                tryVerify(() => layout.item instanceof M.ExpandedFullScreenContainedSearchBar);
                const input = openSearch();
                keyClick(Qt.Key_A);
                compare(input.text, "a");
                scene.width = originalWidth;
                tryVerify(() => layout.item instanceof M.ExpandedDockedSearchBarWithGap);
                tryVerify(() => scene.Window.window.activeFocusItem?.text === "a");
                keyClick(Qt.Key_Escape);
                waitForState(M.SearchBarState.Collapsed);
            } finally {
                scene.width = originalWidth;
            }
        }

        function test_connectedLayouts() {
            const layout = get("searchLayout");
            mouseClick(get("searchStyle"));
            verify(layout.item instanceof M.ExpandedDockedSearchBar);
            openSearch();
            keyClick(Qt.Key_Escape);
            waitForState(M.SearchBarState.Collapsed);
            choose("fullScreen");
            verify(layout.item instanceof M.ExpandedFullScreenSearchBar);
            const input = openSearch();
            mouseClick(findChild(input, "searchBack"));
            waitForState(M.SearchBarState.Collapsed);
        }

        function test_disabledAndContrast() {
            const bar = get("currentSearchBar");
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                compare(get("searchPreview").color, Theme.colors.surfaceContainerLowest);
                verify(!Qt.colorEqual(get("searchPreview").color, bar.colors.containerColor));
            }
            choose("enabled");
            verify(!bar.enabled && !findChild(bar, "searchInput").enabled);
            mouseClick(bar);
            compare(bar.state.targetValue, M.SearchBarState.Collapsed);
        }
    }
}
