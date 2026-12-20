import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    width: 1000
    height: 700

    Gallery {
        id: gallery
        anchors.fill: parent
        currentId: "ExtendedFloatingActionButton"
    }

    TestCase {
        name: "GalleryExtendedFloatingActionButton"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function test_preview() {
            const fab = control("currentExtendedFab");
            const toggle = control("extendedFab-expand");
            verify(fab.visible && fab.hasIcon && fab.effectiveExpanded);
            mouseClick(toggle);
            tryCompare(fab, "width", 80);
            control("fab-size-small").click();
            compare(fab.width, 56);
            control("extendedFab-withIcon").click();
            verify(!fab.hasIcon && !toggle.enabled && fab.effectiveExpanded);
            control("extendedFab-withIcon").click();
            verify(fab.hasIcon && toggle.enabled);
            mouseClick(toggle);
            control("fab-size-large").click();
            control("fab-variant-tertiary").click();
            control("extendedFab-rtl").click();
            verify(fab.mirrored);
            compare(fab.variant, "tertiary");
            tryVerify(() => fab.width > 96 && fab.height === 96);
            control("fab-enablePreview").click();
            verify(!fab.enabled);
            gallery.currentId = "FloatingActionButton";
            const standard = control("currentFloatingActionButton");
            verify(!fab.visible && standard.enabled);
            compare(standard.size, "medium");
            compare(standard.variant, "primaryContainer");
            gallery.currentId = "ExtendedFloatingActionButton";
            compare(fab.size, "large");
            verify(fab.visible && !fab.enabled);
        }
    }
}
