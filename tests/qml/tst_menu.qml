import QtQuick
import QtTest
import MD3E.Components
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
        onClicked: menu.open()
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
            verify(row("2-0").activeFocus);
            keyClick(Qt.Key_End);
            keyClick(Qt.Key_Space);
            verify(row("2-1-0").activeFocus);
            keyClick(Qt.Key_Escape);
            verify(row("2-1").activeFocus);
            keyClick(Qt.Key_Left);
            verify(row(2).activeFocus);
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
        function test_placementAndRtl() {
            trigger.x = scene.width - trigger.width - 12;
            trigger.y = scene.height - trigger.height - 16;
            trigger.LayoutMirroring.enabled = true;
            open();
            const parent = item("menuPanel-0");
            verify(parent.y + parent.height <= trigger.y);
            compare(parent.x + parent.width, trigger.x + trigger.width);
            keyClick(Qt.Key_End);
            keyClick(Qt.Key_Left);
            const child = item("menuPanel-1");
            verify(child.x + child.width <= parent.x);
            keyClick(Qt.Key_Right);
            verify(row(2).activeFocus);
        }
        function test_hoverAndOutside() {
            menu.popup(40, 30);
            tryCompare(menu, "opened", true);
            compare(item("menuPanel-0").x, 60);
            mouseMove(row(2), 32, 30);
            tryVerify(() => !!findChild(scene.Window.window.contentItem, "menuItem-2-0"));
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
            mouseClick(row(0));
            compare(menu.selectedPaths, [[1]]);
            compare(results, [[1], [0]]);
            verify(menu.items[0].selected);
            verify(menu.opened);
        }
        function test_scrolling() {
            menu.items = Array.from({length: 20}, (_, i) => ({text: "Action " + i, groupBreak: i === 1 ? "gap" : undefined}));
            open();
            verify(!row(1).gap);
            const view = item("menuViewport-0");
            verify(view.contentHeight > view.height);
            keyClick(Qt.Key_End);
            verify(row(19).activeFocus);
            verify(view.contentY > 0);
            keyClick(Qt.Key_Home);
            verify(row(0).activeFocus);
            compare(view.contentY, 0);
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
