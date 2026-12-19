import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    width: 900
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

        function test_realGroupAndProperties() {
            const group = control("currentButtonGroup");
            const day = control("groupDay");
            const focus = control("groupFocus");
            const favorite = control("groupFavorite");
            verify(day.visible && focus.visible && favorite.visible);
            compare(group.buttons.length, 3);
            compare(group.variant, "standard");
            compare(group.size, "medium");
            compare(group.selectionMode, "independent");
            verify(day.checkable);
            mouseClick(day);
            verify(day.checked);
            mouseClick(focus);
            verify(day.checked && focus.checked);

            control("group-selection-single").click();
            compare(group.selectionMode, "single");
            mouseClick(focus);
            verify(focus.checked);
            verify(!day.checked);

            control("group-variant-connected").click();
            compare(group.variant, "connected");
            verify(!control("group-selection-independent").enabled);
            control("group-selection-multiple").click();
            compare(group.selectionMode, "multiple");
            mouseClick(day);
            verify(day.checked && focus.checked);

            control("group-size-extraLarge").click();
            compare(group.size, "extraLarge");
            compare(day.size, "extraLarge");
            control("group-shape-square").click();
            compare(group.shape, "square");
            compare(focus.shape, "square");

            const area = control("buttonGroupViewport");
            verify(area.contentWidth > area.width);
            day.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            keyClick(Qt.Key_Right);
            tryVerify(() => favorite.activeFocus && favorite.mapToItem(area, favorite.width, 0).x < area.width);
            control("group-mirrored").click();
            favorite.forceActiveFocus(Qt.TabFocusReason);
            tryVerify(() => favorite.mapToItem(area, 0, 0).x > 0 && favorite.x < day.x);
            control("group-enabled").click();
            verify(!group.enabled && !day.enabled && !focus.enabled && !favorite.enabled);
            control("group-selectionRequired").click();
            verify(group.selectionRequired);
        }
    }
}
