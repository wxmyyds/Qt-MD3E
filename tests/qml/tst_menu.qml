import QtQuick
import QtTest
import MD3E.Components
import MD3E.Color
import MD3E.Theme

Item {
    id: scene
    width: 640
    height: 420
    MouseArea {
        id: outside
        anchors.fill: parent
        property int hits: 0
        onClicked: hits++
    }
    Button {
        id: trigger
        text: "Options"
        x: 20
        y: 12
        down: pressed || menu.visible
        onClicked: menu.open()
        Keys.onDownPressed: menu.open()
        Keys.onUpPressed: menu.open()
    }
    Menu {
        id: menu
        target: trigger
        items: []
    }
    TestCase {
        id: test
        name: "Menu"
        when: windowShown
        property var results
        Connections {
            target: menu
            function onTriggered(path) { test.results.push(path); }
        }
        function init() {
            results = [];
            trigger.enabled = true;
            trigger.LayoutMirroring.enabled = false;
            trigger.x = 20;
            trigger.y = 12;
            menu.variant = "standard";
            menu.selectionMode = "action";
            menu.items = [{text: "New file", iconName: "add", trailingText: "Ctrl+N"},
                          {text: "Delete", enabled: false},
                          {text: "Share", groupBreak: "gap", supportingText: "Invite your team",
                           children: [{text: "Email", badge: 5}, {text: "Link", children: [{text: "Copy"}]}]}];
        }
        function cleanup() {
            menu.close();
            tryCompare(menu, "visible", false);
            Theme.reset();
        }
        function item(name) {
            const object = findChild(scene.Window.window.contentItem, name);
            verify(!!object, name);
            return object;
        }
        function row(path) { return item("menuItem-" + path); }
        function open() {
            mouseClick(trigger);
            tryCompare(menu, "opened", true);
        }
        function ring(path) { return findChild(row(path), "menuItemFocus").visible; }
        function test_pointerAndKeyboardFocus() {
            menu.items = [{text: "Name"}, {text: "Type"}];
            trigger.forceActiveFocus(Qt.TabFocusReason);
            open();
            verify(!ring(0));
            const state = findChild(row(1), "menuItemState");
            mouseMove(row(1), 35, 18);
            wait(Appearance.menu.hoverDelay + 60);
            compare(state.activeState, "hovered");
            verify(row(0).activeFocus && !ring(0) && !ring(1));
            keyClick(Qt.Key_Down);
            verify(ring(1));
            compare(state.activeState, "focused");
            mouseMove(row(1), 60, 18);
            compare(state.activeState, "hovered");
            verify(!ring(1));
            keyClick(Qt.Key_Escape);
            tryCompare(menu, "visible", false);
            verify(trigger.visualFocus);
            keyClick(Qt.Key_Space);
            tryCompare(menu, "opened", true);
            verify(ring(0));
            mouseClick(scene, 600, 390);
            tryCompare(menu, "visible", false);
            verify(!trigger.visualFocus);
            open();
            verify(!ring(0));
        }
        function test_selectionColumn_data() {
            return [{tag: "single", mode: "single", rtl: false, icons: false},
                    {tag: "singleRtl", mode: "single", rtl: true, icons: true},
                    {tag: "multiple", mode: "multiple", rtl: false, icons: true},
                    {tag: "multipleRtl", mode: "multiple", rtl: true, icons: false}];
        }
        function test_selectionColumn(data) {
            trigger.LayoutMirroring.enabled = data.rtl;
            menu.selectionMode = data.mode;
            menu.items = [{text: "Name", selected: true, iconName: data.icons ? "folder" : ""},
                          {text: "File type", trailingText: "F"}];
            function checkStart(i) {
                const r = row(i);
                const start = Appearance.menu.horizontalPadding + (r.chosen || r.entry.iconName
                    ? Appearance.menu.iconSize + Appearance.menu.spacing : 0);
                tryCompare(r, "labelStart", start);
                const leading = findChild(r, "menuLeading");
                tryCompare(leading, "opacity", r.chosen || r.entry.iconName ? 1 : 0);
                compare(leading.width, start - Appearance.menu.horizontalPadding);
                if (leading.width)
                    compare(findChild(r, "menuLeadingIcon").text, r.chosen ? "check" : r.entry.iconName);
                const title = findChild(r, "menuItemTitle");
                const x = title.mapToItem(r, 0, 0).x;
                compare(data.rtl ? r.width - x - title.width : x, start);
            }
            open();
            const width = row(0).width;
            verify(row(0).chosen && !row(1).chosen);
            checkStart(0);
            checkStart(1);
            mouseClick(row(1));
            if (data.mode === "single") {
                tryCompare(menu, "visible", false);
                open();
            }
            verify(row(1).chosen && !ring(1));
            checkStart(0);
            checkStart(1);
            compare(row(1).width, width);
            if (data.mode === "multiple") {
                mouseClick(row(0));
                verify(!row(0).chosen);
                checkStart(0);
            }
        }
        function test_actionGeometry() {
            open();
            compare(row(0).before, 2);
            verify(!item("menuScrollIndicator-0").visible);
            compare(row(0).targetHeight, 48);
            compare(findChild(row(0), "menuItemTitle").font.pixelSize, 14);
            compare(findChild(row(2), "menuSupport").font.pixelSize, 12);
            compare(findChild(row(0), "menuTail").font.pixelSize, 14);
            compare(row(0).labelStart, 44);
            compare(row(1).labelStart, 16);
            compare(row(2).before, 6);
            compare(row(2).after, 2);
            compare(findChild(row(2), "menuTrailingIcon").text, "arrow_right");
            const surface = findChild(row(0), "menuItemFocus").parent;
            compare(surface.x, 4);
            compare(surface.width, row(0).width - 8);
        }
        function test_popupMotion() {
            menu.open();
            const panel = item("menuPanel-0");
            compare(panel.expansion, 0.8);
            compare(panel.opacity, 0);
            tryCompare(menu, "opened", true);
            tryCompare(panel, "expansion", 1);
            compare(panel.opacity, 1);
            keyClick(Qt.Key_End);
            keyClick(Qt.Key_Right);
            const child = item("menuPanel-1");
            compare(child.expansion, 0.8);
            tryCompare(child, "expansion", 1);
            tryCompare(panel, "corner", Appearance.menu.inactiveRadius);
            tryCompare(child, "corner", 16);
            keyClick(Qt.Key_Escape);
            verify(!child.presented);
            verify(row(2).activeFocus);
            tryCompare(panel, "corner", Appearance.menu.radius);
        }
        function test_keyboard() {
            open();
            verify(row(0).activeFocus);
            compare(row(0).Accessible.role, Accessible.MenuItem);
            compare(row(0).Accessible.name, "New file");
            verify(row(0).width >= row(0).implicitWidth);
            keyClick(Qt.Key_Down);
            verify(row(1).activeFocus);
            keyClick(Qt.Key_Return);
            verify(menu.opened);
            compare(results.length, 0);
            keyClick(Qt.Key_S);
            verify(row(2).activeFocus);
            keyClick(Qt.Key_Right);
            verify(row("2-0").activeFocus && ring("2-0"));
            keyClick(Qt.Key_End);
            keyClick(Qt.Key_Space);
            verify(row("2-1-0").activeFocus);
            verify(row(2).submenuActive && row("2-1").submenuActive);
            verify(!ring(2) && !ring("2-1") && ring("2-1-0"));
            keyClick(Qt.Key_Escape);
            verify(row("2-1").activeFocus && !row("2-1").submenuActive);
            verify(row(2).submenuActive);
            keyClick(Qt.Key_Left);
            verify(row(2).activeFocus && !row(2).submenuActive);
            keyClick(Qt.Key_Right);
            keyClick(Qt.Key_Return);
            tryCompare(menu, "visible", false);
            compare(results, [[2, 0]]);
            verify(trigger.activeFocus);
        }
        function test_rapidCascade() {
            menu.open();
            keyClick(Qt.Key_End);
            keyClick(Qt.Key_Right);
            keyClick(Qt.Key_End);
            keyClick(Qt.Key_Right);
            tryCompare(menu, "opened", true);
            const first = item("menuPanel-0");
            const second = item("menuPanel-1");
            const third = item("menuPanel-2");
            compare(second.x, first.x + first.width + Appearance.menu.offset);
            compare(third.x, second.x + second.width + Appearance.menu.offset);
            verify(row("2-1-0").activeFocus);
        }
        function test_pressAnchor() {
            trigger.x = 100;
            trigger.y = 70;
            mousePress(trigger, 12, 8);
            mouseRelease(trigger, 17, 10);
            tryCompare(menu, "opened", true);
            const first = item("menuPanel-0");
            compare(first.x, 112);
            compare(first.y, 78);
            keyClick(Qt.Key_Escape);
            tryCompare(menu, "visible", false);
            keyClick(Qt.Key_Space);
            tryCompare(menu, "opened", true);
            const keyboard = item("menuPanel-0");
            compare(keyboard.x, trigger.x);
            compare(keyboard.y, trigger.y + trigger.height + Appearance.menu.offset);
            verify(ring(0));
            menu.close();
            tryCompare(menu, "visible", false);
            const touch = touchEvent(trigger);
            touch.press(0, trigger, 60, 25).commit();
            touch.release(0, trigger, 60, 25).commit();
            tryCompare(menu, "opened", true);
            const last = item("menuPanel-0");
            compare(last.x, 160);
            compare(last.y, 95);
            verify(!ring(0));
        }
        function test_flipFromPress() {
            trigger.x = scene.width - trigger.width - 12;
            trigger.y = scene.height - trigger.height - 16;
            mouseClick(trigger, 34, 20);
            tryCompare(menu, "opened", true);
            const panel = item("menuPanel-0");
            compare(panel.x + panel.width, Math.round(trigger.x + 34));
            compare(panel.y + panel.height, trigger.y + 20);
        }
        function test_placementAndRtl() {
            trigger.x = scene.width - trigger.width - 12;
            trigger.y = scene.height - trigger.height - 16;
            trigger.LayoutMirroring.enabled = true;
            mouseClick(trigger, 51, 24);
            tryCompare(menu, "opened", true);
            const parent = item("menuPanel-0");
            compare(parent.y + parent.height, trigger.y + 24);
            compare(parent.x + parent.width, Math.round(trigger.x + 51));
            keyClick(Qt.Key_End);
            keyClick(Qt.Key_Left);
            const child = item("menuPanel-1");
            verify(child.x + child.width <= parent.x);
            compare(findChild(row(2), "menuTrailingIcon").text, "arrow_left");
            keyClick(Qt.Key_Right);
            verify(row(2).activeFocus);
        }
        function test_hoverAndOutside() {
            menu.popup(40, 30);
            tryCompare(menu, "opened", true);
            compare(item("menuPanel-0").x, 60);
            mouseMove(row(2), 32, 30);
            tryVerify(() => !!findChild(scene.Window.window.contentItem, "menuItem-2-0"));
            tryCompare(item("menuPanel-1"), "expansion", 1);
            mouseMove(row("2-0"), 40, 22);
            const state = findChild(row(2), "menuItemState");
            verify(row(2).submenuActive && state.active);
            verify(!row(2).chosen && !ring(2) && !ring("2-0"));
            compare(menu.selectedPaths, []);
            mouseMove(row(0), 32, 22);
            tryCompare(row(2), "submenuActive", false);
            verify(!state.active);
            mouseClick(scene, 600, 390);
            tryCompare(menu, "visible", false);
            compare(outside.hits, 0);
            compare(results.length, 0);
        }
        function test_keyboardCancelsHover() {
            open();
            mouseMove(row(2), 40, 30);
            keyClick(Qt.Key_Home);
            wait(Appearance.menu.hoverDelay + 60);
            verify(row(0).activeFocus);
        }
        function test_multiAndTheme() {
            menu.selectionMode = "multiple";
            menu.items = [{text: "A", selected: true}, {text: "B"}];
            open();
            compare(menu.containerColor, Theme.colors.surfaceContainerLow);
            compare(menu.selectedContainerColor, Theme.colors.tertiaryContainer);
            Theme.setThemeMode("dark");
            menu.variant = "vibrant";
            compare(menu.containerColor, Theme.colors.tertiaryContainer);
            compare(menu.selectedContentColor, Theme.colors.onTertiary);
            verify(row(0).chosen);
            const b = row(1);
            const touch = touchEvent(b);
            touch.press(0, b, 40, 20).commit();
            wait(40);
            touch.release(0, b, 40, 20).commit();
            tryCompare(b, "chosen", true);
            verify(!ring(1));
            mouseClick(row(0));
            compare(menu.selectedPaths, [[1]]);
            compare(results, [[1], [0]]);
            verify(menu.items[0].selected);
            verify(menu.opened);
        }
        function test_pressFeedback() {
            menu.selectionMode = "multiple";
            trigger.focus = false;
            trigger.forceActiveFocus(Qt.TabFocusReason);
            verify(trigger.visualFocus);
            keyClick(Qt.Key_Down);
            tryCompare(menu, "opened", true);
            verify(trigger.down && ring(0));
            const first = row(0);
            const state = findChild(first, "menuItemState");
            const ripple = findChild(first, "menuItemRipple");
            mousePress(first, 1, first.before + 1);
            verify(ripple.active && !state.visible);
            mouseRelease(first, 1, first.before + 1);
            verify(first.chosen && !state.visible);
            tryCompare(ripple, "active", false);
            verify(state.visible);
            keyClick(Qt.Key_Escape);
            tryCompare(trigger, "down", false);
        }
        function test_disabledSelection() {
            menu.selectionMode = "multiple";
            menu.items = [{text: "Selected", enabled: false, selected: true}, {text: "Other", enabled: false}];
            open();
            const surface = findChild(row(0), "menuItemFocus").parent;
            for (const variant of ["standard", "vibrant"]) {
                menu.variant = variant;
                compare(row(1).ink, ColorScheme.applyAlpha(menu.contentColor, 0.38));
                compare(row(0).ink, ColorScheme.applyAlpha(menu.selectedContentColor, 0.38));
                tryCompare(surface, "color", menu.vibrant ? menu.selectedContainerColor
                    : ColorScheme.applyAlpha(menu.selectedContainerColor, 0.38));
            }
        }
        function test_scrolling() {
            menu.items = Array.from({length: 20}, (_, i) => ({text: "Action " + i, groupBreak: i === 1 ? "gap" : undefined}));
            open();
            verify(!row(1).gap);
            const view = item("menuViewport-0");
            verify(view.contentHeight > view.height);
            const indicator = item("menuScrollIndicator-0");
            verify(indicator.visible);
            compare(indicator.y, 16);
            verify(indicator.height < view.height);
            const touch = touchEvent(view);
            touch.press(0, view, 60, 260).commit();
            // Allow Flickable to cross the drag threshold and take the grab before scrolling.
            for (const y of [236, 210, 180, 150]) {
                wait(40);
                touch.move(0, view, 60, y).commit();
            }
            tryVerify(() => view.contentY > 0);
            verify(indicator.visible);
            touch.release(0, view, 60, 150).commit();
            tryCompare(view, "moving", false);
            verify(indicator.visible);
            keyClick(Qt.Key_End);
            verify(row(19).activeFocus);
            verify(view.contentY > 0);
            fuzzyCompare(indicator.y + indicator.height, view.height - 16, 0.01);
            keyClick(Qt.Key_Home);
            verify(row(0).activeFocus);
            compare(view.contentY, 0);
            compare(indicator.y, 16);
            verify(indicator.visible);
        }
        function test_lifecycle() {
            open();
            trigger.enabled = false;
            tryCompare(menu, "visible", false);
            trigger.enabled = true;
            menu.items = [{text: ""}];
            verify(!menu.valid);
            menu.open();
            verify(!menu.visible);
            menu.items = [{text: "A", children: []}];
            verify(!menu.valid);
            menu.items = [{text: "B"}];
            menu.open();
            tryCompare(menu, "opened", true);
            menu.items = [];
            tryCompare(menu, "visible", false);
        }
    }
}
