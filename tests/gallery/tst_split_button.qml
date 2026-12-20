import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    width: 1100
    height: 760
    Gallery { id: gallery; width: parent.width; height: parent.height; currentId: "SplitButton" }
    TestCase {
        name: "GallerySplitButton"
        when: windowShown
        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }
        function test_preview() {
            const split = control("currentSplitButton");
            verify(gallery.pages.some(page => page.id === "SplitButton"));
            tryVerify(() => split.visible && control("splitViewport").width > split.width);
            const status = control("splitStatus");
            mouseClick(control("splitLeading"));
            compare(status.text, "主操作 · 发送 × 1");
            mouseClick(control("splitTrailing"));
            tryCompare(control("splitMenu"), "opened", true);
            mouseClick(findChild(gallery.Window.window.contentItem, "menuItem-1"));
            tryCompare(split, "expanded", false);
            compare(status.text, "菜单 · 保存草稿");
            control("split-content-text").click();
            compare(split.iconName, "");
            control("split-content-icon").click();
            verify(split.iconOnly);
            control("split-variant-outlined").click();
            compare(split.variant, "outlined");
            control("split-rtl").click();
            verify(split.rtl);
            control("split-menuVariant-vibrant").click();
            compare(split.menuVariant, "vibrant");
            control("split-selectionMode-single").click();
            compare(split.selectedPaths, [[0]]);
            control("split-selectionMode-multiple").click();
            mouseClick(control("splitTrailing"));
            tryCompare(control("splitMenu"), "opened", true);
            mouseClick(findChild(gallery.Window.window.contentItem, "menuItem-0"));
            compare(split.selectedPaths, [[0]]);
            verify(split.expanded);
            keyClick(Qt.Key_Escape);
            tryCompare(split, "expanded", false);
            control("split-content-both").click();
            control("split-size-extraLarge").click();
            compare(split.height, 136);
            const view = control("splitViewport");
            gallery.width = split.width + 276;
            tryVerify(() => view.width < split.width);
            const main = control("splitLeading");
            main.forceActiveFocus(Qt.TabFocusReason);
            tryVerify(() => Math.abs(main.mapToItem(view, main.width / 2, 0).x - view.width / 2) < 1);
            gallery.inspectorOpen = false;
            tryVerify(() => view.width > split.width);
            tryCompare(view, "contentX", 0);
            gallery.width = 1100;
            gallery.inspectorOpen = true;
            tryVerify(() => control("split-enabled").enabled);
            control("split-enabled").click();
            verify(!split.enabled);
            control("split-enabled").click();
            split.open();
            tryCompare(control("splitMenu"), "opened", true);
            gallery.currentId = "Button";
            tryCompare(split, "expanded", false);
        }
    }
}
