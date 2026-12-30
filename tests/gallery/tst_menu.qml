import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "Menu" }

    TestCase {
        name: "GalleryMenu"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }
        function popup(menu) { return findChild(menu, "dropdownMenuExpressivePopup"); }
        function row(index, menu) { return control((menu ? menu.objectName : "currentMenu") + "Row" + index); }
        function checkText(menu) {
            function visit(node) {
                if (!node.visible) return;
                if (node instanceof Text && node.text) {
                    verify(!node.truncated && node.width > 0 && node.paintedWidth <= node.width + 1, node.text);
                    compare(node.lineCount, 1, node.text);
                }
                for (const item of node.children) visit(item);
            }
            visit(popup(menu).contentItem);
        }
        function openExample(key) {
            control("menu-example-" + key).click();
            const trigger = control("menuTrigger");
            tryVerify(() => trigger.visible && trigger.enabled);
            waitForRendering(trigger);
            mouseClick(trigger);
            const menu = control("currentMenu");
            tryCompare(popup(menu), "opened", true);
            checkText(menu);
            return menu;
        }
        function submenu(menu, opener) {
            tryVerify(() => !!menu.activeChild && menu.activeChild.expanded);
            const child = control(menu.objectName + "Submenu");
            verify(child instanceof M.DropdownMenuPopup);
            tryCompare(popup(child), "opened", true);
            checkText(child);
            verify(!popup(child).modal && menu.expanded && opener.visible);
            const group = control(child.objectName + "Group0");
            const pos = group.mapToItem(opener, 0, 0);
            fuzzyCompare(pos.x, menu.LayoutMirroring.enabled ? -group.width : opener.width, 1);
            return child;
        }
        function cleanup() {
            const menu = control("currentMenu");
            menu.onDismissRequest();
            tryCompare(popup(menu), "visible", false);
            gallery.currentId = "Menu";
            control("menu-variant-standard").click();
            if (control("menu-rtl").checked) control("menu-rtl").click();
            Theme.reset();
            mouseMove(gallery, 1, 1);
            waitForRendering(control("menuTrigger"));
        }
        function test_standardActions() {
            const menu = openExample("action");
            const group = control("currentMenuGroup0");
            compare(group.containerColor, Theme.colors.surfaceContainerLow);
            verify(!findChild(gallery.Window.window.contentItem, "currentMenuGroup1"));
            const divider = control("currentMenuRow3Divider");
            verify(divider instanceof M.HorizontalDivider && divider.visible);
            const padding = M.MenuDefaults.horizontalDividerPadding;
            compare(divider.width, row(3).width - padding.start - padding.end);
            compare(divider.mapToItem(row(2), 0, 0).y, row(2).height + padding.top);
            compare(row(3).mapToItem(divider, 0, 0).y, divider.height + padding.bottom);
            verify(row(2) instanceof M.DropdownMenuItem);
            compare(row(2).width, row(4).width);
            verify(row(2).width >= row(4).implicitWidth);
            mouseClick(row(2));
            tryCompare(menu, "expanded", false);
            compare(control("menuStatus").text, "最近操作 · 复制链接");
        }
        function test_groupedActions() {
            const status = control("menuStatus"), before = status.text;
            const menu = openExample("grouped");
            const first = control("currentMenuGroup0"), second = control("currentMenuGroup1");
            compare(second.mapToItem(first, 0, 0).y - first.height, M.MenuDefaults.groupSpacing);
            compare(first.width, second.width);
            compare(control("currentMenuRow0Label").Accessible.name, "历史记录");
            compare(control("currentMenuRow2Label").Accessible.name, "编辑");
            verify(!row(1).enabled);
            mouseClick(row(1));
            verify(menu.expanded);
            compare(status.text, before);
            mouseClick(row(5));
            const more = submenu(menu, row(5));
            verify(findChild(row(0, more), "menuItemTrailing").item instanceof M.Badge);
            mouseClick(row(1, more));
            const formats = submenu(more, row(1, more));
            compare(findChild(row(1, formats), "menuItemSupporting").item.text, "保留透明背景");
            mouseClick(row(1, formats));
            tryVerify(() => !menu.expanded && !more.expanded && !formats.expanded);
            compare(status.text, "最近操作 · 更多操作 › 导出 › PNG 图片");
        }
        function test_shortcuts_data() {
            return [{ tag: "standard", vibrant: false }, { tag: "vibrant", vibrant: true }];
        }
        function test_shortcuts(data) {
            if (data.vibrant) {
                Theme.setThemeMode("dark");
                control("menu-variant-vibrant").click();
            }
            const menu = openExample("grouped");
            const enabled = control("currentMenuRow0Shortcut"), disabled = control("currentMenuRow1Shortcut");
            compare(enabled.color, data.vibrant ? Theme.colors.onTertiaryContainer : Theme.colors.onSurfaceVariant);
            // Text stores 8-bit channels, including the 38% disabled alpha.
            const disabledRole = data.vibrant ? Theme.colors.onTertiaryContainer : Theme.colors.onSurface;
            for (const channel of ["r", "g", "b"]) fuzzyCompare(disabled.color[channel], disabledRole[channel], 1 / 255);
            fuzzyCompare(disabled.color.a, 0.38, 1 / 255);
            compare(findChild(row(3), "menuItemInput").Accessible.description, "Ctrl+C");
            keyClick(Qt.Key_Y, Qt.ControlModifier);
            verify(menu.expanded);
            keyClick(Qt.Key_C, Qt.ControlModifier);
            tryCompare(menu, "expanded", false);
            compare(control("menuStatus").text, "最近操作 · 复制");
        }
        function test_hoverAndOutsidePress() {
            const menu = openExample("grouped");
            mouseMove(row(5));
            const more = submenu(menu, row(5));
            mouseClick(row(5));
            tryCompare(row(0, more), "activeFocus", true);
            mouseMove(row(1, more));
            const formats = submenu(more, row(1, more));
            mouseMove(row(0, more));
            tryCompare(popup(formats), "visible", false);
            verify(menu.expanded && more.expanded);
            mouseMove(row(3));
            tryCompare(popup(more), "visible", false);
            mouseMove(row(5));
            tryCompare(popup(more), "opened", true);
            mouseClick(control("menuArea"), 5, 5);
            tryVerify(() => !menu.expanded && !more.expanded);
        }
        function test_keyboardCascade_data() {
            return [{ tag: "light-ltr", rtl: false }, { tag: "dark-rtl", rtl: true }];
        }
        function test_keyboardCascade(data) {
            if (data.rtl) {
                Theme.setThemeMode("dark");
                control("menu-variant-vibrant").click();
                control("menu-rtl").click();
            }
            const forward = data.rtl ? Qt.Key_Left : Qt.Key_Right;
            const backward = data.rtl ? Qt.Key_Right : Qt.Key_Left;
            control("menu-example-grouped").click();
            const trigger = control("menuTrigger"), menu = control("currentMenu");
            trigger.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Down);
            tryCompare(popup(menu), "opened", true);
            tryCompare(row(0), "activeFocus", true);
            keyClick(Qt.Key_Up);
            tryCompare(row(5), "activeFocus", true);
            keyClick(forward);
            const more = submenu(menu, row(5));
            tryCompare(row(0, more), "activeFocus", true);
            keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Return);
            const formats = submenu(more, row(1, more));
            tryCompare(row(0, formats), "activeFocus", true);
            keyClick(Qt.Key_Escape);
            tryCompare(popup(formats), "visible", false);
            tryCompare(row(1, more), "activeFocus", true);
            keyClick(backward);
            tryCompare(popup(more), "visible", false);
            tryCompare(row(5), "activeFocus", true);
            keyClick(forward);
            tryCompare(popup(more), "opened", true);
            keyClick(Qt.Key_Return);
            tryCompare(menu, "expanded", false);
            compare(control("menuStatus").text, "最近操作 · 更多操作 › 查看评论");
        }
        function test_contextAndSingleSelection() {
            control("menu-example-single").click();
            const area = control("menuArea");
            mouseClick(area, 32, 40, Qt.RightButton);
            const menu = control("currentMenu");
            tryCompare(popup(menu), "opened", true);
            const pos = control("currentMenuGroup0").mapToItem(area, 0, 0);
            fuzzyCompare(pos.x, 32, 1);
            fuzzyCompare(pos.y, 40, 1);
            checkText(menu);
            verify(row(1).selected);
            compare(findChild(row(1), "menuItemLeading").item.text, "check");
            mouseClick(row(0));
            tryCompare(popup(menu), "visible", false);
            compare(control("menuStatus").text, "最近操作 · 名称");
            gallery.currentId = "Badge";
            verify(waitForRendering(control("currentBadge")));
            gallery.currentId = "Menu";
            compare(control("currentMenu"), menu);
            compare(control("menuStatus").text, "最近操作 · 名称");
            verify(waitForPolish(gallery.Window.window));
            mouseClick(control("menuTrigger"));
            tryCompare(popup(menu), "opened", true);
            verify(row(0).selected && !row(1).selected);
        }
        function test_longListKeyboardAfterWheel() {
            const menu = openExample("long");
            const view = control("menuViewport");
            mouseWheel(view, view.width / 2, view.height / 2, 0, -960, Qt.NoButton);
            tryVerify(() => !view.moving && row(0).mapToItem(view, 0, row(0).height).y <= 0);
            let focused = -1;
            for (let i = 1; i < 30; ++i) {
                const item = row(i);
                if (!item.activeFocus) continue;
                const y = item.mapToItem(view, 0, 0).y;
                verify(y >= 0 && y + item.height <= view.height);
                focused = i;
                break;
            }
            verify(focused > 0);
            keyClick(Qt.Key_Return);
            tryCompare(popup(menu), "visible", false);
            compare(control("menuStatus").text, "最近操作 · 第 " + (focused + 1) + " 页");
            mouseClick(control("menuTrigger"));
            tryCompare(popup(menu), "opened", true);
            compare(view.contentY, 0);
            verify(row(0).activeFocus);
        }

        function test_longListAndPageSwitch() {
            const menu = openExample("long");
            const first = row(0);
            const bar = control("menuScrollBar");
            const surface = control("dropdownMenuGroupSurface");
            verify(bar.visible);
            compare(surface.height, popup(menu).height);
            const top = surface.mapToItem(gallery, 0, 0).y;
            const y = first.mapToItem(gallery, 0, 0).y;
            mouseWheel(first, first.width / 2, first.height / 2, 0, -120, Qt.NoButton);
            tryVerify(() => first.mapToItem(gallery, 0, 0).y < y);
            compare(surface.mapToItem(gallery, 0, 0).y, top);
            verify(bar.position > 0);
            first.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Up);
            tryVerify(() => row(29).activeFocus && row(29).mapToItem(gallery, 0, row(29).height).y <= gallery.height);
            gallery.currentId = "Badge";
            tryVerify(() => !menu.expanded && !menu.visible);
            verify(control("currentBadge").visible);
        }
        function test_vibrantRtlMultipleSelection() {
            Theme.setThemeMode("dark");
            control("menu-variant-vibrant").click();
            control("menu-rtl").click();
            const menu = openExample("multiple");
            compare(control("currentMenuGroup0").containerColor, Theme.colors.tertiaryContainer);
            verify(menu.LayoutMirroring.enabled);
            verify(row(0).checked && row(1).checked);
            compare(findChild(row(0), "menuItemLeading").item.text, "check");
            mouseClick(row(0));
            compare(control("menuStatus").text, "最近操作 · 所有者");
            verify(menu.expanded);
            mouseClick(row(2));
            compare(control("menuStatus").text, "最近操作 · 文件类型");
            verify(!row(0).checked && row(1).checked && row(2).checked);
            keyClick(Qt.Key_Escape);
            tryCompare(menu, "expanded", false);
        }
    }
}
