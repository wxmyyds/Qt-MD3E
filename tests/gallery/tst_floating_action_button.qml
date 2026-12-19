import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Theme

Item {
    width: 1200
    height: 760

    Gallery {
        id: gallery
        anchors.fill: parent
        currentId: "FloatingActionButton"
    }

    TestCase {
        name: "GalleryFloatingActionButton"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function test_galleryExamplesAndProperties() {
            const fab = control("currentFloatingActionButton");
            compare(fab.size, "medium");
            compare(fab.variant, "primaryContainer");
            verify(control("fabSizeReference") !== null);
            const variants = ["primaryContainer", "secondaryContainer", "tertiaryContainer",
                              "primary", "secondary", "tertiary"];
            for (const variant of variants) {
                const sample = control("fab-variant-" + variant);
                sample.click();
                compare(fab.variant, variant);
                tryCompare(fab, "containerColor", Theme.colors[variant]);
            }
            control("fab-size-large").click();
            compare(fab.size, "large");
            compare(fab.width, 96);
            control("fab-enablePreview").click();
            verify(!fab.enabled);
            control("fab-enablePreview").click();
            verify(fab.enabled);
            fab.forceActiveFocus(Qt.TabFocusReason);
            verify(fab.visualFocus);
            keyClick(Qt.Key_Space);
            compare(fab.fabElevation, 6);
        }
    }
}
