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

        function get(name, parentItem = gallery) {
            const item = findChild(parentItem, name);
            verify(!!item, name);
            return item;
        }
        function toggle(key) { get("navrail-" + key).click(); }
        function destination(index) { return get("navigationRailItem-" + index); }
        function expanded(rail) {
            tryVerify(() => !rail.state.isAnimating && rail.state.currentValue === M.WideNavigationRailValue.Expanded);
        }
        function cleanup() { Theme.reset(); }

        function test_preview() {
            compare(get("pageHeading").text, "Navigation rail 导航轨");
            const rail = get("currentNavigationRail");
            const frame = get("navigationRailWindow");
            const page = get("navigationRailPage");
            const title = get("navigationRailTitle");
            const status = get("navigationRailStatus");
            verify(rail instanceof M.WideNavigationRail && rail.visible);
            compare(rail.height, frame.height);
            tryCompare(rail, "width", 96);
            const radio = destination(1);
            verify(radio instanceof M.WideNavigationRailItem);
            verify(get("railBadge", radio).visible);
            compare(get("railCount", destination(2)).text, "3");
            verify(!destination(3).visible);
            compare(title.text, "为你推荐");
            mouseClick(radio);
            verify(radio.selected);
            compare(title.text, "正在直播");
            verify(status.text.includes("电台"));
            tryVerify(() => page.contentHeight > page.height);
            page.contentY = 32;
            mouseClick(radio);
            compare(page.contentY, 0);
            verify(status.text.includes("顶部"));

            const create = get("navigationRailCreate");
            verify(create instanceof M.SmallExtendedFloatingActionButton && !create.expanded);
            mouseClick(create);
            compare(title.text, "我的歌单");
            verify(status.text.includes("新建歌单 1"));
            toggle("showFab");
            verify(!create.visible);
            toggle("showBadges");
            verify(!get("railBadge", radio).visible && !get("railBadge", destination(2)).visible);

            toggle("expanded");
            expanded(rail);
            verify(rail.width >= 220 && rail.width <= 360);
            verify(destination(3).visible && destination(3).railExpanded);
            tryCompare(page, "width", frame.width - rail.width);
            mouseClick(destination(3));
            compare(title.text, "最近播放");
            mouseClick(destination(0));
            toggle("expanded");
            tryCompare(rail, "width", 96);
            toggle("showSecondary");
            tryVerify(() => !findChild(gallery, "navigationRailItem-3"));
            toggle("narrow");
            tryCompare(rail, "width", 80);
            toggle("centered");
            compare(rail.arrangement, Qt.AlignVCenter);
            toggle("dividerVisible");
            verify(get("navigationRailDivider").visible);
            toggle("fullWidthIndicator");
            toggle("rtl");
            verify(rail.LayoutMirroring.enabled);
            compare(rail.mapToItem(frame, 0, 0).x, frame.width - rail.width);
            toggle("scale-2");
            compare(get("railLabel", destination(0)).font.pixelSize, 2 * Typography.labelMedium.pixelSize);
            toggle("scale-0");
            toggle("rtl");
            toggle("showMenu");
            const menu = get("navigationRailExternalMenu");
            tryVerify(() => menu.visible && menu.width > 0);
            waitForRendering(menu);
            mouseClick(menu);
            expanded(rail);
            compare(get("navIndicatorHost", destination(0)).width, get("navIndicatorHost", destination(2)).width);
            mouseClick(menu);
            tryCompare(rail, "width", 80);
            toggle("showMenu");
            verify(!menu.visible);
            toggle("narrow");

            Theme.setThemeMode("dark");
            compare(frame.color, Theme.colors.surface);
            const declared = get("declarativeNavigationRail");
            verify(declared instanceof M.WideNavigationRail && declared.visible);
            verify(get("declarativeRailItem-1").selected);
            compare(get("declarativeRailTitle").text, "正在直播");
            verify(!get("declarativeRailItem-4").visible && !get("declarativeRailItem-4").enabled);

            toggle("modal");
            toggle("hideOnCollapse");
            const modal = get("currentNavigationRail");
            verify(modal instanceof M.ModalWideNavigationRail && modal.hideOnCollapse);
            tryCompare(modal, "width", 0);
            tryVerify(() => menu.visible && menu.width > 0);
            waitForRendering(menu);
            menu.forceActiveFocus(Qt.TabFocusReason);
            mouseClick(menu);
            expanded(modal);
            const popup = get("modalWideRailPopup", modal);
            tryVerify(() => popup.opened && !menu.activeFocus);
            keyClick(Qt.Key_Escape);
            tryCompare(modal.state, "currentValue", M.WideNavigationRailValue.Collapsed);
            tryVerify(() => !popup.visible && menu.activeFocus);

            mouseClick(menu);
            expanded(modal);
            const sheet = get("modalWideRailSheet", gallery.Window.window.contentItem);
            const item = get("navigationRailItem-1", sheet);
            mouseClick(item);
            tryCompare(modal.state, "currentValue", M.WideNavigationRailValue.Collapsed);
            compare(title.text, "正在直播");
            mouseClick(menu);
            expanded(modal);
            gallery.currentId = "NavigationBar";
            tryCompare(modal.state, "currentValue", M.WideNavigationRailValue.Collapsed);
            tryVerify(() => !modal.visible && !popup.visible && get("currentNavigationBar").visible);
            gallery.currentId = "NavigationRail";
            verify(!popup.visible && menu.visible);
        }
    }
}
