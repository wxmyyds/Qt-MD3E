import QtQuick
import QtTest
import "../support"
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

    Component {
        id: sharedRow
        M.ListItem {
            id: row
            x: 16; y: 16; width: 380
            onClick: () => {}
            property QtObject source: QtObject {
                property bool externalHover: false
                property bool hovered: externalHover
                property bool focused: false
                property bool pressed: false
            }
            headlineContent: Text { text: "Notifications" }
            leadingContent: M.Checkbox {
                objectName: "passiveCheckbox"
                checked: false
                onCheckedChange: null
                interactionSource: row.interactionSource
            }
        }
    }

    Component {
        id: liveSpec
        QtObject { property real start: 32; property real topStart: 12 }
    }
    Component {
        id: replacingRow
        M.ListItem {
            id: owner
            Component { id: replaced; Text { text: "Final" } }
            content: Text {
                text: "Original"
                Component.onCompleted: owner.content = replaced
            }
        }
    }

    WindowCapture { id: capture }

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

        function test_cornerRepaint_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_cornerRepaint(data) {
            Theme.setThemeMode(data.tag);
            mouseMove(scene, 440, 460);
            const row = createTemporaryObject(sharedRow, scene, {
                width: 180, shapes: M.ListItemDefaults.shapes({ shape: 0 })
            });
            const surface = findChild(row, "listItemSurface");
            function corner(x) {
                return capture.pixel(grabImage(capture), row, x, row.height - 2);
            }
            compare(corner(1), surface.color);
            row.shapes.shape = { bottomStart: 18, bottomEnd: 0 };
            tryVerify(() => surface.bottomLeftRadius === 18);
            compare(corner(1), scene.color);
            compare(corner(row.width - 2), surface.color);
            row.shapes.shape = 0;
            tryVerify(() => surface.bottomLeftRadius === 0);
            compare(corner(1), surface.color);
        }

        function test_sharedInteraction_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_sharedInteraction(data) {
            Theme.setThemeMode(data.tag);
            const row = createTemporaryObject(sharedRow, scene);
            const box = findChild(row, "passiveCheckbox");
            const layer = findChild(box, "checkboxState");
            function hasCheckboxTint() {
                const image = grabImage(capture);
                function pixel(x) {
                    return capture.pixel(image, layer, x, layer.height / 2);
                }
                // Compare the state layer's rim with the same row just outside it.
                return !Qt.colorEqual(pixel(5), pixel(-5));
            }
            mouseMove(row, 180, 24);
            tryVerify(() => row._hovered && !layer.hovered);
            tryVerify(() => !hasCheckboxTint());
            row.interactionSource = row.source;
            verify(row.source.hovered && layer.hovered);
            tryVerify(hasCheckboxTint);
            mousePress(row, 180, 24);
            verify(row.source.pressed && box._pressed);
            mouseRelease(row, 180, 24);
            verify(!row.source.pressed && !box._pressed);
            row.onClick = null;
            verify(!row.source.hovered && !layer.hovered);
            row.source.externalHover = true;
            verify(row._hovered && layer.hovered);
            row.interactionSource = null;
            verify(!row._hovered && !layer.hovered && row.source.hovered);
        }

        function test_reentrantContent() {
            const row = createTemporaryObject(replacingRow, scene);
            const headline = findChild(row, "listItemHeadline");
            compare(headline.item.text, "Final");
            compare(headline.children.length, 1);
        }

        function test_reassignDefaultListShapes() {
            const item = findChild(createTemporaryObject(baselineFactory, scene), "oneLine");
            const saved = item.shapes;
            item.onClick = () => {};
            verify(item.shapes !== saved);
            item.shapes = saved;
            wait(1);
            verify(!!item.shapes && item.shapes === saved);
        }

        function test_liveSpecLifetime() {
            const row = findChild(createTemporaryObject(baselineFactory, scene), "twoLine");
            const headline = findChild(row, "listItemHeadline");
            const spec = createTemporaryObject(liveSpec, scene);
            row.verticalAlignment = Qt.AlignTop;
            row.verticalAlignment = spec;
            row.contentPadding = spec;
            row.shapes.shape = spec;
            row.shapes.pressedShape = spec;
            compare(headline.x, 32);
            spec.start = 40;
            compare(headline.x, 40);
            spec.destroy();
            tryCompare(headline, "x", 16);
            row.width = 360;
            compare(row.verticalAlignment, Qt.AlignTop);
            compare(row.shapes.shape, null);
            compare(row.shapes.pressedShape, null);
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
