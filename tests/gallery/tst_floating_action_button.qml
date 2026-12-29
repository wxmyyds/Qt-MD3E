import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "FloatingActionButton" }

    TestCase {
        name: "GalleryFloatingActionButton"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function test_preview() {
            for (const [key, side, type] of [["medium", 80, M.MediumFloatingActionButton],
                    ["fab", 56, M.FloatingActionButton], ["large", 96, M.LargeFloatingActionButton]]) {
                control("fab-size-" + key).click();
                const fab = control("currentFloatingActionButton");
                verify(fab instanceof type);
                compare(fab.width, side);
                compare(fab.height, side);
            }
            const button = control("currentFloatingActionButton");
            for (const role of ["primaryContainer", "secondaryContainer", "tertiaryContainer", "primary", "secondary", "tertiary"]) {
                control("fab-variant-" + role).click();
                compare(button.containerColor, Theme.colors[role]);
                compare(button.contentColor, Appearance.contentColorFor(Theme.colors[role]));
            }
            control("fab-enablePreview").click();
            verify(!button.enabled);
            control("fab-enablePreview").click();
            button.forceActiveFocus(Qt.TabFocusReason);
            verify(button.visualFocus);
            keyClick(Qt.Key_Space);
            compare(control("FloatingActionButtonExample").clicks, 1);
            tryCompare(findChild(button, "fabShadow"), "elevation", 6);
        }
    }
}
