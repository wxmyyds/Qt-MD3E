import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: scene
    width: 460; height: 480
    color: Theme.colors.surfaceContainer

    Component {
        id: baselineFactory
        Column {
            x: 16; y: 16; width: 380
            M.ListItem {
                objectName: "oneLine"
                width: parent.width
                headlineContent: Text { text: "Single line item" }
                leadingContent: MaterialSymbol { text: "folder" }
            }
            M.ListItem {
                objectName: "twoLine"
                width: parent.width
                headlineContent: Text { text: "Two line item" }
                supportingContent: Text { text: "Supporting summary text" }
                trailingContent: Text { text: "100+" }
            }
            M.ListItem {
                objectName: "threeLine"
                width: parent.width
                overlineContent: Text { text: "CATEGORY" }
                headlineContent: Text { text: "Three line item" }
                supportingContent: Text { text: "Longer supporting description text" }
            }
        }
    }

    Component {
        id: segmentedFactory
        Column {
            id: segCol
            x: 16; y: 16; width: 380
            spacing: M.ListItemDefaults.segmentedGap
            property int selectedIndex: 0
            property int clicks: 0
            Repeater {
                model: 3
                delegate: M.SegmentedListItem {
                    required property int index
                    objectName: "seg-" + index
                    width: segCol.width
                    selected: segCol.selectedIndex === index
                    shapes: M.ListItemDefaults.segmentedShapes(index, 3)
                    onClick: () => { ++segCol.clicks; segCol.selectedIndex = index; }
                    leadingContent: MaterialSymbol { text: "star" }
                    supportingContent: index === 1 ? supComp : null
                    Component { id: supComp; Text { text: "Subtext" } }
                    Text { text: "Segmented " + index }
                }
            }
        }
    }

    TestCase {
        name: "Lists"
        when: windowShown

        function cleanup() { Theme.reset(); }

        function test_baselineHeightsAndShapes_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_baselineHeightsAndShapes(data) {
            Theme.setThemeMode(data.tag);
            const col = createTemporaryObject(baselineFactory, scene);
            wait(10);
            const one = findChild(col, "oneLine");
            const two = findChild(col, "twoLine");
            const three = findChild(col, "threeLine");
            compare(one.height, 56);
            compare(two.height, 72);
            verify(three.height >= 88);
            compare(one.colors.containerColor, Theme.colors.surface);
            compare(one.colors.contentColor, Theme.colors.onSurface);
        }

        function test_segmentedSelectionAndShapes() {
            compare(M.ListItemDefaults.segmentedGap, 2);
            const seg = createTemporaryObject(segmentedFactory, scene);
            wait(10);
            const s0 = findChild(seg, "seg-0"), s1 = findChild(seg, "seg-1"), s2 = findChild(seg, "seg-2");
            verify(s0.selected && !s1.selected);
            mouseClick(s1);
            compare(seg.clicks, 1);
            compare(seg.selectedIndex, 1);
            verify(!s0.selected && s1.selected && !s2.selected);
        }
    }
}
