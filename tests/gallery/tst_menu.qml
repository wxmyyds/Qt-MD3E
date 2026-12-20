import QtQuick
import QtTest
import MD3E.Theme
import QtMD3E.Gallery

Item {
    width: 900
    height: 560

    Gallery {
        id: gallery
        anchors.fill: parent
        currentId: "Menu"
    }

    TestCase {
        name: "GalleryMenu"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function row(path) {
            const windowRoot = gallery.Window.window.contentItem;
            const name = "menuItem-" + path;
            tryVerify(() => !!findChild(windowRoot, name), 1000, name);
            return findChild(windowRoot, name);
        }

        function openExample(key) {
            mouseClick(control("menu-example-" + key));
            const trigger = control("menuTrigger");
            mouseClick(trigger);
            const menu = control("currentMenu");
            tryCompare(menu, "opened", true);
            verify(trigger.down && !trigger.pressed);
            return menu;
        }

        function cleanup() {
            const menu = control("currentMenu");
            menu.close();
            tryCompare(menu, "visible", false);
            gallery.currentId = "Menu";
            control("menu-variant-standard").click();
            const rtl = control("menu-rtl");
            if (rtl.checked)
                rtl.click();
            Theme.reset();
        }

        function test_standardActions() {
            const menu = openExample("action");
            compare(menu.variant, "standard");
            compare(menu.selectionMode, "action");
            verify(!menu.items.some(entry => entry.groupBreak === "gap"));
            compare(menu.items[3].groupBreak, "divider");
            mouseClick(row("2"));
            tryCompare(menu, "visible", false);
            compare(control("menuStatus").text, "最近操作 · 复制链接");
        }

        function test_groupedActions() {
            const status = control("menuStatus");
            const before = status.text;
            const menu = openExample("grouped");
            compare(menu.selectionMode, "action");
            compare(menu.items[0].trailingText, "Ctrl+Z");
            compare(menu.items[2].groupBreak, "gap");
            compare(menu.items[1].enabled, false);
            mouseClick(row("1"));
            verify(menu.opened);
            compare(status.text, before);
            mouseClick(row("5"));
            compare(row("5-0").entry.badge, 3);
            mouseClick(row("5-1"));
            verify(row("5").submenuActive && row("5-1").submenuActive);
            mouseClick(row("5-1-1"));
            tryCompare(menu, "visible", false);
            verify(!control("menuTrigger").down);
            compare(status.text, "最近操作 · 更多操作 › 导出 › PNG 图片");
        }

        function test_buttonPressPosition() {
            const trigger = control("menuTrigger");
            const menu = control("currentMenu");
            for (const x of [12, trigger.width - 12]) {
                mouseClick(trigger, x, 18);
                tryCompare(menu, "opened", true);
                const pos = row("0").mapToItem(trigger, 0, 0);
                fuzzyCompare(pos.x, x, 1);
                fuzzyCompare(pos.y, 18, 1);
                menu.close();
                tryCompare(menu, "visible", false);
            }
        }

        function test_contextAndSingleSelection() {
            mouseClick(control("menu-example-single"));
            const area = control("menuArea");
            mouseClick(area, 32, 40, Qt.RightButton);
            const menu = control("currentMenu");
            tryCompare(menu, "opened", true);
            compare(menu.selectionMode, "single");
            const first = row("0");
            const pos = first.mapToItem(area, 0, 0);
            fuzzyCompare(pos.x, 32, 1);
            fuzzyCompare(pos.y, 40, 1);
            verify(row("1").Accessible.checked);
            mouseClick(first);
            tryCompare(menu, "visible", false);
            compare(control("menuStatus").text, "最近操作 · 名称");
            mouseClick(control("menuTrigger"));
            tryCompare(menu, "opened", true);
            verify(row("0").Accessible.checked && !row("1").Accessible.checked);
        }

        function test_longListAndPageSwitch() {
            const page = control("componentPage");
            const status = control("menuStatus");
            verify(status.mapToItem(page, 0, status.height).y <= page.availableHeight);
            const menu = openExample("long");
            const first = row("0");
            const y = first.mapToItem(gallery, 0, 0).y;
            const indicator = findChild(gallery.Window.window.contentItem, "menuScrollIndicator-0");
            verify(indicator.visible);
            const top = indicator.y;
            verify(top > 0);
            mouseWheel(first, first.width / 2, first.height / 2, 0, -120, Qt.NoButton);
            tryVerify(() => indicator.y > top);
            tryVerify(() => first.mapToItem(gallery, 0, 0).y < y);
            tryCompare(findChild(gallery.Window.window.contentItem, "menuViewport-0"), "moving", false);
            verify(indicator.visible);
            gallery.currentId = "Badge";
            // 页面隐藏会立即改变 Item.visible，弹层则要等退出动画结束才销毁菜单项。
            tryVerify(() => !findChild(gallery.Window.window.contentItem, "menuItem-0"));
            verify(!menu.visible);
            verify(control("currentBadge").visible);
        }

        function test_vibrantRtlMultipleSelection() {
            Theme.setThemeMode("dark");
            control("menu-variant-vibrant").click();
            control("menu-rtl").click();
            const menu = openExample("multiple");
            compare(menu.variant, "vibrant");
            compare(menu.selectionMode, "multiple");
            verify(menu.target.LayoutMirroring.enabled);
            verify(row("0").Accessible.checked && row("1").Accessible.checked);
            mouseClick(row("0"));
            compare(control("menuStatus").text, "最近操作 · 所有者");
            verify(menu.opened);
            mouseClick(row("2"));
            compare(control("menuStatus").text, "最近操作 · 文件类型");
            verify(!row("0").Accessible.checked && row("1").Accessible.checked && row("2").Accessible.checked);
            keyClick(Qt.Key_Escape);
            tryCompare(menu, "visible", false);
        }
    }
}
