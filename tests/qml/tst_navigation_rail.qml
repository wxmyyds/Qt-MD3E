import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M

Rectangle {
    id: scene
    width: 720; height: 680
    color: Theme.colors.background
    M.Button { id: opener; x: 470; y: 80; text: "Open" }
    Component {
        id: factory
        M.NavigationRail {
            height: scene.height
            fabIconName: "edit"
            fabText: "Create"
            items: [
                { text: "Home", iconName: "home" },
                { text: "Inbox", iconName: "mail", badge: 18 },
                { text: "Saved", iconName: "bookmark", badge: true },
                { text: "Downloads", iconName: "download", expandedOnly: true, section: "Library" }
            ]
        }
    }
    Component {
        id: declared
        M.NavigationRail {
            height: scene.height
            M.NavigationRailItem { text: "首页"; iconName: "home" }
            M.NavigationRailItem { text: "My files"; iconName: "library_music"; checked: true }
            M.NavigationRailItem { text: "电台"; iconName: "radio"; enabled: false }
        }
    }
    TestCase {
        name: "NavigationRail"
        when: windowShown
        function cleanup() { Theme.reset(); }
        function part(item, name) {
            const o = findChild(item, name);
            verify(!!o, name);
            return o;
        }
        function test_geometryAndSelection() {
            const rail = createTemporaryObject(factory, scene);
            verify(rail.valid);
            compare(rail.width, 96);
            compare(rail.primaryCount, 3);
            compare(rail.count, 4);
            const [home, inbox, saved, downloads] = rail.navItems;
            const old = part(home, "navItemActiveIndicator");
            const pill = part(inbox, "navItemActiveIndicator");
            const badge = part(inbox, "navItemBadge");
            compare(old.width, 56);
            compare(old.height, 32);
            compare(home.height, 64);
            compare(inbox.y - home.y, 68);
            verify(!downloads.visible);
            compare(badge.parent, part(inbox, "navItemIconHost"));
            let activated = -1, repeats = 0;
            rail.activated.connect(i => activated = i);
            rail.reselected.connect(() => ++repeats);
            mousePress(inbox, 3, 32);
            verify(inbox.down && part(inbox, "navItemRipple").active);
            mouseRelease(inbox, 3, 32);
            compare(activated, 1);
            tryVerify(() => pill.width > 0 && pill.width < 56);
            tryCompare(pill, "width", 56);
            verify(!old.visible && inbox.Accessible.checked && !inbox.visualFocus);
            mouseClick(inbox);
            compare(repeats, 1);
            rail.open();
            tryVerify(() => rail.width > 96 && rail.width < 256);
            tryCompare(rail, "width", 256);
            compare(pill.height, 56);
            compare(inbox.height, 56);
            compare(inbox.width, rail.width);
            compare(inbox.resolvedLabelColor, Theme.colors.secondary);
            verify(downloads.visible && downloads.sectionHeight > 0);
            const label = part(inbox, "navItemLabel");
            compare(label.font.pixelSize, 14);
            compare(label.lineCount, 1);
            compare(badge.mapToItem(label, 0, 0).x, label.width + 8);
            mouseClick(downloads, 250, 28);
            compare(rail.currentIndex, 3);
            rail.close();
            tryCompare(rail, "width", 96);
            verify(!downloads.visible && downloads.selected);
            compare(badge.parent, part(inbox, "navItemIconHost"));
        }
        function test_keyboardAndScaling() {
            const rail = createTemporaryObject(declared, scene, { narrow: true, showMenu: false });
            compare(rail.width, 80);
            compare(rail.currentIndex, 1);
            const [first, second, disabled] = rail.navItems;
            const label = part(second, "navItemLabel");
            compare(label.lineCount, 1);
            first.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Down);
            verify(second.activeFocus && part(second, "navItemFocusRing").visible);
            keyClick(Qt.Key_Down);
            verify(first.activeFocus && !disabled.activeFocus);
            keyClick(Qt.Key_Space);
            compare(rail.currentIndex, 0);
            rail.textScale = 2;
            verify(label.implicitWidth > label.maxAvailableWidth);
            verify(label.lineCount >= 2 && !label.truncated && second.height > 64);
            rail.centered = true;
            verify(first.mapToItem(rail, 0, 0).y > 100);
            rail.height = 140;
            second.forceActiveFocus(Qt.TabFocusReason);
            tryVerify(() => second.mapToItem(rail, 0, second.height).y <= rail.height + 1);
        }
        function test_modal() {
            const rail = createTemporaryObject(factory, scene, {modal: true});
            opener.forceActiveFocus(Qt.TabFocusReason);
            rail.open();
            tryCompare(rail.surface, "width", 256);
            compare(rail.width, 96);
            verify(rail.overlay.visible && rail.overlay.modal);
            compare(rail.surface.color, Theme.colors.surfaceContainer);
            compare(rail.surface.topRightRadius, 16);
            const menu = part(rail.surface, "navigationRailMenu");
            const fab = part(rail.surface, "navigationRailFab");
            verify(menu.activeFocus);
            keyClick(Qt.Key_Tab);
            verify(fab.activeFocus);
            keyClick(Qt.Key_Down);
            verify(rail.navItems[0].activeFocus);
            keyClick(Qt.Key_Up);
            verify(fab.activeFocus);
            keyClick(Qt.Key_Up);
            verify(menu.activeFocus);
            keyClick(Qt.Key_Backtab);
            verify(rail.navItems[3].activeFocus);
            keyClick(Qt.Key_Tab);
            verify(menu.activeFocus);
            keyClick(Qt.Key_Escape);
            tryVerify(() => !rail.overlay.visible && opener.activeFocus);
            rail.hideOnCollapse = true;
            compare(rail.width, 0);
            rail.open();
            tryCompare(rail.surface, "width", 256);
            mouseClick(scene, 500, 300);
            tryVerify(() => !rail.overlay.visible && !rail.expanded);
            rail.open();
            tryCompare(rail.surface, "width", 256);
            mouseClick(rail.navItems[2]);
            compare(rail.currentIndex, 2);
            tryVerify(() => !rail.overlay.visible && opener.activeFocus);
        }
        function test_render_data() { return [{tag: "light"}, {tag: "dark"}]; }
        function test_render(data) {
            Theme.setThemeMode(data.tag);
            const rail = createTemporaryObject(factory, scene, {dividerVisible: true});
            const fab = part(rail.surface, "navigationRailFab");
            compare(rail.containerColor, Theme.colors.surface);
            compare(fab.fabElevation, 0);
            const point = fab.mapToItem(scene, fab.width / 2, fab.height + 2);
            for (const hover of [false, true]) {
                mouseMove(hover ? fab : opener);
                wait(180);
                compare(fab.hovered, hover);
                const shot = grabImage(scene);
                compare(shot.pixel(point.x, point.y), Theme.colors.surface);
                compare(shot.pixel(98, 200), scene.color);
            }
            rail.mirrored = true;
            rail.fullWidthIndicator = true;
            rail.open();
            tryCompare(rail, "width", 256);
            const first = rail.navItems[0];
            const pill = part(first, "navItemActiveIndicator");
            compare(pill.width, 224);
            verify(part(first, "navItemIconHost").x > part(first, "navItemLabel").x);
            compare(part(rail.surface, "navigationRailDivider").x, 0);
        }
        function test_validationAndWidths() {
            const rail = createTemporaryObject(factory, scene, {expanded: true, expandedWidth: 400});
            compare(rail.width, 360);
            rail.expandedWidth = 100;
            compare(rail.width, 220);
            const a = rail.items.slice(0, 3);
            rail.items = a.slice(0, 2);
            verify(!rail.valid);
            rail.items = a.concat(a, a);
            verify(!rail.valid);
            rail.items = a.concat(a, a.slice(0, 1));
            verify(rail.valid);
            rail.items = a.concat([{iconName: "check", text: "", expandedOnly: true}]);
            verify(!rail.valid);
        }
    }
}
