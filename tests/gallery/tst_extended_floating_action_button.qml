import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "ExtendedFloatingActionButton" }

    TestCase {
        name: "GalleryExtendedFloatingActionButton"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function test_preview() {
            for (const [key, h] of [["baseline", 56], ["small", 56], ["medium", 80], ["large", 96]]) {
                control("fab-size-" + key).click();
                const fab = control("currentExtendedFab");
                compare(fab.height, h);
                tryVerify(() => fab.width > h);
                control("extendedFab-expand").click();
                tryCompare(fab, "width", h);
                control("extendedFab-withIcon").click();
                tryVerify(() => fab.width > h && !control("extendedFab-expand").enabled);
                control("extendedFab-withIcon").click();
                control("extendedFab-expand").click();
            }
            const fab = control("currentExtendedFab");
            control("fab-variant-tertiary").click();
            control("extendedFab-rtl").click();
            compare(fab.containerColor, Theme.colors.tertiary);
            verify(fab.LayoutMirroring.enabled);
            mouseClick(fab);
            compare(control("ExtendedFloatingActionButtonExample").clicks, 1);
            control("fab-enablePreview").click();
            verify(!fab.enabled);
            gallery.currentId = "FloatingActionButton";
            verify(!fab.visible && control("currentFloatingActionButton").enabled);
        }
    }
}
