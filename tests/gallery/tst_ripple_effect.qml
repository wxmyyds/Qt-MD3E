import QtQuick
import QtTest
import MD3E.Theme
import QtMD3E.Gallery

Item {
    id: viewport
    width: 1280
    height: 960
    Gallery { id: gallery; anchors.fill: parent; currentId: "RippleEffect" }

    TestCase {
        name: "GalleryRippleEffect"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function cleanup() {
            Theme.reset();
        }

        function test_preview() {
            const host = control("rippleHost");
            const demo = control("rippleDemo");
            const page = control("componentPage");
            const status = control("rippleStatus");
            tryVerify(() => host.width > 650 && control("ripple-enabled").width > 250);
            compare(status.text, "等待按下");
            mousePress(host, 120, 60);
            verify(demo.active);
            compare(demo.centerX, 120);
            compare(demo.centerY, 60);
            tryCompare(demo, "progress", 1);
            verify(status.text.indexOf("100%") >= 0);
            mouseRelease(host, 120, 60);
            tryCompare(demo, "active", false);
            mouseClick(control("ripple-slow"));
            mouseClick(control("ripple-round"));
            compare(page.ripple.slow, true);
            compare(demo.expandDuration, 900);
            compare(demo.shapeRadius, host.height / 2);
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                compare(demo.color, Theme.colors.onPrimaryContainer);
            }
            host.forceActiveFocus(Qt.TabFocusReason);
            for (const key of [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter]) {
                keyClick(key);
                verify(demo.active);
                fuzzyCompare(demo.centerX, host.width / 2, 1);
                fuzzyCompare(demo.centerY, host.height / 2, 1);
            }
            mouseClick(control("ripple-enabled"));
            verify(!host.enabled && !demo.active);
            mouseClick(host);
            compare(status.text, "已禁用");
            mouseClick(control("ripple-slow"));
            compare(demo.expandDuration, 225);
            mouseClick(control("ripple-enabled"));
            verify(host.enabled);
            gallery.currentId = "Button";
            gallery.currentId = "RippleEffect";
            verify(control("ripple-round").checked);
            viewport.width = 900;
            viewport.height = 560;
            tryCompare(page, "width", 332);
            tryCompare(host, "width", page.availableWidth);
            const touch = touchEvent(host);
            touch.press(0, host, 50, 60).commit();
            tryVerify(() => demo.active);
            tryCompare(demo, "progress", 1);
            compare(demo.currentRadius, Math.hypot(host.width, host.height) / 2 + 10);
            touch.release(0, host, 50, 60).commit();
            tryCompare(demo, "active", false);
        }
    }
}
