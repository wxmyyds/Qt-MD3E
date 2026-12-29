import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "SplitButton" }

    TestCase {
        name: "GallerySplitButton"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function test_preview() {
            const split = control("currentSplitButton"), status = control("splitStatus");
            const menu = control("splitMenu");
            const popup = findChild(menu, "dropdownMenuExpressivePopup");
            mouseClick(control("splitLeading"));
            compare(status.text, "主操作 · 发送 × 1");
            mouseClick(control("splitTrailing"));
            tryVerify(() => menu.expanded && control("splitTrailing").checked);
            tryCompare(popup, "opened", true);
            mouseClick(control("splitMenuRow1"));
            tryCompare(popup, "visible", false);
            compare(status.text, "菜单 · 保存草稿");
            const both = split.implicitWidth;
            for (const content of ["text", "icon"]) {
                control("split-content-" + content).click();
                tryVerify(() => split.implicitWidth < both);
            }
            control("split-variant-outlined").click();
            verify(!!control("splitLeading").border);
            control("split-rtl").click();
            tryVerify(() => control("splitLeadingSlot").x > control("splitTrailingSlot").x);
            control("split-menuVariant-vibrant").click();
            for (const mode of ["single", "multiple"]) {
                control("split-selectionMode-" + mode).click();
                compare(menu.mode, mode);
                mouseClick(control("splitTrailing"));
                tryCompare(popup, "opened", true);
                compare(control("splitMenuGroup0").containerColor, Theme.colors.tertiaryContainer);
                compare(control("splitMenuRow0") instanceof M.CheckableDropdownMenuItem, mode === "multiple");
                const choice = control("splitMenuRow1");
                mouseClick(choice);
                if (mode === "multiple") {
                    verify(menu.expanded && choice.checked);
                    compare(status.text, "菜单 · 发送副本给自己");
                    keyClick(Qt.Key_Escape);
                } else {
                    verify(!menu.expanded && choice.selected);
                    compare(status.text, "菜单 · 明早发送");
                }
                tryCompare(popup, "visible", false);
            }
            control("split-content-both").click();
            control("split-size-extraLarge").click();
            scene.width = 860;
            const view = control("splitViewport");
            tryVerify(() => view.contentWidth > view.width);
            compare(control("splitTrailing").minContainerHeight, 136);
            control("split-enabled").click();
            verify(!split.enabled);
            control("split-enabled").click();
            control("splitTrailing").forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            tryVerify(() => menu.expanded);
            gallery.currentId = "Button";
            tryVerify(() => !menu.expanded);
        }
    }
}
