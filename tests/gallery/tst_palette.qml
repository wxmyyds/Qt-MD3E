import QtQuick
import QtTest
import MD3E.Theme
import QtMD3E.Gallery

Item {
    id: viewport
    width: 700
    height: 492

    ComponentPage {
        id: page
        anchors.fill: parent
        pageId: "tokens"
        pageTitle: "MD3E 设计令牌"
    }

    TestCase {
        name: "GalleryPalette"
        when: windowShown

        function cleanup() {
            Theme.reset();
            page.pageId = "tokens";
        }

        function test_liveSwatches() {
            compare(Theme.colors.roleNames.length, 46);
            for (const dark of [true, false]) {
                Theme.setDark(dark);
                for (const name of Theme.colors.roleNames) {
                    const swatch = findChild(page, "role-" + name);
                    verify(swatch !== null, name);
                    compare(swatch.color, Theme.colors[name], name);
                }
            }
            const primary = findChild(page, "role-primary");
            const original = primary.color;
            Theme.colors.primary = "#80123456";
            compare(primary.color.toString(), "#80123456");
            Theme.clearRoleOverrides();
            compare(primary.color, original);
        }

        function test_recreatePalette() {
            verify(findChild(page, "role-primary"));
            page.pageId = "Button";
            tryVerify(() => !findChild(page, "role-primary"));
            Theme.setDark(true);
            Theme.colors.primary = "#80123456";
            page.pageId = "tokens";
            const swatch = findChild(page, "role-primary");
            verify(swatch);
            compare(swatch.color.toString(), "#80123456");
            Theme.clearRoleOverrides();
            compare(swatch.color, Theme.colors.primary);
        }

        function test_reachableRoles_data() {
            return [{ tag: "normal", width: 692 }, { tag: "narrow", width: 332 }];
        }

        function test_reachableRoles(data) {
            viewport.width = data.width;
            tryCompare(page, "width", data.width);
            tryVerify(() => page.contentHeight > page.height);
            verify(waitForRendering(page));
            const flick = page.contentItem;
            let lastCard;
            let bottom = 0;
            for (const name of Theme.colors.roleNames) {
                const card = findChild(page, "role-" + name).parent;
                const edge = card.mapToItem(page, card.width, card.height);
                verify(edge.x <= page.width, name + " overflows the viewport");
                if (edge.y > bottom) {
                    bottom = edge.y;
                    lastCard = card;
                }
            }
            verify(bottom > page.height);
            flick.contentY = page.contentHeight - page.height;
            verify(lastCard.mapToItem(page, 0, lastCard.height).y <= page.height);
            page.pageId = "Button";
            compare(flick.contentY, 0);
        }
    }
}
