import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 1020
    height: 680
    Gallery { id: gallery; anchors.fill: parent; currentId: "NavigationBar" }

    TestCase {
        name: "GalleryNavigationBar"
        when: windowShown

        function get(name, parentItem = gallery) {
            const control = findChild(parentItem, name);
            verify(!!control, name);
            return control;
        }
        function choose(key) { get("navbar-" + key).click(); }
        function items(bar) {
            return Array.from(bar.content).filter(item => item instanceof M.ShortNavigationBarItem);
        }

        function test_preview() {
            compare(get("pageHeading").text, "Navigation bar 导航栏");
            const current = get("currentNavigationBar");
            verify(current instanceof M.ShortNavigationBar && current.visible);
            compare(current.arrangement, M.ShortNavigationBarArrangement.EqualWeight);
            compare(current.height, 64);
            compare(items(current).length, 4);
            compare(items(current)[0].iconPosition, M.NavigationItemIconPosition.Top);

            choose("orientation-horizontal");
            compare(current.arrangement, M.ShortNavigationBarArrangement.Centered);
            choose("count-6");
            compare(items(current).length, 6);
            choose("scale-2");
            const last = get("navDestination-5");
            compare(last.iconPosition, M.NavigationItemIconPosition.Start);
            const badge = get("navItemBadge", last);
            const label = get("navItemLabel", last);
            verify(badge instanceof M.Badge && badge.visible);
            compare(get("navBadgeCount", badge).text, "999+");
            compare(label.font.pixelSize, 2 * Typography.labelMedium.pixelSize);
            for (const rtl of [false, true]) {
                if (rtl) choose("rtl");
                compare(last.LayoutMirroring.enabled, rtl);
                const edge = badge.mapToItem(label, 0, 0).x;
                verify(rtl ? edge >= label.width : edge + badge.width <= 0);
                verify(!label.truncated && label.width >= label.font.pixelSize);
            }
            choose("rtl");
            choose("showBadges");
            verify(!badge.visible);
            choose("showBadges");
            choose("scale-0");
            choose("arrangement-equalWeight");
            compare(current.arrangement, M.ShortNavigationBarArrangement.EqualWeight);
            choose("orientation-vertical");
            compare(items(current).length, 5);

            const flick = get("navDemoFlickable");
            const first = get("navDestination-0");
            const next = get("navDestination-1");
            const third = get("navDestination-2");
            choose("disableThird");
            verify(!third.enabled);
            mouseClick(third);
            verify(first.selected);
            mouseClick(next);
            verify(next.selected && !first.selected);
            tryVerify(() => flick.opacity < 1);
            tryCompare(flick, "displayedIndex", 1);
            tryCompare(flick, "opacity", 1);
            tryCompare(get("navIndicator", first), "opacity", 0);
            tryCompare(get("navIndicator", next), "opacity", 1);
            get("scrollDownDemoButton").click();
            tryVerify(() => flick.contentY > 10, 1000);
            mouseClick(next);
            tryVerify(() => flick.contentY < 1, 1000);
            verify(get("navigationBarStatus").text.includes("顶部"));

            choose("showFab");
            const play = get("navPlayAll");
            verify(play instanceof M.FloatingActionButton && play.visible);
            mouseClick(play);
            verify(get("navigationBarStatus").text.includes("浏览"));
            choose("scale-2");
            compare(get("navItemLabel", next).font.pixelSize, 2 * Typography.labelMedium.pixelSize);
            verify(current.height > 64);
            choose("enabled");
            verify(!first.enabled);
            mouseClick(first);
            verify(next.selected);
            choose("enabled");
            get("navItemInput", next).forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            verify(get("navDestination-3").activeFocus);
            keyClick(Qt.Key_Return);
            verify(get("navDestination-3").selected);

            const compact = get("declarativeVerticalBar");
            const medium = get("declarativeHorizontalBar");
            verify(compact instanceof M.ShortNavigationBar && compact.visible && items(compact)[2].selected);
            verify(medium instanceof M.ShortNavigationBar && medium.visible && items(medium)[1].selected);
            compare(get("navIndicator", items(medium)[1]).opacity, 1);
            for (const item of items(medium)) verify(!get("navItemLabel", item).truncated);
        }
    }
}
