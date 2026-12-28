import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "Badge" }

    TestCase {
        name: "GalleryBadge"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function test_notifications() {
            const b = control("currentBadge"), host = control("badgeHost"), shown = control("badgeShown");
            tryVerify(() => b.visible && shown.width > 250);
            compare(control("currentBadgeText").text, "12");
            compare(b.parent.x, M.IconButtonDefaults.mediumIconSize - 12);
            mouseClick(host);
            tryCompare(b, "visible", false);
            verify(!shown.checked);
            compare(host.Accessible.description, "");
            shown.click();
            tryCompare(b, "visible", true);
            mouseClick(control("badge-1200"));
            compare(control("currentBadgeText").text, "999+");
            verify(host.Accessible.description.includes("1200"));
            compare(host.Accessible.name, "通知");
            verify(b.Accessible.ignored);
            control("badgeMirror").click();
            compare(b.parent.x + b.width, 12);
            mouseClick(control("badge-0"));
            verify(!b.visible && !shown.enabled);
            mouseClick(control("badge-圆点"));
            verify(b.visible && shown.enabled);
            compare(b.width, 6);
            compare(b.parent.x, 0);
            compare(host.Accessible.description, "有新通知");
            scene.width = 900;
            scene.height = 560;
            const page = control("componentPage");
            tryCompare(page, "width", 332);
            const status = control("badge-NEW");
            tryVerify(() => status.mapToItem(page, status.width, 0).x <= page.width);
            mouseClick(status);
            compare(control("currentBadgeText").text, "NEW");
            gallery.currentId = "Button";
            verify(!b.visible);
            gallery.currentId = "Badge";
            verify(b.visible && b.LayoutMirroring.enabled);
        }
    }
}
