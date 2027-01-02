import QtQuick
import QtTest
import "../support"
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    id: scene
    width: 640; height: 240
    color: Theme.colors.surface

    Component {
        id: scopedItems
        M.ButtonGroup {
            id: group
            property int clicks: 0
            M.ButtonGroupClickableItem { label: "Play"; onClick: () => ++group.clicks }
            M.ButtonGroupToggleableItem {
                label: "Loop"
                checked: false
                onCheckedChange: value => checked = value
            }
        }
    }
    Component {
        id: standardGroupFactory
        M.ButtonGroup {
            id: grp
            x: 16; y: 16
            property int clicks: 0
            M.FilledTonalButton { objectName: "b0"; onClick: () => ++grp.clicks; Text { text: "Day" } }
            M.FilledTonalButton { objectName: "b1"; onClick: () => ++grp.clicks; Text { text: "Week" } }
            M.FilledTonalButton { objectName: "b2"; onClick: () => ++grp.clicks; Text { text: "Month" } }
            M.FilledTonalButton { objectName: "b3"; onClick: () => ++grp.clicks; Text { text: "Year" } }
        }
    }

    Component {
        id: connectedGroupFactory
        M.ButtonGroup {
            id: cgrp
            x: 16; y: 96
            horizontalArrangement: M.ButtonGroupDefaults.connectedSpaceBetweenArrangement
            overflowIndicator: null
            property int selectedIndex: 0
            M.ToggleButton {
                objectName: "t0"
                checked: cgrp.selectedIndex === 0
                shapes: M.ButtonGroupDefaults.connectedLeadingButtonShapes()
                onCheckedChange: v => { if (v) cgrp.selectedIndex = 0; }
                Text { text: "Day" }
            }
            M.ToggleButton {
                objectName: "t1"
                checked: cgrp.selectedIndex === 1
                shapes: M.ButtonGroupDefaults.connectedMiddleButtonShapes()
                onCheckedChange: v => { if (v) cgrp.selectedIndex = 1; }
                Text { text: "Week" }
            }
            M.ToggleButton {
                objectName: "t2"
                checked: cgrp.selectedIndex === 2
                shapes: M.ButtonGroupDefaults.connectedTrailingButtonShapes()
                onCheckedChange: v => { if (v) cgrp.selectedIndex = 2; }
                Text { text: "Month" }
            }
        }
    }

    WindowCapture { id: capture }

    TestCase {
        name: "ButtonGroup"
        when: windowShown

        function cleanup() {
            mouseMove(scene, scene.width - 2, scene.height - 2);
            Theme.reset();
        }

        Component {
            id: initiallyChecked
            M.ButtonGroupToggleableItem { label: "Week"; checked: true; onCheckedChange: value => checked = value }
        }

        function test_initialLabelColor() {
            const button = createTemporaryObject(initiallyChecked, scene);
            const label = button._styledItems[0];
            compare(label.color, button.colors.checkedContentColor);
            button.checked = false;
            compare(label.color, button.colors.contentColor);
            button.checked = true;
            Theme.setDark(!Theme.dark);
            compare(label.color, Theme.colors.onSecondary);
        }

        function test_weightedMinimumWidths() {
            const g = createTemporaryObject(scopedItems, scene, { width: 400 });
            const [a, b] = g._items;
            a.weight = 20;
            b.weight = 1;
            compare(b.width, Math.ceil(b.implicitWidth));
            compare(b.x + b.width, g.width);
            g.LayoutMirroring.enabled = true;
            compare(b.x, 0);
            a.weight = 1;
            compare(a.width, b.width);
            compare(a.x + a.width, g.width);
        }

        function test_scopeItems() {
            const g = createTemporaryObject(scopedItems, scene);
            tryVerify(() => g._items.length === 2 && g._items[1].x > 0);
            mouseClick(g._items[0]);
            compare(g.clicks, 1);
            mouseClick(g._items[1]);
            verify(g._items[1].checked);
        }

        function test_groupHasNoIndependentShadows_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_groupHasNoIndependentShadows(data) {
            Theme.setThemeMode(data.tag);
            const group = createTemporaryObject(standardGroupFactory, scene);
            const first = findChild(group, "b0"), second = findChild(group, "b1");
            tryVerify(() => second.x > first.width);
            const before = grabImage(capture);
            mouseMove(first);
            tryCompare(first, "hovered", true);
            wait(220);
            const after = grabImage(capture);
            for (const button of [first, second]) {
                const bg = button.background;
                const p = capture.point(before, bg, button.width / 2, bg.height + 1);
                compare(before.pixel(p.x, p.y), scene.color);
                compare(after.pixel(p.x, p.y), scene.color);
            }
            verify(findChild(first, "buttonSurfaceState").hovered);
        }

        function test_standardLayoutAndElasticPress() {
            const g = createTemporaryObject(standardGroupFactory, scene);
            wait(10);
            const b0 = findChild(g, "b0"), b1 = findChild(g, "b1");
            const w0 = b0.width, w1 = b1.width;
            compare(b1.x - (b0.x + b0.width), M.ButtonGroupDefaults.betweenSpace);

            mousePress(b1, b1.width / 2, b1.height / 2);
            tryVerify(() => b1.width > w1 && b0.width < w0);
            mouseRelease(b1, b1.width / 2, b1.height / 2);
            compare(g.clicks, 1);
            tryCompare(b1, "width", w1);
        }

        function test_overflowMenu() {
            const g = createTemporaryObject(standardGroupFactory, scene, { width: 220 });
            wait(10);
            verify(g._hasOverflow);
            verify(g._visibleCount < 4);
            g.menuState.show();
            verify(g.menuState.isExpanded);
            g.menuState.dismiss();
            verify(!g.menuState.isExpanded);
        }

        function test_overflowDispatchAndDisabledState() {
            const g = createTemporaryObject(standardGroupFactory, scene, { width: 150 });
            const first = findChild(g, "b0"), last = findChild(g, "b3");
            first.enabled = false;
            wait(20);
            verify(!first.enabled && !last.visible);
            mouseClick(findChild(g, "buttonGroupOverflow"));
            tryVerify(() => g.menuState.isExpanded);
            keyClick(Qt.Key_Escape);
            tryVerify(() => !g.menuState.isExpanded);
            g.width = g.implicitWidth;
            tryVerify(() => last.visible);
            verify(!first.enabled);
            g.LayoutMirroring.enabled = true;
            tryVerify(() => first.x > last.x);
        }

        function test_connectedShapesAndSelection() {
            const cg = createTemporaryObject(connectedGroupFactory, scene);
            wait(10);
            const t0 = findChild(cg, "t0"), t1 = findChild(cg, "t1"), t2 = findChild(cg, "t2");
            compare(t1.x - (t0.x + t0.width), M.ButtonGroupDefaults.connectedSpaceBetween);
            verify(t0.checked && !t1.checked);
            mouseClick(t1);
            compare(cg.selectedIndex, 1);
            verify(!t0.checked && t1.checked && !t2.checked);
            mouseClick(t2);
            compare(cg.selectedIndex, 2);
        }
    }
}
