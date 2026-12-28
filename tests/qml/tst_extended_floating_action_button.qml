import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: scene
    width: 580; height: 240
    color: Theme.colors.surface

    Component {
        id: baseExt
        M.ExtendedFloatingActionButton {
            x: 24; y: 24
            onClick: () => {}
            icon: MaterialSymbol { objectName: "icon"; text: "add" }
            text: Text { objectName: "label"; text: "New doc" }
        }
    }
    Component {
        id: smallExt
        M.SmallExtendedFloatingActionButton {
            x: 24; y: 24
            onClick: () => {}
            icon: MaterialSymbol { objectName: "icon"; text: "add" }
            text: Text { objectName: "label"; text: "New doc" }
        }
    }
    Component {
        id: medExt
        M.MediumExtendedFloatingActionButton {
            x: 24; y: 24
            onClick: () => {}
            icon: MaterialSymbol { objectName: "icon"; text: "add" }
            text: Text { objectName: "label"; text: "New doc" }
        }
    }
    Component {
        id: lrgExt
        M.LargeExtendedFloatingActionButton {
            x: 24; y: 24
            onClick: () => {}
            icon: MaterialSymbol { objectName: "icon"; text: "add" }
            text: Text { objectName: "label"; text: "New doc" }
        }
    }

    TestCase {
        name: "ExtendedFloatingActionButton"
        when: windowShown

        function cleanup() { Theme.reset(); }

        function test_sizesAndCollapse() {
            for (const [fac, h, iconSz, rad] of [
                [baseExt, 56, 24, 16],
                [smallExt, 56, 24, 16],
                [medExt, 80, 28, 20],
                [lrgExt, 96, 36, 28]
            ]) {
                const fab = createTemporaryObject(fac, scene);
                wait(10);
                compare(fab.height, h);
                verify(fab.width > h);
                compare(findChild(fab, "icon").iconSize, iconSz);
                fab.expanded = false;
                tryCompare(fab, "width", h);
                fab.expanded = true;
                tryVerify(() => fab.width > h);
                fab.destroy();
            }
        }
    }
}
