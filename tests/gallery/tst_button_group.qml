import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    id: scene
    width: 1400
    height: 560

    Gallery {
        id: gallery
        anchors.fill: parent
        currentId: "ButtonGroup"
    }

    TestCase {
        name: "GalleryButtonGroup"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function test_bothLayouts() {
            const standard = control("standardButtonGroup");
            const connected = control("connectedButtonGroup");
            const top = control("standardGroupViewport");
            const bottom = control("connectedGroupViewport");
            verify(standard.visible && connected.visible);
            verify(top.mapToItem(gallery, 0, top.height).y < bottom.mapToItem(gallery, 0, 0).y);
            compare(standard.selectionMode, "independent");
            compare(connected.selectionMode, "single");
            for (const group of [standard, connected]) {
                compare(group.buttons.length, 3);
                compare(group.size, "medium");
                const button = group.buttons[0];
                mouseMove(button, button.width / 2, button.height / 2);
                tryCompare(button, "hovered", true);
                compare(findChild(button, "buttonState").activeState, "hovered");
                verify(!findChild(button, "buttonShadow").visible);
                compare(group.width, group.implicitWidth);
                verify(group.width < bottom.width);
                fuzzyCompare(2 * group.x + group.width, bottom.width, 0.01);
            }

            mouseClick(standard.buttons[0]);
            mouseClick(standard.buttons[1]);
            compare(standard.checkedButtons.length, 2);
            compare(connected.checkedButtons.length, 0);
            mouseClick(connected.buttons[0]);
            mouseClick(connected.buttons[1]);
            compare(connected.checkedButtons.length, 1);
            verify(connected.buttons[1].checked);
            control("group-selectionRequired").click();
            verify(!standard.selectionRequired && connected.selectionRequired);
            control("group-selection-single").click();
            compare(standard.checkedButtons.length, 1);
            control("group-selection-multiple").click();
            mouseClick(connected.buttons[0]);
            compare(connected.checkedButtons.length, 2);
            compare(standard.checkedButtons.length, 1);
            control("group-selection-default").click();
            compare(standard.selectionMode, "independent");
            compare(connected.selectionMode, "single");

            scene.width = 900;
            control("group-size-extraLarge").click();
            control("group-shape-square").click();
            tryVerify(() => top.contentWidth > top.width && bottom.contentWidth > bottom.width);
            for (const group of [standard, connected]) {
                const area = group.connected ? bottom : top;
                const [day, focus, favorite] = group.buttons;
                compare(day.size, "extraLarge");
                compare(focus.shape, "square");
                day.forceActiveFocus(Qt.TabFocusReason);
                keyClick(Qt.Key_Right);
                keyClick(Qt.Key_Right);
                tryVerify(() => favorite.activeFocus && favorite.mapToItem(area, favorite.width, 0).x < area.width);
                if (group === standard)
                    compare(bottom.contentX, 0);
            }
            control("group-mirrored").click();
            for (const group of [standard, connected]) {
                const area = group.connected ? bottom : top;
                const favorite = group.buttons[2];
                favorite.forceActiveFocus(Qt.TabFocusReason);
                tryVerify(() => favorite.mapToItem(area, 0, 0).x > 0 && favorite.x < group.buttons[0].x);
            }
            control("group-enabled").click();
            verify(!standard.enabled && !connected.enabled);
        }
    }
}
