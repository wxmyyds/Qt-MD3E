import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "ButtonGroup" }

    TestCase {
        name: "GalleryButtonGroup"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function test_bothLayouts() {
            const standard = control("standardButtonGroup"), connected = control("connectedButtonGroup");
            const a = control("standard-group-0"), b = control("standard-group-1");
            const c = control("connected-group-0"), d = control("connected-group-1");
            tryVerify(() => b.x > a.x && d.x > c.x);
            compare(d.x - c.width, M.ButtonGroupDefaults.connectedSpaceBetween);
            mouseMove(a, 12, 12);
            tryCompare(a, "hovered", true);
            verify(!findChild(a, "toggleButtonShadow").visible);
            mouseClick(a);
            mouseClick(b);
            verify(a.checked && b.checked && c.checked && !d.checked);
            mouseClick(d);
            verify(!c.checked && d.checked);
            control("group-selectionRequired").click();
            mouseClick(d);
            verify(d.checked);
            control("group-selection-single").click();
            verify(a.checked && !b.checked);
            control("group-selection-multiple").click();
            mouseClick(c);
            verify(c.checked && d.checked);
            control("group-selection-default").click();
            verify(!c.checked && d.checked);
            scene.width = 900;
            control("group-size-extraLarge").click();
            control("group-shape-square").click();
            const top = control("standardGroupViewport"), bottom = control("connectedGroupViewport");
            tryVerify(() => top.contentWidth > top.width && bottom.contentWidth > bottom.width);
            compare(a.buttonSize, 136);
            compare(a.shapes.shape, 28);
            const last = control("standard-group-2");
            last.forceActiveFocus(Qt.TabFocusReason);
            tryVerify(() => last.mapToItem(top, last.width, 0).x < top.width);
            compare(bottom.contentX, 0);
            control("group-mirrored").click();
            tryVerify(() => a.x > b.x && c.x > d.x);
            control("group-enabled").click();
            verify(!standard.enabled && !connected.enabled && !a.enabled && !c.enabled);
        }
    }
}
