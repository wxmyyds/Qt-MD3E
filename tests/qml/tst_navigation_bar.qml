import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M

Rectangle {
    id: scene
    width: 680
    height: 360
    color: Theme.colors.surface

    Component {
        id: modelBarFactory
        M.NavigationBar {
            x: 20
            y: 20
            width: 400
            items: [
                { text: "首页", iconName: "home", accessibleText: "音乐首页" },
                { text: "浏览", iconName: "explore", badge: true },
                { text: "电台", iconName: "radio" },
                { text: "资料库", iconName: "library_music", badge: 3 }
            ]
        }
    }

    Component {
        id: declarativeBarFactory
        M.NavigationBar {
            x: 20
            y: 120
            width: 560
            itemOrientation: "horizontal"
            M.NavigationBarItem { text: "收件箱"; iconName: "mail"; badge: 8 }
            M.NavigationBarItem { text: "聊天"; iconName: "chat"; badge: true; checked: true }
            M.NavigationBarItem { text: "空间"; iconName: "groups"; enabled: false }
            M.NavigationBarItem { text: "会议"; iconName: "videocam" }
        }
    }

    TestCase {
        name: "NavigationBar"
        when: windowShown

        function cleanup() {
            Theme.reset();
        }

        function test_defaultsAndVerticalMetrics() {
            const bar = createTemporaryObject(modelBarFactory, scene);
            verify(!!bar && bar.valid);
            compare(bar.itemOrientation, "vertical");
            compare(bar.effectiveArrangement, "equalWeight");
            compare(bar.count, 4);
            compare(bar.currentIndex, 0);
            compare(bar.implicitHeight, 64);
            compare(bar.Accessible.role, Accessible.PageTabList);

            const item0 = bar.navItems[0];
            const item1 = bar.navItems[1];
            compare(item0.width, 100);
            compare(item0.height, 64);
            compare(item0.selected, true);
            compare(item1.selected, false);
            compare(item0.Accessible.role, Accessible.PageTab);
            compare(item0.Accessible.checked, true);
            compare(item0.Accessible.name, "音乐首页");
            verify(item1.Accessible.name.indexOf("浏览") === 0);

            const icon0 = findChild(item0, "navItemIcon");
            const icon1 = findChild(item1, "navItemIcon");
            const pill0 = findChild(item0, "navItemActiveIndicator");
            const label0 = findChild(item0, "navItemLabel");
            const label1 = findChild(item1, "navItemLabel");
            compare(icon0.fill, 1);
            compare(icon1.fill, 0);
            compare(pill0.width, 56);
            compare(pill0.height, 32);
            compare(label0.font.weight, Font.Bold);
            compare(label1.font.weight, Typography.labelMedium.weight);
        }

        function test_horizontalCenteredArrangementAndDeclarativeItems() {
            const bar = createTemporaryObject(declarativeBarFactory, scene);
            verify(!!bar && bar.valid);
            compare(bar.effectiveArrangement, "centered");
            compare(bar.currentIndex, 1);
            compare(bar.implicitHeight, 64);

            // 4 items in 560dp centered bar -> 15% side padding (84dp) on each side, 392dp / 4 = 98dp per item.
            const item0 = bar.navItems[0];
            const item1 = bar.navItems[1];
            const item2 = bar.navItems[2];
            const item3 = bar.navItems[3];
            verify(item0.x >= 70 && item0.x <= 90);
            compare(Math.round(item0.x + bar.width - (item3.x + item3.width)), Math.round(item0.x * 2));
            verify(!item0.selected && item1.selected && !item2.selected && !item3.selected);

            const pill1 = findChild(item1, "navItemActiveIndicator");
            compare(pill1.height, 40);
            verify(pill1.width > 64);
        }

        function test_selectionReselectionAndDisabled() {
            const bar = createTemporaryObject(declarativeBarFactory, scene);
            let activatedIdx = -1;
            let reselectedIdx = -1;
            bar.activated.connect(i => { activatedIdx = i; });
            bar.reselected.connect(i => { reselectedIdx = i; });

            // Clicking disabled item 2 does not change selection or fire signals
            mouseClick(bar.navItems[2]);
            compare(bar.currentIndex, 1);
            compare(activatedIdx, -1);

            // Clicking unselected item 3 switches selection and emits activated(3)
            mouseClick(bar.navItems[3]);
            compare(bar.currentIndex, 3);
            compare(activatedIdx, 3);
            compare(reselectedIdx, -1);
            verify(bar.navItems[3].selected && !bar.navItems[1].selected);

            // Re-clicking already selected item 3 keeps it selected and emits reselected(3)
            activatedIdx = -1;
            mouseClick(bar.navItems[3]);
            compare(bar.currentIndex, 3);
            compare(activatedIdx, -1);
            compare(reselectedIdx, 3);
            verify(bar.navItems[3].selected);
        }

        function test_focusRingPointerSeparationAndKeyboardNavigation() {
            const bar = createTemporaryObject(declarativeBarFactory, scene);
            const item0 = bar.navItems[0];
            const item1 = bar.navItems[1];
            const item3 = bar.navItems[3];
            const ring0 = findChild(item0, "navItemFocusRing");
            const ring3 = findChild(item3, "navItemFocusRing");

            // Mouse click focuses with MouseFocusReason -> visualFocus & focus ring stay hidden
            mouseClick(item0);
            compare(bar.currentIndex, 0);
            verify(!item0.visualFocus);
            verify(!ring0.visible);

            // Keyboard focus shows focus ring, arrows skip disabled item 2
            item1.forceActiveFocus(Qt.TabFocusReason);
            item1.focusReason = Qt.TabFocusReason;
            verify(item1.visualFocus);

            keyClick(Qt.Key_Right);
            verify(item3.activeFocus && item3.visualFocus);
            verify(ring3.visible);

            // Enter activates focused item 3
            keyClick(Qt.Key_Return);
            compare(bar.currentIndex, 3);

            // RTL reverses Left/Right arrow direction
            bar.mirrored = true;
            keyClick(Qt.Key_Right);
            verify(item1.activeFocus);
        }

        function test_themeColorsNoShadowAndTextScaling_data() {
            return [{ tag: "light" }, { tag: "dark" }];
        }
        function test_themeColorsNoShadowAndTextScaling(data) {
            Theme.setThemeMode(data.tag);
            const bar = createTemporaryObject(modelBarFactory, scene);
            wait(40);

            compare(bar.containerColor, Theme.colors.surfaceContainer);
            compare(bar.activeIndicatorColor, Theme.colors.secondaryContainer);
            compare(bar.activeIconColor, Theme.colors.onSecondaryContainer);
            compare(bar.activeLabelColor, Theme.colors.secondary);
            compare(bar.inactiveIconColor, Theme.colors.onSurfaceVariant);
            compare(bar.inactiveLabelColor, Theme.colors.onSurfaceVariant);

            const shot = grabImage(scene);
            // Container background pixel inside bar (between items) is surfaceContainer
            compare(shot.pixel(20 + 4, 20 + 8), Theme.colors.surfaceContainer);
            // Above and below bar: strictly scene surface (zero elevation drop shadow)
            compare(shot.pixel(20 + 200, 18), Theme.colors.surface);
            compare(shot.pixel(20 + 200, 20 + 66), Theme.colors.surface);

            // Text scaling up to 2x grows bar height while keeping >= 64dp minimum
            bar.items = [
                { text: "Music catalog", iconName: "library_music" },
                { text: "Browse genres", iconName: "explore" },
                { text: "Live stations", iconName: "radio" }
            ];
            bar.width = 300;
            bar.textScale = 2.0;
            wait(20);
            verify(bar.implicitHeight >= 64);
            const label0 = findChild(bar.navItems[0], "navItemLabel");
            compare(label0.maximumLineCount, 2);
            verify(label0.font.pixelSize >= 22);
        }

        function test_validationRules() {
            const bar = createTemporaryObject(modelBarFactory, scene);
            verify(bar.valid);

            // Fewer than 3 items -> invalid
            bar.items = [
                { text: "首页", iconName: "home" },
                { text: "浏览", iconName: "explore" }
            ];
            verify(!bar.valid && !bar.visible);

            // 6 items: invalid in vertical (max 5), valid in horizontal (max 6)
            bar.items = [
                { text: "A", iconName: "home" },
                { text: "B", iconName: "explore" },
                { text: "C", iconName: "radio" },
                { text: "D", iconName: "search" },
                { text: "E", iconName: "person" },
                { text: "F", iconName: "settings" }
            ];
            verify(!bar.valid);
            bar.itemOrientation = "horizontal";
            verify(bar.valid);

            // 7 items -> invalid even in horizontal
            bar.items = bar.items.concat([{ text: "G", iconName: "star" }]);
            verify(!bar.valid);

            // Invalid orientation or empty label -> invalid
            bar.items = [
                { text: "首页", iconName: "home" },
                { text: "", iconName: "explore" },
                { text: "电台", iconName: "radio" }
            ];
            verify(!bar.valid);
        }
    }
}
