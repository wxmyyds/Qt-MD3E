import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    id: scene
    width: 460; height: 480; color: Theme.colors.surfaceContainer
    M.Button { id: before; text: "Before" }
    M.List {
        id: list
        x: 24; y: 60; width: 400; height: 340
        model: 6
        property bool expand: false
        property bool custom: false
        property bool showOverline: false
        property int disabledIndex: -1
        property int dragIndex: -1
        property int hits: 0
        property int secondary: -1
        onActivated: hits++
        onActionTriggered: (i, action) => secondary = 10 * i + action
        delegate: M.ListItem {
            text: "Item " + index
            overline: list.showOverline && index === 1 ? "Group" : ""
            enabled: index !== list.disabledIndex
            dragged: index === list.dragIndex
            iconName: list.custom ? "" : "folder"
            supportingText: index === 1 ? "Summary" : ""
            expandedContent: list.expand ? extra : null
            leading: list.custom ? square : null
            content: list.custom ? customText : null
            trailing: list.custom ? square : null
            actions: list.selectionMode === "multiAction" ? [{text: "Save", iconName: "bookmark"},
                {text: "Share", iconName: "share"}] : []
        }
    }
    M.Button { id: after; y: 410; text: "After" }
    Component { id: square; Rectangle { implicitWidth: 32; implicitHeight: 32; color: "red" } }
    Component { id: customText; Text { text: "Custom"; height: 75 } }
    Component { id: extra; Rectangle { implicitHeight: 64; color: "teal" } }
    Component {
        id: initialList
        M.List {
            width: 240; height: 120
            selectionMode: "singleSelect"
            selectedIndexes: [2]
            model: ["First", "Second", "Third"]
            delegate: M.ListItem {
                required property string modelData
                text: modelData
            }
        }
    }
    TestCase {
        name: "Lists"
        when: windowShown
        function item(i) { return list.itemAtIndex(i); }
        function main(i) { return findChild(item(i), "listPrimary"); }
        function init() {
            before.forceActiveFocus(Qt.TabFocusReason);
            list.model = 6; list.variant = "standard"; list.selectionMode = "singleAction";
            list.disabledIndex = -1; list.dragIndex = -1;
            list.expand = false; list.custom = false; list.showOverline = false; list.dividers = false;
            list.expandedIndexes = []; list.selectedIndexes = [];
            list.hits = 0; list.secondary = -1; list.currentIndex = 0;
            list.positionViewAtBeginning(); list.forceLayout();
            tryVerify(() => !!item(1) && item(1).valid);
        }
        function cleanup() { Theme.reset(); }
        function test_layout() {
            compare(item(0).width, list.width); compare(item(0).height, 56);
            compare(item(1).height, 72); list.variant = "segmented";
            compare(list.spacing, 2); compare(item(0).topRadius, 16); compare(item(0).bottomRadius, 4);
            compare(item(5).bottomRadius, 16);
            list.dividers = true; verify(!list.valid); list.variant = "standard"; verify(list.valid);
            list.custom = true; tryCompare(item(0), "height", 95);
        }
        function test_initial() {
            const view = createTemporaryObject(initialList, scene);
            view.forceLayout(); compare(view.selectedIndexes, [2]);
            verify(view.itemAtIndex(2).selected); compare(view.itemAtIndex(2).text, "Third");
        }
        function test_restoreExpansion() {
            list.model = 200; list.expand = true; list.forceLayout();
            mouseClick(main(1)); tryCompare(item(1), "height", 136);
            compare(main(1).Accessible.description, "Expanded");
            list.currentIndex = 199; list.positionViewAtEnd();
            tryVerify(() => !item(1));
            list.currentIndex = 1; list.positionViewAtBeginning();
            tryVerify(() => item(1)?.expanded && item(1).height === 136);
        }
        function test_selection() {
            list.selectionMode = "singleSelect";
            mouseClick(main(1)); compare(list.selectedIndexes, [1]); verify(item(1).selected);
            mouseClick(main(0)); compare(list.selectedIndexes, [0]); verify(!item(1).selected);
            list.selectionMode = "multiSelect"; compare(list.selectedIndexes, []);
            mouseClick(item(0), 374, 22); mouseClick(main(1)); compare(list.selectedIndexes, [0, 1]);
            mouseClick(main(0)); compare(list.selectedIndexes, [1]); compare(list.hits, 5);
            verify(main(1).Accessible.checked); compare(main(1).Accessible.name, "Item 1, Summary");
        }
        function test_keys() {
            list.selectionMode = "singleSelect"; list.selectedIndexes = [1]; list.disabledIndex = 2;
            keyClick(Qt.Key_Tab); tryVerify(() => main(1).activeFocus && item(1).visualFocus);
            keyClick(Qt.Key_Down); compare(list.currentIndex, 3);
            keyClick(Qt.Key_Space); compare(list.selectedIndexes, [3]); verify(item(3).visualFocus);
            keyClick(Qt.Key_Tab); verify(after.activeFocus);
            keyClick(Qt.Key_Tab, Qt.ShiftModifier); verify(main(3).activeFocus);
            mouseClick(main(3)); verify(main(3).activeFocus && !item(3).visualFocus);
        }
        function test_actionHeight() {
            list.selectionMode = "multiAction";
            const row = item(1);
            list.showOverline = true;
            list.forceLayout();
            const button = findChild(row, "listAction1");
            compare(row.height, 88);
            tryVerify(() => button.x > 0 && button.height === row.headerHeight);
            mouseClick(button, 20, button.height - 2);
            compare(list.secondary, 11);
            compare(list.hits, 0);
            list.showOverline = false;
        }
        function test_actions() {
            list.selectionMode = "multiAction";
            tryVerify(() => findChild(item(1), "listAction1")?.x > 0);
            keyClick(Qt.Key_Tab); verify(main(0).activeFocus);
            keyClick(Qt.Key_Right); compare(scene.Window.window.activeFocusItem.text, "Save");
            keyClick(Qt.Key_Return); compare(list.secondary, 0); compare(list.hits, 0);
            verify(scene.Window.window.activeFocusItem.visualFocus);
            keyClick(Qt.Key_Down); keyClick(Qt.Key_Space); compare(list.secondary, 1);
            keyClick(Qt.Key_Right); verify(main(1).activeFocus);
            keyClick(Qt.Key_Left); compare(scene.Window.window.activeFocusItem.text, "Share");
            mouseClick(item(1), 360, 32); compare(list.secondary, 11); compare(list.hits, 0);
            mouseClick(main(1)); compare(list.hits, 1);
        }
        function test_expand() {
            list.expand = true; mouseClick(main(1)); compare(list.expandedIndexes, [1]);
            tryCompare(item(1), "height", 136); mouseClick(main(1)); tryCompare(item(1), "height", 72);
            compare(list.expandedIndexes, []);
        }
        function test_scroll() {
            list.model = 200; list.selectionMode = "multiSelect"; list.forceLayout();
            keyClick(Qt.Key_Tab); keyClick(Qt.Key_Up); compare(list.currentIndex, 199);
            keyClick(Qt.Key_Return); compare(list.selectedIndexes, [199]);
            keyClick(Qt.Key_Down); compare(list.currentIndex, 0);
            tryVerify(() => !item(199)); keyClick(Qt.Key_Up); verify(list.currentItem.selected);
            list.model = 4; tryCompare(list, "count", 4); compare(list.selectedIndexes, []);
        }
        function test_inactive() {
            list.disabledIndex = 0; list.dragIndex = 1;
            mouseClick(item(0)); mouseClick(item(1)); compare(list.hits, 0);
            list.selectionMode = "readOnly"; mouseClick(item(2)); compare(list.hits, 0);
            keyClick(Qt.Key_Tab); verify(after.activeFocus);
        }
    }
}
