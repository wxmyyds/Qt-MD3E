import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: host
    width: 540; height: 220
    color: Theme.colors.surface

    Component {
        id: standardFactory
        M.IconButton {
            id: b
            x: 16; y: 16
            Accessible.name: "Favorite"
            property int clicks: 0
            onClick: () => ++b.clicks
            MaterialSymbol { objectName: "icon"; text: "favorite" }
        }
    }
    Component { id: filledFactory; M.FilledIconButton { x: 16; y: 16; onClick: () => {}; MaterialSymbol { text: "favorite" } } }
    Component { id: tonalFactory; M.FilledTonalIconButton { x: 16; y: 16; onClick: () => {}; MaterialSymbol { text: "favorite" } } }
    Component { id: outlinedFactory; M.OutlinedIconButton { x: 16; y: 16; onClick: () => {}; MaterialSymbol { text: "favorite" } } }
    Component {
        id: toggleFactory
        M.FilledIconToggleButton {
            id: tb
            x: 16; y: 16
            property bool stateVal: false
            checked: stateVal
            onCheckedChange: v => tb.stateVal = v
            MaterialSymbol { text: "favorite" }
        }
    }
    Component { id: stdToggleFactory; M.IconToggleButton { checked: false; onCheckedChange: () => {}; MaterialSymbol { text: "favorite" } } }
    Component { id: tonalToggleFactory; M.FilledTonalIconToggleButton { checked: false; onCheckedChange: () => {}; MaterialSymbol { text: "favorite" } } }
    Component { id: outToggleFactory; M.OutlinedIconToggleButton { checked: false; onCheckedChange: () => {}; MaterialSymbol { text: "favorite" } } }

    TestCase {
        name: "IconButton"
        when: windowShown

        function cleanup() { Theme.reset(); }

        function test_reassignDefaultIconColors() {
            const item = createTemporaryObject(stdToggleFactory, host);
            const saved = item.colors;
            item.shapes = M.IconButtonDefaults.toggleableShapes();
            verify(item.colors !== saved);
            item.colors = saved;
            wait(1);
            verify(!!item.colors && item.colors === saved);
        }

        function test_sizesAndWidthOptions_data() {
            return [
                { tag: "extraSmall", fn: "extraSmallContainerSize", h: 32, widths: [28, 32, 40], icon: 20 },
                { tag: "small", fn: "smallContainerSize", h: 40, widths: [32, 40, 52], icon: 24 },
                { tag: "medium", fn: "mediumContainerSize", h: 56, widths: [48, 56, 72], icon: 24 },
                { tag: "large", fn: "largeContainerSize", h: 96, widths: [64, 96, 128], icon: 32 },
                { tag: "extraLarge", fn: "extraLargeContainerSize", h: 136, widths: [104, 136, 184], icon: 40 }
            ];
        }

        function test_sizesAndWidthOptions(data) {
            const opts = [M.IconButtonDefaults.Narrow, M.IconButtonDefaults.Uniform, M.IconButtonDefaults.Wide];
            for (let i = 0; i < opts.length; ++i) {
                const sz = M.IconButtonDefaults[data.fn](opts[i]);
                compare(sz.width, data.widths[i]);
                compare(sz.height, data.h);
                const b = createTemporaryObject(standardFactory, host, {
                    containerSize: sz,
                    shapes: M.IconButtonDefaults.shapesFor(data.h)
                });
                compare(b.implicitWidth, Math.max(48, sz.width));
                compare(b.implicitHeight, Math.max(48, sz.height));
                compare(findChild(b, "icon").iconSize, data.icon);
                b.destroy();
            }
        }

        function test_variantsAndToggle_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_variantsAndToggle(data) {
            Theme.setThemeMode(data.tag);
            const std = createTemporaryObject(standardFactory, host);
            compare(std.colors.contentColor, Theme.colors.onSurfaceVariant);
            mouseClick(std);
            compare(std.clicks, 1);

            const fil = createTemporaryObject(filledFactory, host);
            compare(fil.colors.containerColor, Theme.colors.primary);
            compare(fil.colors.contentColor, Theme.colors.onPrimary);

            const ton = createTemporaryObject(tonalFactory, host);
            compare(ton.colors.containerColor, Theme.colors.secondaryContainer);

            const out = createTemporaryObject(outlinedFactory, host);
            compare(out.colors.contentColor, Theme.colors.onSurfaceVariant);

            const tb = createTemporaryObject(toggleFactory, host, { shapes: M.IconButtonDefaults.toggleableShapes() });
            verify(!tb.checked);
            mouseClick(tb);
            verify(tb.checked);

            verify(!!createTemporaryObject(stdToggleFactory, host));
            verify(!!createTemporaryObject(tonalToggleFactory, host));
            verify(!!createTemporaryObject(outToggleFactory, host));
        }
    }
}
