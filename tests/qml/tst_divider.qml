import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M

Rectangle {
    id: scene
    width: 160; height: 100
    color: Theme.colors.surface
    LayoutMirroring.childrenInherit: true
    MouseArea {
        id: target
        anchors.fill: parent
        property int clicks: 0
        onClicked: clicks++
    }
    Component {
        id: factory
        M.Divider { x: 10; y: 10 }
    }
    TestCase {
        name: "Divider"
        when: windowShown
        property var divider
        function init() {
            divider = createTemporaryObject(factory, scene);
            verify(!!divider);
        }
        function cleanup() {
            scene.LayoutMirroring.enabled = false;
            Theme.reset();
        }
        function test_defaults() {
            compare(divider.orientation, Qt.Horizontal);
            compare(divider.thickness, 1); compare(divider.height, 1);
            compare(divider.startInset, 0); compare(divider.endInset, 0);
            compare(Appearance.divider.inset, 16);
            compare(Appearance.divider.margin, 8);
            compare(Appearance.divider.supportingTextGap, 4);
            verify(divider.Accessible.ignored && !divider.activeFocusOnTab);
            divider.orientation = Qt.Vertical;
            compare(divider.width, 1); compare(divider.implicitHeight, 0);
            divider.thickness = 3; compare(divider.width, 3);
        }
        function test_theme_data() { return [{tag: "light"}, {tag: "dark"}]; }
        function test_theme(data) {
            Theme.setThemeMode(data.tag);
            divider.width = 120;
            compare(divider.color, Theme.colors.outlineVariant);
            const line = divider.children[0];
            compare(line.color, divider.color); compare(line.width, 120);
            divider.color = Theme.colors.primary;
            compare(line.color, Theme.colors.primary);
            divider.thickness = 4;
            const hits = target.clicks;
            mouseClick(divider, 30, 2);
            compare(target.clicks, hits + 1);
            verify(!divider.activeFocus);
        }
        function test_horizontal() {
            divider.width = 120; divider.startInset = 16;
            const line = divider.children[0];
            compare(line.x, 16); compare(line.width, 104);
            scene.LayoutMirroring.enabled = true;
            compare(line.x, 0); compare(line.width, 104);
            divider.endInset = 16;
            compare(line.x, 16); compare(line.width, 88);
            divider.endInset = 8;
            divider.LayoutMirroring.enabled = false;
            compare(line.x, 16); compare(line.width, 96);
            divider.LayoutMirroring.enabled = true;
            compare(line.x, 8); compare(line.width, 96);
        }
        function test_pixels() {
            divider.width = 120; divider.startInset = 16; divider.color = "#ff0000";
            function red(x, y) {
                const shot = grabImage(scene);
                return shot.red(x, y) === 255 && shot.green(x, y) === 0;
            }
            tryVerify(() => red(26, 10));
            verify(!red(25, 10) && !red(26, 11) && red(129, 10));
            scene.LayoutMirroring.enabled = true;
            tryVerify(() => red(10, 10));
            verify(red(113, 10) && !red(114, 10));
            divider.orientation = Qt.Vertical; divider.width = 1; divider.height = 80;
            tryVerify(() => red(10, 26));
            verify(!red(10, 25) && !red(11, 26) && red(10, 89));
        }
        function test_vertical() {
            divider.orientation = Qt.Vertical; divider.height = 80;
            divider.startInset = 16; divider.endInset = 8;
            const line = divider.children[0];
            compare(line.width, 1); compare(line.y, 16); compare(line.height, 56);
            scene.LayoutMirroring.enabled = true;
            compare(line.y, 16); compare(line.height, 56);
            divider.width = 6; divider.thickness = 2;
            compare(line.x, 2); compare(line.width, 2);
        }
        function test_bounds() {
            const line = divider.children[0];
            divider.width = 32; divider.startInset = 16; divider.endInset = 16;
            verify(!line.visible); compare(line.width, 0);
            divider.width = 12; verify(!line.visible); compare(line.width, 0);
            divider.width = 33; verify(line.visible); compare(line.width, 1);
            divider.startInset = -10; compare(line.x, 0); compare(line.width, 17);
            divider.thickness = 0; verify(!line.visible);
            divider.thickness = -1; compare(divider.implicitHeight, 0);
            divider.thickness = 4; divider.height = 2; compare(line.height, 2);
            divider.orientation = 0; verify(!line.visible);
        }
    }
}
