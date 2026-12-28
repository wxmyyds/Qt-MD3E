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

        function row(index) { return control("currentMenuRow" + index); }
        function openExample(key) {
            control("menu-example-" + key).click();
            const trigger = control("menuTrigger");
            tryVerify(() => trigger.visible && trigger.enabled);
            waitForRendering(trigger);
            mouseClick(trigger);
            const menu = control("currentMenu");
            tryCompare(menu, "expanded", true);
            wait(320);
            return menu;
        }
        function cleanup() {
            const menu = control("currentMenu");
            menu.onDismissRequest();
            tryCompare(findChild(menu, "dropdownMenuExpressivePopup"), "visible", false);
            gallery.currentId = "Menu";
            control("menu-variant-standard").click();
            if (control("menu-rtl").checked) control("menu-rtl").click();
            Theme.reset();
            waitForRendering(control("menuTrigger"));
        }
        function test_standardActions() {
            const menu = openExample("action");
            compare(control("currentMenuGroup0").containerColor, Theme.colors.surfaceContainerLow);
            verify(row(2) instanceof M.DropdownMenuItem);
            mouseClick(row(2));
            tryCompare(menu, "expanded", false);
            compare(control("menuStatus").text, "最近操作 · 复制链接");
        }
        function test_groupedActions() {
            const status = control("menuStatus"), before = status.text;
            const menu = openExample("grouped");
            verify(!row(1).enabled && control("currentMenuGroup1").visible);
            mouseClick(row(1));
            verify(menu.expanded);
            compare(status.text, before);
            mouseClick(row(5));
            tryCompare(menu, "current", menu.entries[5].children);
            wait(50);
            mouseClick(row(1));
            tryCompare(menu, "current", menu.entries[5].children[1].children);
            wait(50);
            mouseClick(row(1));
            tryCompare(menu, "expanded", false);
            compare(status.text, "最近操作 · 更多操作 › 导出 › PNG 图片");
        }
        function test_contextAndSingleSelection() {
            control("menu-example-single").click();
            const area = control("menuArea");
            mouseClick(area, 32, 40, Qt.RightButton);
            const menu = control("currentMenu");
            tryCompare(menu, "expanded", true);
            wait(400);
            const pos = control("currentMenuGroup0").mapToItem(area, 0, 0);
            fuzzyCompare(pos.x, 32, 1);
            fuzzyCompare(pos.y, 40, 1);
            verify(row(1).selected);
            mouseClick(row(0));
            tryCompare(menu, "expanded", false);
            compare(control("menuStatus").text, "最近操作 · 名称");
            wait(220);
            mouseClick(control("menuTrigger"));
            tryCompare(menu, "expanded", true);
            verify(row(0).selected && !row(1).selected);
        }
        function test_longListAndPageSwitch() {
            const menu = openExample("long");
            const first = row(0);
            const y = first.mapToItem(gallery, 0, 0).y;
            mouseWheel(first, first.width / 2, first.height / 2, 0, -120, Qt.NoButton);
            tryVerify(() => first.mapToItem(gallery, 0, 0).y < y);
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
