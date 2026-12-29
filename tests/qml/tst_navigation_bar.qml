pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Rectangle {
    id: scene
    width: 680
    height: 360
    color: Theme.colors.surface

    Component {
        id: verticalBarFactory
        M.ShortNavigationBar {
            id: vBar
            x: 20; y: 20; width: 400
            property int current: 0
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            M.ShortNavigationBarItem {
                objectName: "item0"
                Accessible.name: "音乐首页"
                selected: vBar.current === 0
                onClick: () => vBar.current = 0
                icon: MaterialSymbol { text: "home"; fill: vBar.current === 0 ? 1 : 0 }
                label: Text { text: "首页" }
            }
            M.ShortNavigationBarItem {
                objectName: "item1"
                selected: vBar.current === 1
                onClick: () => vBar.current = 1
                icon: M.BadgedBox {
                    badge: M.Badge {}
                    MaterialSymbol { text: "explore"; fill: vBar.current === 1 ? 1 : 0 }
                }
                label: Text { text: "浏览" }
            }
            M.ShortNavigationBarItem {
                objectName: "item2"
                selected: vBar.current === 2
                onClick: () => vBar.current = 2
                icon: MaterialSymbol { text: "radio"; fill: vBar.current === 2 ? 1 : 0 }
                label: Text { text: "电台" }
            }
            M.ShortNavigationBarItem {
                objectName: "item3"
                selected: vBar.current === 3
                onClick: () => vBar.current = 3
                icon: M.BadgedBox {
                    badge: M.Badge { Text { text: "3" } }
                    MaterialSymbol { text: "library_music"; fill: vBar.current === 3 ? 1 : 0 }
                }
                label: Text { text: "资料库" }
            }
        }
    }

    Component {
        id: horizontalBarFactory
        M.ShortNavigationBar {
            id: hBar
            x: 20; y: 120; width: 560
            arrangement: M.ShortNavigationBarArrangement.Centered
            property int current: 1
            property int clicks: 0
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            M.ShortNavigationBarItem {
                objectName: "item0"
                iconPosition: M.NavigationItemIconPosition.Start
                selected: hBar.current === 0
                onClick: () => { hBar.current = 0; ++hBar.clicks; }
                icon: MaterialSymbol { text: "mail"; fill: hBar.current === 0 ? 1 : 0 }
                label: Text { text: "收件箱" }
            }
            M.ShortNavigationBarItem {
                objectName: "item1"
                iconPosition: M.NavigationItemIconPosition.Start
                selected: hBar.current === 1
                onClick: () => { hBar.current = 1; ++hBar.clicks; }
                icon: MaterialSymbol { text: "chat"; fill: hBar.current === 1 ? 1 : 0 }
                label: Text { text: "聊天" }
            }
            M.ShortNavigationBarItem {
                objectName: "item2"
                enabled: false
                iconPosition: M.NavigationItemIconPosition.Start
                selected: hBar.current === 2
                onClick: () => { hBar.current = 2; ++hBar.clicks; }
                icon: MaterialSymbol { text: "groups" }
                label: Text { text: "空间" }
            }
            M.ShortNavigationBarItem {
                objectName: "item3"
                iconPosition: M.NavigationItemIconPosition.Start
                selected: hBar.current === 3
                onClick: () => { hBar.current = 3; ++hBar.clicks; }
                icon: MaterialSymbol { text: "videocam"; fill: hBar.current === 3 ? 1 : 0 }
                label: Text { text: "会议" }
            }
        }
    }

    TestCase {
        name: "ShortNavigationBar"
        when: windowShown

        function cleanup() { Theme.reset(); }
        function part(root, name) {
            const o = findChild(root, name);
            verify(!!o, name);
            return o;
        }

        function test_defaultsAndVerticalMetrics() {
            const bar = createTemporaryObject(verticalBarFactory, scene);
            verify(!!bar);
            compare(bar.arrangement, M.ShortNavigationBarArrangement.EqualWeight);
            compare(bar._items.length, 4);
            compare(bar.implicitHeight, 64);

            const item0 = part(bar, "item0");
            const item1 = part(bar, "item1");
            compare(item0.width, 100);
            compare(item0.height, 64);
            compare(item0.selected, true);
            compare(item1.selected, false);
            compare(part(item0, "navItemInput").Accessible.role, Accessible.PageTab);
            compare(part(item0, "navItemInput").Accessible.selected, true);
            compare(part(item0, "navItemInput").Accessible.name, "音乐首页");
            compare(part(item1, "navItemInput").Accessible.name, "浏览");

            const pill0 = part(item0, "navIndicator");
            const host0 = part(item0, "navIndicatorHost");
            compare(host0.width, 56);
            compare(host0.height, 32);
            compare(pill0.width, 56);
            compare(pill0.opacity, 1);
            compare(part(item1, "navIndicator").opacity, 0);

            const label0 = part(item0, "navLabel").item;
            const label1 = part(item1, "navLabel").item;
            compare(label0.font.weight, Typography.labelMedium.weight);
            compare(label1.font.weight, Typography.labelMedium.weight);
            compare(label0.color, Theme.colors.secondary);
            compare(label1.color, Theme.colors.onSurfaceVariant);
        }

        function test_horizontalCenteredArrangement() {
            const bar = createTemporaryObject(horizontalBarFactory, scene);
            compare(bar.arrangement, M.ShortNavigationBarArrangement.Centered);
            compare(bar.implicitHeight, 64);

            const items = [0, 1, 2, 3].map(i => part(bar, "item" + i));
            // 4 items -> sideMargin = (100 - 10*(4+3))/2 % = 15% of 560 = 84
            fuzzyCompare(items[0].x, 84, 0.5);
            fuzzyCompare(bar.width - items[3].x - items[3].width, 84, 0.5);
            const step = items[0].width;
            for (const it of items) fuzzyCompare(it.width, step, 0.5);

            const host1 = part(items[1], "navIndicatorHost");
            compare(host1.height, 40);
            verify(host1.width > 56);
            // Start iconPosition uses onSecondaryContainer for selected text
            compare(part(items[1], "navLabel").item.color, Theme.colors.onSecondaryContainer);
        }

        function test_transitionAndDisabled() {
            const bar = createTemporaryObject(horizontalBarFactory, scene);
            const item1 = part(bar, "item1"), item2 = part(bar, "item2"), item3 = part(bar, "item3");
            const pill1 = part(item1, "navIndicator"), pill3 = part(item3, "navIndicator");

            // Disabled item 2 ignores clicks
            mouseClick(item2);
            compare(bar.current, 1);
            compare(bar.clicks, 0);

            mousePress(item3);
            verify(item3.down && part(item3, "navRipple").active);
            mouseRelease(item3);
            compare(bar.current, 3);
            compare(bar.clicks, 1);
            tryVerify(() => pill3.opacity > 0 && pill3.width < pill3.parent.width);
            tryCompare(pill3, "opacity", 1);
            tryCompare(pill1, "opacity", 0);
        }

        function test_focusRingAndKeyboard() {
            const bar = createTemporaryObject(horizontalBarFactory, scene);
            const item0 = part(bar, "item0"), item1 = part(bar, "item1"), item3 = part(bar, "item3");
            const ring0 = part(item0, "navFocusRing"), ring3 = part(item3, "navFocusRing");

            mouseClick(item0);
            compare(bar.current, 0);
            verify(!item0.visualFocus && !ring0.visible);

            const in1 = part(item1, "navItemInput");
            in1.forceActiveFocus(Qt.TabFocusReason);
            in1.focusReason = Qt.TabFocusReason;
            verify(item1.visualFocus);

            // Skips disabled item2 -> focuses item3
            keyClick(Qt.Key_Right);
            verify(item3.activeFocus && item3.visualFocus && ring3.visible);

            keyClick(Qt.Key_Return);
            compare(bar.current, 3);

            bar.rtl = true;
            keyClick(Qt.Key_Right);
            verify(item1.activeFocus);
        }

        function test_themeColors_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_themeColors(data) {
            Theme.setThemeMode(data.tag);
            const bar = createTemporaryObject(verticalBarFactory, scene);
            compare(bar.containerColor, Theme.colors.surfaceContainer);
            const item0 = part(bar, "item0"), item1 = part(bar, "item1");
            compare(part(item0, "navIndicator").color, Theme.colors.secondaryContainer);
            compare(item0._iconColor, Theme.colors.onSecondaryContainer);
            compare(item0._textColor, Theme.colors.secondary);
            compare(item1._iconColor, Theme.colors.onSurfaceVariant);
            const copy = item0.colors.copy({ selectedIndicatorColor: "tomato" });
            item0.colors = copy;
            compare(part(item0, "navIndicator").color, Qt.color("tomato"));
        }
    }
}
