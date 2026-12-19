import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    id: viewport
    width: 1280
    height: 940
    Gallery { id: gallery; anchors.fill: parent; currentId: "Badge" }

    TestCase {
        name: "GalleryBadge"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function test_notifications() {
            const b = control("currentBadge");
            const host = control("badgeHost");
            const shown = control("badgeShown");
            tryVerify(() => b.visible && shown.width > 250);
            compare(b.displayText, "12");
            compare(b.target.width, host.effectiveIconSize);
            compare(b.x, b.target.width - 12);
            mouseClick(b, 5, 8);
            tryCompare(b, "visible", false);
            verify(!shown.checked);
            compare(host.Accessible.description, "");
            mouseClick(shown);
            tryCompare(b, "scale", 1);
            mouseClick(control("badge-1200"));
            compare(b.displayText, "999+");
            verify(host.Accessible.description.includes("1200"));
            host.forceActiveFocus(Qt.TabFocusReason);
            const tip = findChild(host, "iconButtonTooltip");
            tryCompare(tip, "visible", true, 1200);
            compare(tip.text, "通知");
            compare(host.Accessible.name, tip.text);
            verify(b.Accessible.ignored);
            mouseClick(control("badgeMirror"));
            compare(b.x + b.width, 12);
            mouseClick(control("badge-0"));
            verify(!b.active && !shown.enabled);
            mouseClick(control("badge-圆点"));
            verify(b.active && shown.enabled);
            compare(b.width, 6);
            compare(b.x, 0);
            compare(host.Accessible.description, "有新通知");
            viewport.width = 900;
            viewport.height = 560;
            const page = control("componentPage");
            tryCompare(page, "width", 332);
            const status = control("badge-NEW");
            tryVerify(() => status.mapToItem(page, status.width, 0).x <= page.width);
            mouseClick(status);
            compare(b.displayText, "NEW");
            gallery.currentId = "Button";
            verify(!b.visible);
            gallery.currentId = "Badge";
            verify(b.visible && b.mirrored);
        }
    }
}
