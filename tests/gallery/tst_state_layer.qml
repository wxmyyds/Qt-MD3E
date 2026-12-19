import QtQuick
import QtTest
import MD3E.Theme
import QtMD3E.Gallery

Item {
    id: viewport
    width: 1280
    height: 960
    Gallery { id: gallery; anchors.fill: parent; currentId: "StateLayer" }

    TestCase {
        name: "GalleryStateLayer"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function cleanup() {
            Theme.reset();
        }

        function test_demo() {
            const page = control("componentPage");
            const host = control("stateHost-0");
            const feedback = control("stateLayer-0");
            const status = control("stateStatus-0");
            tryVerify(() => host.mapToItem(gallery, 0, 0).x > 220);
            tryVerify(() => control("state-disabled").width > 250);
            mouseMove(host, 45, 35);
            tryCompare(feedback, "activeState", "hovered");
            mousePress(host, 45, 35);
            compare(feedback.activeState, "pressed");
            mouseMove(host, 80, 35);
            mouseMove(host, 120, 35);
            tryCompare(feedback, "activeState", "dragged");
            compare(status.text, "拖动 · 16%");
            tryCompare(feedback.children[0], "opacity", 0.16);
            mouseRelease(host, 120, 35);
            mouseMove(gallery, 5, 5);
            tryCompare(feedback, "activeState", "none");
            control("stateHost-1").forceActiveFocus();
            keyClick(Qt.Key_Backtab, Qt.ShiftModifier);
            tryCompare(feedback, "activeState", "focused");
            keyPress(Qt.Key_Space);
            compare(feedback.activeState, "pressed");
            keyRelease(Qt.Key_Space);
            compare(feedback.activeState, "focused");
            for (const key of ["hovered", "focused", "pressed", "dragged"]) {
                mouseClick(control("state-" + key));
                compare(page.stateLayer[key], true);
                compare(feedback.activeState, key);
                compare(control("stateLayer-1").activeState, key);
            }
            mouseClick(control("state-disabled"));
            verify(!host.enabled && !feedback.active);
            compare(status.text, "禁用 · 0%");
            compare(feedback.children[0].opacity, 0);
            mouseClick(host);
            verify(!feedback.active);
            mouseClick(control("state-disabled"));
            compare(feedback.activeState, "dragged");
            control("state-dragged").click();
            compare(feedback.activeState, "pressed");
            gallery.currentId = "IconButton";
            gallery.currentId = "StateLayer";
            verify(control("state-pressed").checked);
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                compare(control("stateLayer-1").activeColor, Theme.colors.onPrimary);
                compare(control("stateLayer-2").activeColor, Theme.colors.onSurface);
            }
            viewport.width = 900;
            viewport.height = 560;
            tryCompare(page, "width", 332);
            const last = control("stateHost-2");
            tryVerify(() => last.mapToItem(page, 0, 0).y > host.mapToItem(page, 0, host.height).y);
            verify(last.mapToItem(page, last.width, 0).x <= page.width);
        }
    }
}
