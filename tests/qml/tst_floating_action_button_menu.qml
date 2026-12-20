import QtQuick
import QtTest
import MD3E.Components
import MD3E.Theme

Item {
    id: scene
    width: 540
    height: 560
    MouseArea {
        id: outside
        anchors.fill: parent
        property int hits: 0
        onClicked: hits++
    }
    Component {
        id: factory
        FloatingActionButtonMenu {
            x: 400
            y: 440
            text: "Create"
            iconName: "add"
            actions: [{text: "Document", iconName: "description"},
                      {text: "Sheet", iconName: "table_chart", enabled: false},
                      {text: "Folder"}]
        }
    }
    TestCase {
        name: "FloatingActionButtonMenu"
        when: windowShown
        property var menu
        property var popup
        property var trigger
        property var selected

        function init() {
            menu = createTemporaryObject(factory, scene);
            verify(menu !== null);
            popup = findChild(menu, "fabMenuPopup");
            trigger = findChild(menu, "fabMenuTrigger");
            selected = [];
            menu.triggered.connect(index => selected.push(index));
        }
        function cleanup() {
            menu.close();
            tryCompare(popup, "visible", false);
            Theme.reset();
        }
        function action(index) {
            return findChild(popup.contentItem, "fabMenuAction" + index);
        }
        function test_layout_data() {
            return [{tag: "fab", side: 56}, {tag: "medium", side: 80}, {tag: "large", side: 96}];
        }
        function test_layout(data) {
            menu.size = data.tag;
            compare(menu.width, data.side);
            compare(trigger.width, data.side);
            mouseClick(trigger);
            tryCompare(popup, "opened", true);
            compare(trigger.width, 56);
            compare(trigger.effectiveIconSize, 20);
            compare(trigger.iconName, "close");
            compare(trigger.background.radius, 28);
            compare(trigger.mapToItem(menu, 56, 0), Qt.point(data.side, 0));
            compare(action(0).height, 56);
            verify(action(0).width > action(2).width);
            compare(action(1).y - action(0).y, 60);
            compare(action(2).mapToItem(menu, action(2).width, 56), Qt.point(data.side, -8));
            compare(action(0).Accessible.name, "Document");
            compare(action(0).effectiveRadius, 28);
            verify(!findChild(trigger, "fabTooltip").available);
            mouseClick(trigger);
            tryCompare(popup, "visible", false);
            compare(trigger.width, data.side);
            compare(trigger.iconName, "add");
            compare(selected.length, 0);
        }
        function test_keyboard() {
            trigger.forceActiveFocus(Qt.TabFocusReason);
            compare(trigger.Accessible.name, "Create");
            const collapsed = trigger.Accessible.description;
            keyClick(Qt.Key_Space);
            tryVerify(() => menu.expanded && trigger.activeFocus);
            verify(trigger.Accessible.description !== collapsed);
            compare(trigger.Accessible.name, menu.closeText);
            keyClick(Qt.Key_Tab);
            tryCompare(popup, "opened", true);
            verify(action(0).visualFocus);
            keyClick(Qt.Key_Down);
            verify(action(2).activeFocus);
            keyClick(Qt.Key_Tab);
            verify(trigger.activeFocus);
            keyClick(Qt.Key_Backtab);
            verify(action(2).activeFocus);
            keyClick(Qt.Key_Up);
            verify(action(0).activeFocus);
            keyClick(Qt.Key_Return);
            verify(!menu.expanded);
            compare(selected, [0]);
            tryCompare(popup, "visible", false);
            verify(trigger.activeFocus);
            keyClick(Qt.Key_Enter);
            tryCompare(popup, "opened", true);
            keyClick(Qt.Key_Escape);
            tryCompare(popup, "visible", false);
            verify(trigger.activeFocus);
            compare(selected, [0]);
        }
        function test_pointerAndOutside() {
            menu.open();
            tryCompare(popup, "opened", true);
            mouseClick(action(1));
            verify(menu.expanded);
            mouseMove(action(2), 20, 20);
            tryCompare(action(2), "hovered", true);
            mousePress(action(2));
            verify(findChild(action(2), "buttonRipple").active);
            mouseRelease(action(2));
            tryCompare(popup, "visible", false);
            compare(selected, [2]);
            menu.open();
            tryCompare(popup, "opened", true);
            outside.hits = 0;
            mouseClick(scene, 30, 40);
            tryCompare(popup, "visible", false);
            compare(outside.hits, 0);
            mouseClick(scene, 30, 40);
            compare(outside.hits, 1);
        }
        function test_shortWindowAndRtl() {
            menu.LayoutMirroring.enabled = true;
            menu.x = 20;
            menu.y = 160;
            menu.actions = Array.from({length: 6}, (_, i) => ({text: "Action " + i, iconName: "add"}));
            menu.open();
            tryCompare(popup, "opened", true);
            const view = findChild(popup.contentItem, "fabMenuViewport");
            verify(view.contentHeight > view.height);
            verify(action(0).mirrored);
            compare(action(0).mapToItem(menu, 0, 0).x, 0);
            compare(trigger.mapToItem(menu, 0, 0), Qt.point(0, 0));
            keyClick(Qt.Key_Up);
            verify(action(5).activeFocus && view.contentY > 0);
            compare(action(5).mapToItem(menu, 0, 56), Qt.point(0, -8));
            compare(trigger.mapToItem(menu, 0, 0), Qt.point(0, 0));
            const touch = touchEvent(action(5));
            touch.press(0, action(5), 30, 30).commit();
            touch.release(0, action(5), 30, 30).commit();
            tryCompare(popup, "visible", false);
            compare(selected, [5]);
        }
        function test_colors() {
            menu.open();
            tryCompare(popup, "opened", true);
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                for (const color of ["primary", "secondary", "tertiary"]) {
                    const onColor = "on" + color[0].toUpperCase() + color.slice(1);
                    for (const suffix of ["", "Container"]) {
                        menu.variant = color + suffix;
                        compare(menu.colorSet, color);
                        compare(trigger.contentColor, Theme.colors[onColor]);
                        compare(action(0).contentColor, Theme.colors[onColor + "Container"]);
                        tryCompare(trigger, "containerColor", Theme.colors[color]);
                        tryCompare(action(0), "containerColor", Theme.colors[color + "Container"]);
                    }
                }
            }
        }
        function test_validationAndLifecycle() {
            const initial = menu.actions;
            for (const invalid of [[], [initial[0]], Array(7).fill(initial[0]), [null, {}],
                                   [{text: " "}, initial[0]], [{text: "a\nb"}, initial[0]]]) {
                menu.actions = invalid;
                verify(!menu.valid && !menu.visible);
                menu.open();
                verify(!menu.expanded);
            }
            menu.actions = initial;
            menu.variant = "surface";
            verify(!menu.valid);
            menu.variant = "primary";
            menu.open();
            tryCompare(popup, "opened", true);
            menu.enabled = false;
            tryCompare(popup, "visible", false);
            verify(!trigger.enabled);
            menu.enabled = true;
            menu.open();
            verify(menu.expanded);
            menu.actions = initial.slice(0, 2);
            tryCompare(popup, "visible", false);
            compare(selected.length, 0);
        }
    }
}
