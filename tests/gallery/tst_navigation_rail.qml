import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 1180
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "NavigationRail" }

    TestCase {
        name: "GalleryNavigationRail"
        when: windowShown

        function get(name) {
            const item = findChild(gallery, name);
            verify(!!item, name);
            return item;
        }

        function toggle(key) {
            get("navrail-" + key).click();
        }

        function cleanup() {
            Theme.reset();
        }

        function test_preview() {
            compare(get("pageHeading").text, "Navigation rail 导航轨");
            const rail = get("currentNavigationRail");
            const frame = get("navigationRailWindow");
            const page = get("navigationRailPage");
            const title = get("navigationRailTitle");
            const status = get("navigationRailStatus");
            verify(rail instanceof M.NavigationRail && rail.visible && rail.valid);
            compare(rail.count, 5);
            compare(rail.height, frame.height);
            tryCompare(rail, "width", 96);
            compare(rail.navItems[1].badge, true);
            compare(rail.navItems[2].badge, 3);
            verify(rail.navItems[3].expandedOnly && !rail.navItems[3].visible);
            compare(title.text, "为你推荐");
            mouseClick(rail.navItems[1]);
            compare(rail.currentIndex, 1);
            compare(title.text, "正在直播");
            verify(status.text.includes("电台"));
            tryVerify(() => page.contentHeight > page.height);
            page.contentY = 32;
            mouseClick(rail.navItems[1]);
            compare(page.contentY, 0);
            verify(status.text.includes("顶部"));

            // 顶部留白 44、菜单 48，点击其下方内嵌的 FAB。
            compare(rail.fabText, "新建歌单");
            mouseClick(rail, rail.width / 2, 44 + 48 + 28);
            compare(title.text, "我的歌单");
            verify(status.text.includes("新建歌单 1"));
            toggle("showFab");
            compare(rail.fabIconName, "");
            compare(rail.fabText, "");
            toggle("showBadges");
            tryVerify(() => rail.valid && rail.count === 5 && !rail.navItems[1].badge && !rail.navItems[2].badge);

            toggle("expanded");
            tryCompare(rail, "width", 256);
            tryVerify(() => rail.expanded && rail.navItems[3].visible);
            tryCompare(page, "width", frame.width - 256);
            mouseClick(rail.navItems[3]);
            compare(title.text, "最近播放");
            mouseClick(rail.navItems[0]);
            toggle("expanded");
            tryCompare(rail, "width", 96);
            toggle("showSecondary");
            tryCompare(rail, "count", 3);
            toggle("narrow");
            tryCompare(rail, "width", 80);
            for (const key of ["centered", "dividerVisible", "fullWidthIndicator"]) {
                toggle(key);
                verify(rail[key]);
            }
            toggle("rtl");
            verify(rail.mirrored);
            compare(rail.x, frame.width - rail.width);
            toggle("scale-2");
            compare(rail.textScale, 2);
            toggle("scale-0");
            toggle("rtl");
            toggle("showMenu");
            const menu = get("navigationRailExternalMenu");
            tryVerify(() => !rail.showMenu && menu.visible && menu.width > 0);
            waitForRendering(menu);
            mouseClick(menu);
            tryCompare(rail, "width", 256);
            mouseClick(menu);
            tryCompare(rail, "width", 80);
            toggle("showMenu");
            verify(!menu.visible);

            Theme.setThemeMode("dark");
            compare(frame.color, Theme.colors.surface);
            const declared = get("declarativeNavigationRail");
            verify(declared.valid && declared.visible && declared.navItems[0] instanceof M.NavigationRailItem);
            compare(declared.currentIndex, 1);
            compare(get("declarativeRailTitle").text, "正在直播");
            verify(declared.navItems[4].expandedOnly && !declared.navItems[4].enabled);

            toggle("modal");
            toggle("hideOnCollapse");
            verify(rail.modal && rail.hideOnCollapse);
            tryCompare(rail, "width", 0);
            tryVerify(() => menu.visible && menu.width > 0);
            waitForRendering(menu);
            menu.forceActiveFocus(Qt.TabFocusReason);
            mouseClick(menu);
            tryCompare(rail, "expanded", true);
            tryVerify(() => !menu.activeFocus);
            keyClick(Qt.Key_Escape);
            tryCompare(rail, "expanded", false);
            tryVerify(() => menu.activeFocus);

            mouseClick(menu);
            tryCompare(rail, "expanded", true);
            gallery.currentId = "NavigationBar";
            tryCompare(rail, "expanded", false);
            tryVerify(() => !rail.visible && get("currentNavigationBar").visible);
            gallery.currentId = "NavigationRail";
            verify(!rail.expanded && menu.visible);
        }
    }
}
