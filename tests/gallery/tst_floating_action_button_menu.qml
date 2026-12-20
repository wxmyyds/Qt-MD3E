import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    width: 1060
    height: 720
    Gallery {
        id: gallery
        anchors.fill: parent
        currentId: "FloatingActionButtonMenu"
    }
    TestCase {
        name: "GalleryFabMenu"
        when: windowShown
        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }
        function test_preview() {
            const menu = control("currentFabMenu");
            const trigger = findChild(menu, "fabMenuTrigger");
            const popup = findChild(menu, "fabMenuPopup");
            compare(menu.actions.length, 3);
            control("fabMenu-count-6").click();
            control("fabMenu-disableSecond").click();
            control("fabMenu-rtl").click();
            control("fab-size-large").click();
            control("fab-variant-tertiary").click();
            compare(menu.actions.length, 6);
            compare(menu.variant, "tertiary");
            compare(menu.size, "large");
            tryCompare(menu, "x", 24);
            mouseClick(trigger);
            tryCompare(popup, "opened", true);
            verify(!findChild(popup.contentItem, "fabMenuAction1").enabled);
            const action = findChild(popup.contentItem, "fabMenuAction2");
            mouseMove(action, 20, 20);
            tryCompare(action, "hovered", true);
            verify(!findChild(action, "buttonShadow").visible);
            verify(findChild(trigger, "fabShadow").visible);
            mouseClick(action);
            tryCompare(popup, "visible", false);
            compare(control("fabMenuStatus").text, "新建 · 演示文稿");
            control("fabMenu-count-2").click();
            compare(menu.actions.length, 2);
            menu.open();
            tryCompare(popup, "opened", true);
            gallery.currentId = "ExtendedFloatingActionButton";
            tryCompare(popup, "visible", false);
            verify(!menu.visible && control("currentExtendedFab").visible);
        }
    }
}
