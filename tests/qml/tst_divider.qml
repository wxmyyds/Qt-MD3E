import QtQuick
import QtTest
import "../support"
import MD3E.Theme
import MD3E.Components as M

Rectangle {
    id: scene
    width: 160; height: 100
    color: Theme.colors.surface
    MouseArea {
        id: target
        anchors.fill: parent
        property int clicks: 0
        onClicked: clicks++
    }
    Component {
        id: hFactory
        M.HorizontalDivider { x: 10; y: 10; width: 120 }
    }
    Component {
        id: vFactory
        M.VerticalDivider { x: 10; y: 10; height: 80 }
    }
    WindowCapture { id: capture }

    TestCase {
        name: "Divider"
        when: windowShown
        function cleanup() { Theme.reset(); }
        function test_defaults() {
            compare(M.DividerDefaults.thickness, 1);
            compare(M.DividerDefaults.color, Theme.colors.outlineVariant);
            const h = createTemporaryObject(hFactory, scene);
            compare(h.thickness, 1);
            compare(h.height, 1);
            compare(h.color, Theme.colors.outlineVariant);
            verify(h.Accessible.ignored && !h.activeFocusOnTab);
            const v = createTemporaryObject(vFactory, scene);
            compare(v.thickness, 1);
            compare(v.width, 1);
            compare(v.color, Theme.colors.outlineVariant);
            v.thickness = 3;
            compare(v.width, 3);
        }
        function test_theme_data() { return [{tag: "light"}, {tag: "dark"}]; }
        function test_theme(data) {
            Theme.setThemeMode(data.tag);
            const h = createTemporaryObject(hFactory, scene);
            compare(h.color, Theme.colors.outlineVariant);
            const line = h.children[0];
            compare(line.color, h.color);
            compare(line.width, 120);
            h.color = Theme.colors.primary;
            compare(line.color, Theme.colors.primary);
            h.thickness = 4;
            const hits = target.clicks;
            mouseClick(h, 30, 2);
            compare(target.clicks, hits + 1);
            verify(!h.activeFocus);
        }
        function test_pixels() {
            const h = createTemporaryObject(hFactory, scene, { x: 26, y: 10, width: 104, color: "#ff0000" });
            function red(x, y) {
                const shot = grabImage(capture);
                const p = capture.point(shot, scene, x, y);
                return shot.red(p.x, p.y) === 255 && shot.green(p.x, p.y) === 0;
            }
            tryVerify(() => red(26, 10));
            verify(!red(25, 10) && !red(26, 11) && red(129, 10));
            h.destroy();
            const v = createTemporaryObject(vFactory, scene, { x: 10, y: 26, height: 64, color: "#ff0000" });
            tryVerify(() => red(10, 26));
            verify(!red(10, 25) && !red(11, 26) && red(10, 89));
        }
        function test_bounds() {
            const h = createTemporaryObject(hFactory, scene);
            const line = h.children[0];
            h.width = 0; verify(!line.visible); compare(line.width, 0);
            h.width = 33; verify(line.visible); compare(line.width, 33);
            h.thickness = 0; verify(!line.visible);
            h.thickness = -1; compare(h.implicitHeight, 0);
            h.thickness = 4; h.height = 4; compare(line.height, 4);
        }
    }
}
