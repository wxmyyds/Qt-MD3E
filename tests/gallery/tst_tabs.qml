import QtQuick
import QtTest
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 900
    height: 560
    Gallery { id: gallery; anchors.fill: parent; currentId: "Tabs" }

    TestCase {
        name: "GalleryTabs"
        when: windowShown

        function get(name) {
            const item = findChild(gallery, name);
            verify(!!item, name);
            return item;
        }

        function reveal(row) {
            const page = get("componentPage");
            const view = page.contentItem;
            const y = row.mapToItem(page, 0, 0).y + view.contentY;
            view.contentY = Math.max(0, Math.min(y - 16, page.contentHeight - page.availableHeight));
            tryVerify(() => {
                const top = row.mapToItem(page, 0, 0).y;
                return top >= 0 && top + row.height <= page.availableHeight;
            });
        }

        function inRow(tab, row) {
            const x = tab.mapToItem(row, 0, 0).x;
            return tab.width > 0 && x >= -1 && x + tab.width <= row.width + 1;
        }

        function cleanup() {
            const tabs = get("componentPage").tabs;
            tabs.showBadge = true;
            tabs.disableSecond = false;
            tabs.enabled = true;
            tabs.rtl = false;
        }

        function test_fixed() {
            compare(get("pageHeading").text, "Tabs 选项卡");
            const primary = get("primaryTabRow");
            const secondary = get("secondaryTabRow");
            verify(primary instanceof M.PrimaryTabRow && secondary instanceof M.SecondaryTabRow);
            tryCompare(primary, "height", 72);
            tryCompare(secondary, "height", 48);
            reveal(primary);
            const discover = get("tabs-primary-0");
            const saved = get("tabs-primary-1");
            const tickets = get("tabs-primary-2");
            verify(discover instanceof M.Tab && discover.selected && !!discover.icon && !!discover.text);
            compare(saved.Accessible.name, "收藏");
            const badge = get("tabs-badge-2");
            verify(findChild(tickets, "tabIcon").item instanceof M.BadgedBox);
            verify(badge instanceof M.Badge && badge.visible);
            compare(badge.width, M.BadgeDefaults.size);
            compare(tickets.Accessible.description, "有新票券");
            get("tabs-showBadge").click();
            verify(!badge.visible);
            compare(tickets.Accessible.description, "");
            get("tabs-showBadge").click();
            verify(badge.visible);

            get("tabs-disableSecond").click();
            verify(!saved.enabled && !get("tabs-secondary-1").enabled);
            mouseClick(saved);
            compare(primary.selectedTabIndex, 0);
            get("tabs-disableSecond").click();
            mouseClick(saved);
            compare(primary.selectedTabIndex, 1);
            verify(saved.selected && !discover.selected);
            compare(get("tabs-primary-title").text, "手捏一只早餐杯");
            get("tabs-enabled").click();
            verify(!tickets.enabled && !get("tabs-last").enabled);
            mouseClick(tickets);
            compare(primary.selectedTabIndex, 1);
            get("tabs-enabled").click();
            get("tabs-rtl").click();
            tryVerify(() => tickets.mapToItem(primary, 0, 0).x < discover.mapToItem(primary, 0, 0).x);
            mouseClick(tickets);
            verify(tickets.selected);
            compare(get("tabs-primary-title").text, "夏夜短片精选");
            get("tabs-rtl").click();
            tryVerify(() => tickets.mapToItem(primary, 0, 0).x > discover.mapToItem(primary, 0, 0).x);

            reveal(secondary);
            const saturday = get("tabs-secondary-1");
            verify(saturday instanceof M.Tab && !!saturday.text && !saturday.icon);
            mouseClick(saturday);
            compare(secondary.selectedTabIndex, 1);
            compare(get("tabs-secondary-title").text, "海风与光影摄影展");
            compare(primary.selectedTabIndex, 2);
        }

        function test_scrollable() {
            const categories = get("primaryScrollableTabRow");
            const venues = get("secondaryScrollableTabRow");
            verify(categories instanceof M.PrimaryScrollableTabRow && venues instanceof M.SecondaryScrollableTabRow);
            const music = get("tabs-categories-0");
            const theater = get("tabs-categories-6");
            const river = get("tabs-venues-0");
            const stage = get("tabs-venues-6");
            verify(music instanceof M.LeadingIconTab && !!music.text && !!music.icon);
            verify(river instanceof M.Tab && !!river.text && !river.icon);
            for (const row of [categories, venues]) {
                tryVerify(() => row.width > 0 && row.width <= get("componentPage").availableWidth);
                reveal(row);
                const prefix = row === categories ? "tabs-categories-" : "tabs-venues-";
                const next = get(prefix + "1");
                tryVerify(() => inRow(next, row));
                mouseClick(next);
                compare(row.selectedTabIndex, 1);
                compare(get(prefix + "title").text, "海风与光影摄影展");
            }
            for (const rtl of [false, true]) {
                if (rtl) get("tabs-rtl").click();
                get("tabs-last").click();
                tryVerify(() => theater.selected && stage.selected && inRow(theater, categories) && inRow(stage, venues));
                verify(!inRow(music, categories) && !inRow(river, venues));
                compare(get("tabs-categories-title").text, "即兴喜剧之夜");
                compare(get("tabs-venues-title").text, "即兴喜剧之夜");
                get("tabs-first").click();
                tryVerify(() => music.selected && river.selected && inRow(music, categories) && inRow(river, venues));
                verify(!inRow(theater, categories) && !inRow(stage, venues));
            }
            get("tabs-rtl").click();
        }
    }
}
