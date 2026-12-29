import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: scene
    width: 500; height: 220
    color: Theme.colors.surface

    Component { id: stdFab; M.FloatingActionButton { id: f; x: 20; y: 20; property int clicks: 0; onClick: () => ++f.clicks; MaterialSymbol { objectName: "icon"; text: "add" } } }
    Component { id: medFab; M.MediumFloatingActionButton { x: 20; y: 20; onClick: () => {}; MaterialSymbol { objectName: "icon"; text: "add" } } }
    Component { id: lrgFab; M.LargeFloatingActionButton { x: 20; y: 20; onClick: () => {}; MaterialSymbol { objectName: "icon"; text: "add" } } }

    TestCase {
        name: "FloatingActionButton"
        when: windowShown

        function cleanup() {
            mouseMove(scene, scene.width - 2, scene.height - 2);
            Theme.reset();
        }

        function test_sizes() {
            for (const [fac, side, iconSz, rad] of [
                [stdFab, 56, 24, 16],
                [medFab, 80, 28, 20],
                [lrgFab, 96, 36, 28]
            ]) {
                const fab = createTemporaryObject(fac, scene);
                compare(fab.width, side);
                compare(fab.height, side);
                compare(fab.background.topLeftRadius, rad);
                compare(findChild(fab, "icon").iconSize, iconSz);
                fab.destroy();
            }
        }

        function test_colorsAndElevation_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_colorsAndElevation(data) {
            Theme.setThemeMode(data.tag);
            const fab = createTemporaryObject(stdFab, scene);
            compare(fab.containerColor, Theme.colors.primaryContainer);
            compare(fab.contentColor, Theme.colors.onPrimaryContainer);
            const shadow = findChild(fab, "fabShadow");
            tryCompare(shadow, "elevation", 6);
            mouseMove(fab, 28, 28);
            tryCompare(shadow, "elevation", 8);
            mouseClick(fab, 28, 28);
            compare(fab.clicks, 1);
        }
    }
}
