import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: scene
    width: 540; height: 560
    color: Theme.colors.surface

    Component {
        id: menuFactory
        M.FloatingActionButtonMenu {
            id: menu
            x: 240; y: 120
            property bool openState: false
            property var triggered: []
            expanded: openState
            button: M.ToggleFloatingActionButton {
                objectName: "trigger"
                checked: menu.openState
                onCheckedChange: v => menu.openState = v
                MaterialSymbol { text: menu.openState ? "close" : "add" }
            }
            M.FloatingActionButtonMenuItem {
                objectName: "item0"
                icon: MaterialSymbol { text: "description" }
                text: Text { text: "Document" }
                onClick: () => { menu.triggered.push(0); menu.openState = false; }
            }
            M.FloatingActionButtonMenuItem {
                objectName: "item1"
                icon: MaterialSymbol { text: "folder" }
                text: Text { text: "Folder" }
                onClick: () => { menu.triggered.push(1); menu.openState = false; }
            }
        }
    }

    TestCase {
        name: "FloatingActionButtonMenu"
        when: windowShown

        function cleanup() { Theme.reset(); }

        function test_expandStaggerAndTrigger() {
            const menu = createTemporaryObject(menuFactory, scene);
            const trigger = findChild(menu, "trigger");
            const item0 = findChild(menu, "item0");
            const item1 = findChild(menu, "item1");
            verify(!menu.expanded && !trigger.checked);

            mouseClick(trigger);
            verify(menu.expanded && trigger.checked);
            tryCompare(menu, "_stagger", 1);
            tryVerify(() => item0.visible && item1.visible);

            mouseClick(item0);
            compare(menu.triggered.length, 1);
            compare(menu.triggered[0], 0);
            verify(!menu.expanded);
            tryCompare(menu, "_stagger", 0);
        }
    }
}
