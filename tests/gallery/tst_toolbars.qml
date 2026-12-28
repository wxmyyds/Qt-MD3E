import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 900
    height: 640
    Gallery { id: gallery; anchors.fill: parent; currentId: "Toolbar" }

    TestCase {
        name: "GalleryToolbars"
        when: windowShown

        function get(name, parentItem = gallery) {
            const item = findChild(parentItem, name);
            verify(!!item, name);
            return item;
        }

        function choose(option) { get("toolbar-" + option).click(); }

        function reveal(item) {
            const page = get("componentPage");
            const view = page.contentItem;
            const y = item.mapToItem(page, 0, 0).y + view.contentY;
            view.contentY = Math.max(0, Math.min(y - 16, page.contentHeight - page.availableHeight));
            tryVerify(() => {
                const top = item.mapToItem(page, 0, 0).y;
                return top >= 0 && top + item.height <= page.availableHeight;
            });
        }

        function cleanup() {
            const menu = get("toolbarOverflow");
            menu.expanded = false;
            tryCompare(get("dropdownMenuPopup", menu), "visible", false);
            gallery.inspectorOpen = true;
            const page = get("componentPage");
            page.toolbar.enabled = true;
            page.toolbar.scrollMode = "static";
            page.toolbar.direction = "horizontal";
            page.toolbar.variant = "standard";
            page.toolbar.showFab = true;
            page.toolbar.expanded = true;
            get("toolbarFlickable").contentY = 0;
            page.contentItem.contentY = 0;
            Theme.reset();
        }

        function test_comparison() {
            compare(get("pageHeading").text, "Toolbars 工具栏");
            const standard = get("toolbarStandard");
            const vibrant = get("toolbarVibrant");
            verify(standard instanceof M.HorizontalFloatingToolbar && vibrant instanceof M.HorizontalFloatingToolbar);
            verify(standard.visible && vibrant.visible);
            compare(standard.height, 64);
            compare(vibrant.height, 64);
            const first = standard.content[0];
            const second = vibrant.content[0];
            verify(first instanceof M.IconToggleButton && !first.checked);
            compare(first.Accessible.name, "随机播放");
            reveal(standard);
            mouseMove(first);
            tryVerify(() => first.hovered);
            mousePress(first);
            verify(first.down);
            mouseRelease(first);
            verify(first.checked && !second.checked);
            tryCompare(first.background, "color", Appearance.toolbar.standardSelectedContainerColor);
            Theme.setDark(true);
            compare(standard.colors.toolbarContainerColor, Theme.colors.surfaceContainer);
            compare(vibrant.colors.toolbarContainerColor, Theme.colors.primaryContainer);
            compare(get("toolbarShuffleIcon", second).color, Theme.colors.onPrimaryContainer);
            reveal(vibrant);
            mouseClick(second);
            tryCompare(second.background, "color", Appearance.toolbar.vibrantSelectedContainerColor);
            choose("enabled");
            verify(!second.enabled && !get("toolbarMore").enabled && !get("toolbarPlay", get("toolbarHorizontal")).enabled);
            mouseClick(second);
            verify(second.checked);
            choose("enabled");
            mouseClick(second);
            verify(!second.checked);
            reveal(standard);
            mouseClick(first);
            verify(!first.checked);
        }

        function test_overflow() {
            const bar = get("toolbarDocked");
            const more = get("toolbarMore");
            const menu = get("toolbarOverflow");
            verify(bar instanceof M.FlexibleBottomAppBar && menu instanceof M.DropdownMenu);
            const popup = get("dropdownMenuPopup", menu);
            const items = get("toolbarOverflowItems", menu);
            compare(bar.width, bar.parent.width);
            compare(bar.height, 64);
            function checkOrder() {
                const actions = Array.from(bar.content).filter(item => item instanceof M.IconButton);
                compare(actions.length, bar.directCount + 1);
                compare(actions[actions.length - 1], more);
                tryVerify(() => actions.every((item, i) => item.width === 48 && item.height === 48
                    && item.y === 8 && (i === 0 || item.x > actions[i - 1].x)));
                compare(more.mapToItem(bar, more.width, 0).x, bar.width - bar.contentPadding.end);
            }
            checkOrder();
            const hidden = items.count;
            const action = items.itemAt(0).modelData.text;
            reveal(bar);
            mouseClick(more);
            tryCompare(popup, "opened", true);
            const entry = get("toolbarMenuItem-0", gallery.Window.window.contentItem);
            verify(entry instanceof M.DropdownMenuItem);
            compare(get("menuItemText", entry).item.text, action);
            mouseClick(entry);
            tryCompare(popup, "visible", false);
            verify(!menu.expanded);
            compare(get("toolbarStatus").text, "最近操作 · " + action);
            gallery.inspectorOpen = false;
            tryVerify(() => items.count < hidden);
            tryVerify(() => bar.width > 590);
            verify(!items.model.some(entry => entry.text === action));
            const promoted = bar.content.find(item => item instanceof M.IconButton && item.Accessible.name === action);
            verify(!!promoted && promoted.visible);
            checkOrder();
            verify(promoted.mapToItem(bar, 0, 0).x + promoted.width <= more.mapToItem(bar, 0, 0).x);
            gallery.inspectorOpen = true;
            tryVerify(() => items.count === hidden);
            checkOrder();
        }

        function test_fabAndMainAction() {
            const player = get("toolbarPlayer");
            reveal(player);
            const bar = get("toolbarHorizontal");
            const play = get("toolbarPlay", bar);
            const fab = get("toolbarAdd", bar);
            verify(bar instanceof M.HorizontalFloatingToolbar && bar.visible && bar.expanded);
            verify(!!bar.floatingActionButton && !bar.leadingContent && !bar.trailingContent);
            compare(fab.Accessible.name, "添加曲目");
            tryCompare(fab, "width", 56);
            choose("expanded");
            tryCompare(fab, "width", 80);
            verify(!play.enabled && fab.enabled);
            const count = player.tracks.length;
            mouseClick(fab);
            compare(player.tracks.length, count + 1);
            choose("vibrant");
            compare(bar.colors.toolbarContainerColor, Theme.colors.primaryContainer);
            compare(get("toolbarAdd", bar).containerColor, bar.colors.fabContainerColor);
            choose("showFab");
            verify(!bar.floatingActionButton && !!bar.leadingContent && !!bar.trailingContent);
            tryCompare(bar, "width", 64);
            verify(play.enabled);
            const playing = player.playing;
            mouseClick(play);
            compare(player.playing, !playing);
            choose("vertical");
            const vertical = get("toolbarVertical");
            verify(vertical instanceof M.VerticalFloatingToolbar && vertical.visible && !bar.visible);
            tryCompare(vertical, "height", 64);
            const current = player.current;
            choose("expanded");
            mouseClick(get("toolbarPlay", vertical));
            compare(player.current, current);
            compare(player.playing, playing);
            tryVerify(() => vertical.height > 64 && vertical.height < 168);
            choose("expanded");
            choose("expanded");
            tryCompare(vertical, "height", 168);
            choose("showFab");
            tryCompare(get("toolbarAdd", vertical), "width", 56);
        }

        function test_scrollModes() {
            const list = get("toolbarFlickable");
            const player = get("toolbarPlayer");
            reveal(player);
            const horizontal = get("toolbarHorizontal");
            verify(!horizontal.scrollBehavior && horizontal.expanded);
            list.contentY = 160;
            verify(horizontal.expanded);
            choose("collapse");
            compare(list.contentY, 0);
            list.flick(0, -900);
            tryVerify(() => !horizontal.expanded);
            tryCompare(list, "moving", false);
            verify(!horizontal.scrollBehavior && !get("toolbar-expanded").checked);
            list.contentY = 0;
            verify(horizontal.expanded && get("toolbar-expanded").checked);
            choose("exit");
            for (const direction of ["horizontal", "vertical", "docked"]) {
                choose(direction);
                const bar = get(({horizontal: "toolbarHorizontal", vertical: "toolbarVertical", docked: "toolbarBottom"})[direction]);
                verify(bar.visible);
                compare(bar.scrollBehavior.flickable, list);
                compare(list.contentY, 0);
                list.contentY = 180;
                if (direction === "docked") {
                    verify(bar instanceof M.FlexibleBottomAppBar && !get("toolbar-expanded").visible && !get("toolbar-collapse").visible);
                    compare(bar.height, 0);
                } else {
                    verify(bar.expanded);
                    const pos = bar.mapToItem(player, 0, 0);
                    verify(direction === "horizontal" ? pos.y >= player.height : pos.x >= player.width,
                           direction + ": " + pos + ", viewport " + player.width + "×" + player.height + ", offset " + bar.scrollBehavior.state.offset + ", limit " + bar.scrollBehavior.state.offsetLimit);
                }
                list.contentY = 20;
                tryCompare(get("toolbarPlay", bar), "enabled", true);
                verify(bar.mapToItem(player, 0, 0).y < player.height && bar.mapToItem(player, 0, 0).x < player.width);
            }
            choose("horizontal");
            choose("collapse");
            choose("docked");
            compare(get("componentPage").toolbar.scrollMode, "static");
            verify(!get("toolbarBottom").scrollBehavior);
        }
    }
}
