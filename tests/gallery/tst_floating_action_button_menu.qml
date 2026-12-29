import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "FloatingActionButtonMenu" }

    TestCase {
        name: "GalleryFloatingActionButtonMenu"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function test_preview() {
            const menu = control("currentFabMenu");
            const trigger = control("fabMenuToggle");
            control("fabMenu-count-6").click();
            control("fabMenu-disableSecond").click();
            control("fabMenu-rtl").click();
            control("fab-size-large").click();
            control("fab-variant-tertiary").click();
            tryCompare(trigger, "implicitWidth", 96);
            tryCompare(menu, "x", 0);
            mouseClick(trigger);
            tryVerify(() => menu.expanded && trigger.checked);
            tryCompare(trigger, "checkedProgress", 1);
            verify(!control("fabMenuAction1").enabled);
            verify(control("fabMenuAction5").visible);
            const action = control("fabMenuAction2");
            compare(action.containerColor, Theme.colors.tertiary);
            mouseMove(action, 20, 20);
            tryCompare(findChild(action, "fabMenuItemButton"), "hovered", true);
            mouseClick(action);
            tryVerify(() => !menu.expanded);
            compare(control("fabMenuStatus").text, "新建 · 演示文稿");
            control("fabMenu-count-2").click();
            tryCompare(trigger, "checkedProgress", 0);
            mouseClick(trigger);
            tryVerify(() => menu.expanded);
            gallery.currentId = "ExtendedFloatingActionButton";
            verify(!menu.expanded && !menu.visible && control("currentExtendedFab").visible);
        }
    }
}
