import QtQuick
import QtTest
import "../support"
import MD3E.Components as M
import MD3E.Color
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: host
    width: 720; height: 280
    color: Theme.colors.surface

    Component {
        id: filledFactory
        M.Button {
            id: btn
            x: 16; y: 16
            property int clicks: 0
            onClick: () => ++btn.clicks
            MaterialSymbol { objectName: "icon"; text: "add" }
            Text { objectName: "label"; text: "Favorite" }
        }
    }
    Component {
        id: asymmetricFactory
        M.Button {
            x: 24; y: 24; width: 144
            onClick: () => {}
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            shape: ({ topStart: 0, topEnd: 18, bottomStart: 16, bottomEnd: 0 })
        }
    }
    Component {
        id: sourceFactory
        QtObject {
            property bool original: false
            property bool hovered: original
            property bool pressed: original
            property bool focused: original
        }
    }
    Component {
        id: elevatedFactory
        M.ElevatedButton { x: 16; y: 16; onClick: () => {}; Text { text: "Elevated" } }
    }
    Component {
        id: tonalFactory
        M.FilledTonalButton { x: 16; y: 16; onClick: () => {}; Text { text: "Tonal" } }
    }
    Component {
        id: outlinedFactory
        M.OutlinedButton { x: 16; y: 16; onClick: () => {}; Text { text: "Outlined" } }
    }
    Component {
        id: textFactory
        M.TextButton { x: 16; y: 16; onClick: () => {}; Text { text: "Text" } }
    }
    Component {
        id: toggleFactory
        M.ToggleButton {
            id: tb
            x: 16; y: 16
            property bool stateVal: false
            property int changes: 0
            checked: stateVal
            onCheckedChange: v => { ++tb.changes; tb.stateVal = v; }
            Text { objectName: "label"; text: "Toggle" }
        }
    }
    Component {
        id: tonalToggleFactory
        M.FilledTonalToggleButton { x: 16; y: 16; checked: false; onCheckedChange: () => {}; Text { text: "TonalToggle" } }
    }
    Component {
        id: outlinedToggleFactory
        M.OutlinedToggleButton { x: 16; y: 16; checked: false; onCheckedChange: () => {}; Text { text: "OutToggle" } }
    }
    Component {
        id: elevatedToggleFactory
        M.ElevatedToggleButton { x: 16; y: 16; checked: false; onCheckedChange: () => {}; Text { text: "ElevToggle" } }
    }

    Component {
        id: dynamicFactory
        M.ToggleButton {
            id: dynamicButton
            x: 24; y: 24
            checked: false
            onCheckedChange: next => { dynamicButton.checked = next; }
            property bool alternate: false
            property int delegates: 0
            icon: alternate ? secondIcon : firstIcon
            Text { objectName: "persistentText"; text: "Label" }
            Repeater {
                model: dynamicButton.delegates
                delegate: Text { text: "Item" }
            }
        }
    }
    Component {
        id: fontFactory
        M.Button {
            id: custom
            onClick: () => {}
            property string family: Fonts.defaultMono
            property int pixels: 23
            Text { objectName: "automatic"; text: "A" }
            Text { objectName: "explicit"; text: "B"; font.family: custom.family; font.pixelSize: custom.pixels; font.weight: 700 }
            Text { objectName: "sizeOnly"; text: "C"; font.pixelSize: 27 }
        }
    }
    Component { id: firstIcon; MaterialSymbol { objectName: "firstIcon"; text: "add" } }
    Component { id: secondIcon; MaterialSymbol { objectName: "secondIcon"; text: "close" } }

    WindowCapture { id: capture }

    TestCase {
        name: "Button"
        when: windowShown

        function cleanup() {
            mouseMove(host, host.width - 2, host.height - 2);
            Theme.reset();
        }

        Component { id: liveShape; QtObject { property real radius: 7 } }

        function test_destroyedStateShape() {
            const button = createTemporaryObject(filledFactory, host, { shapes: M.ButtonDefaults.shapesFor(40) });
            const spec = liveShape.createObject(host);
            button.shapes.pressedShape = spec;
            let changes = 0;
            button.shapes.pressedShapeChanged.connect(() => ++changes);
            spec.destroy();
            tryVerify(() => changes === 1);
            compare(button.shapes.pressedShape, null);
            button.shapes.pressedShape = 6;
            mousePress(button);
            tryCompare(button.background, "radius", 6);
            mouseRelease(button);
        }

        function test_fontOverrides() {
            const b = createTemporaryObject(fontFactory, host);
            const automatic = findChild(b, "automatic"), explicit = findChild(b, "explicit"), sizeOnly = findChild(b, "sizeOnly");
            try {
                compare(automatic.font.pixelSize, Typography.labelLarge.pixelSize);
                compare(explicit.font.family, b.family);
                compare(explicit.font.pixelSize, 23);
                compare(explicit.font.weight, 700);
                compare(sizeOnly.font.pixelSize, 27);
                Fonts.ui = "Host-selected family";
                compare(automatic.font.family, Fonts.ui);
                compare(explicit.font.family, b.family);
                compare(sizeOnly.font.family, Fonts.ui);
                compare(sizeOnly.font.weight, Typography.labelLarge.weight);
                b.family = "New explicit family";
                b.pixels = 21;
                Theme.setDark(!Theme.dark);
                compare(explicit.font.family, b.family);
                compare(explicit.font.pixelSize, 21);
                compare(explicit.font.weight, 700);
                compare(sizeOnly.font.pixelSize, 27);
            } finally {
                Fonts.ui = undefined;
            }
        }

        function test_sizes_data() {
            return [
                { tag: "extraSmall", h: 32, pad: 12, icon: 20, gap: 4, font: 14, square: 12, pressed: 8 },
                { tag: "small", h: 40, pad: 16, icon: 20, gap: 8, font: 14, square: 12, pressed: 8 },
                { tag: "medium", h: 56, pad: 24, icon: 24, gap: 8, font: 16, square: 16, pressed: 12 },
                { tag: "large", h: 96, pad: 48, icon: 32, gap: 12, font: 24, square: 28, pressed: 16 },
                { tag: "extraLarge", h: 136, pad: 64, icon: 40, gap: 16, font: 32, square: 28, pressed: 16 }
            ];
        }

        function test_sizes(data) {
            const b = createTemporaryObject(filledFactory, host, {
                minContainerHeight: data.h,
                shapes: M.ButtonDefaults.shapesFor(data.h),
                contentPadding: M.ButtonDefaults.contentPaddingFor(data.h)
            });
            verify(b);
            wait(0);
            compare(b.implicitHeight, Math.max(48, data.h));
            compare(b.background.height, data.h);
            compare(findChild(b, "icon").iconSize, data.icon);
            compare(findChild(b, "label").font.pixelSize, data.font);
            compare(b.background.topLeftRadius, data.h / 2);

            mousePress(b);
            tryCompare(b.background, "topLeftRadius", data.pressed);
            mouseRelease(b);
            tryCompare(b.background, "topLeftRadius", data.h / 2);
        }

        function test_variantsAndColors_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_variantsAndColors(data) {
            Theme.setThemeMode(data.tag);
            const filled = createTemporaryObject(filledFactory, host);
            compare(filled.colors.containerColor, Theme.colors.primary);
            compare(filled.colors.contentColor, Theme.colors.onPrimary);

            const tonal = createTemporaryObject(tonalFactory, host);
            compare(tonal.colors.containerColor, Theme.colors.secondaryContainer);
            compare(tonal.colors.contentColor, Theme.colors.onSecondaryContainer);

            const elevated = createTemporaryObject(elevatedFactory, host);
            compare(elevated.colors.containerColor, Theme.colors.surfaceContainerLow);
            compare(elevated.colors.contentColor, Theme.colors.primary);

            const outlined = createTemporaryObject(outlinedFactory, host);
            compare(outlined.colors.containerColor, Qt.rgba(0, 0, 0, 0));
            compare(outlined.colors.contentColor, Theme.colors.onSurfaceVariant);
            compare(outlined.background.border.width, 1);

            const txt = createTemporaryObject(textFactory, host);
            compare(txt.colors.contentColor, Theme.colors.primary);
        }

        function test_elevation() {
            for (const [fac, rest, hover] of [
                [filledFactory, 0, 1],
                [tonalFactory, 0, 1],
                [elevatedFactory, 1, 3],
                [outlinedFactory, 0, 0],
                [textFactory, 0, 0]
            ]) {
                mouseMove(host, host.width - 2, host.height - 2);
                const b = createTemporaryObject(fac, host);
                const shadow = findChild(b, "buttonShadow");
                tryCompare(shadow, "elevation", rest);
                mouseMove(b, 20, 20);
                tryCompare(b, "hovered", true);
                tryCompare(shadow, "elevation", hover);
                mousePress(b);
                tryCompare(shadow, "elevation", rest);
                mouseRelease(b);
                b.enabled = false;
                verify(!shadow.visible);
                b.destroy();
            }
        }

        function test_shadowAndFeedback_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_shadowAndFeedback(data) {
            Theme.setThemeMode(data.tag);
            mouseMove(host, host.width - 2, host.height - 2);
            const action = createTemporaryObject(filledFactory, host);
            const raised = createTemporaryObject(elevatedFactory, host, { x: 240 });
            const flat = createTemporaryObject(outlinedFactory, host, { x: 460 });
            const sample = (image, bg) => capture.pixel(image, bg, bg.width / 2, bg.height + 1).toString();
            const backdrop = host.color.toString();
            wait(220);
            const before = grabImage(capture);
            compare(sample(before, action.background), backdrop);
            compare(sample(before, flat.background), backdrop);
            verify(sample(before, raised.background) !== backdrop, "elevated resting shadow");
            mouseMove(action);
            tryCompare(action, "hovered", true);
            wait(220);
            const hover = grabImage(capture);
            verify(sample(hover, action.background) !== backdrop, "hover shadow outside filled button");
            compare(sample(hover, raised.background), sample(before, raised.background));
            compare(sample(hover, flat.background), backdrop);
            verify(findChild(action, "buttonSurfaceState").hovered);
            mousePress(action);
            verify(findChild(action, "buttonSurfaceRipple").active);
            mouseRelease(action);
            action.enabled = false;
            verify(!findChild(action, "buttonSurfaceRipple").active);
            compare(sample(grabImage(capture), action.background), backdrop);
            host.forceActiveFocus();
            action.enabled = true;
            keyClick(Qt.Key_Tab);
            tryCompare(action, "activeFocus", true);
            tryVerify(() => findChild(action, "buttonSurfaceFocus").visible);
            keyClick(Qt.Key_Return);
            compare(action.clicks, 2);
        }

        function test_cornerLimit_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_cornerLimit(data) {
            Theme.setThemeMode(data.tag);
            mouseMove(host, host.width - 2, host.height - 2);
            const button = createTemporaryObject(asymmetricFactory, host);
            const bg = button.background;
            function cornersMatch() {
                const image = grabImage(capture);
                function pixel(x, y) {
                    return capture.pixel(image, bg, x, y);
                }
                const left = button.rtl ? host.color : bg.color;
                const right = button.rtl ? bg.color : host.color;
                return Qt.colorEqual(pixel(1, 1), left) && Qt.colorEqual(pixel(bg.width - 2, 1), right)
                    && Qt.colorEqual(pixel(1, bg.height - 2), right) && Qt.colorEqual(pixel(bg.width - 2, bg.height - 2), left);
            }
            tryVerify(() => bg.topRightRadius === 18 && bg.bottomLeftRadius === 16 && cornersMatch());
            const initial = grabImage(capture);
            button.width = 168;
            tryVerify(cornersMatch);
            button.width = 24;
            tryVerify(() => bg.topRightRadius === 12 && bg.bottomLeftRadius === 12 && cornersMatch());
            button.rtl = true;
            tryVerify(() => bg.topLeftRadius === 12 && bg.bottomRightRadius === 12 && cornersMatch());
            button.width = 144;
            tryVerify(() => bg.topLeftRadius === 18 && bg.bottomRightRadius === 16 && cornersMatch());
            button.rtl = false;
            tryVerify(() => initial.equals(grabImage(capture)));
        }

        function test_interactionSourceLifetime() {
            mouseMove(host, host.width - 2, host.height - 2);
            const button = createTemporaryObject(filledFactory, host);
            const first = createTemporaryObject(sourceFactory, host);
            const second = createTemporaryObject(sourceFactory, host);
            wait(220);
            const normal = grabImage(capture);
            mouseMove(button);
            tryCompare(button, "hovered", true);
            button.interactionSource = first;
            verify(first.hovered && !first.pressed && !first.focused);
            mousePress(button);
            verify(first.pressed);
            button.interactionSource = second;
            verify(!first.hovered && !first.pressed);
            verify(second.hovered && second.pressed);
            mouseRelease(button);
            verify(!second.pressed);
            mouseMove(host, host.width - 2, host.height - 2);
            host.forceActiveFocus();
            keyClick(Qt.Key_Tab);
            tryVerify(() => second.focused && !second.hovered);
            button.interactionSource = null;
            verify(!second.focused);
            first.original = second.original = true;
            verify(first.focused && first.pressed && first.hovered);
            verify(second.focused && second.pressed && second.hovered);
            host.forceActiveFocus();
            tryVerify(() => normal.equals(grabImage(capture)));
        }

        function test_lazyEffects_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_lazyEffects(data) {
            Theme.setThemeMode(data.tag);
            mouseMove(host, host.width - 2, host.height - 2);
            const button = createTemporaryObject(filledFactory, host);
            const shadow = findChild(button, "buttonShadow");
            const ripple = findChild(button, "buttonSurfaceRipple");
            const ink = ripple.children[0];
            wait(200);
            verify(!shadow.context && !ink.item);
            const initial = grabImage(capture);
            const initialWidth = button.width;
            button.width = initialWidth + 32;
            wait(50);
            verify(!shadow.context && !ink.item);
            const bg = button.background;
            const outside = () => capture.pixel(grabImage(capture), bg, bg.width / 2, bg.height + 1).toString();
            const backdrop = host.color.toString();
            compare(outside(), backdrop);
            mouseMove(button);
            tryVerify(() => outside() !== backdrop);
            verify(!!shadow.context && !ink.item);
            wait(220);
            const hover = grabImage(capture);
            mousePress(button);
            tryVerify(() => !!ink.item?.context && ripple.alpha > 0 && !hover.equals(grabImage(capture)));
            mouseRelease(button);
            button.visible = false;
            compare(ink.item, null);
            mouseMove(host, host.width - 2, host.height - 2);
            button.width = initialWidth;
            wait(240);
            button.visible = true;
            tryVerify(() => initial.equals(grabImage(capture)));
            mouseMove(button);
            tryVerify(() => !!shadow.context && shadow.visible);
        }

        function test_dynamicSlots_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_dynamicSlots(data) {
            Theme.setThemeMode(data.tag);
            mouseMove(host, host.width - 2, host.height - 2);
            const button = createTemporaryObject(dynamicFactory, host);
            const label = findChild(button, "persistentText");
            label.color = "black";
            wait(240);
            const before = grabImage(capture);
            for (let i = 0; i < 24; ++i) {
                button.alternate = !button.alternate;
                button.delegates = (i + 1) % 4;
                wait(0);
                gc();
                compare(label.color, Qt.color("black"));
                const icon = findChild(button, button.alternate ? "secondIcon" : "firstIcon");
                verify(!!icon);
                compare(icon.color, button.colors.contentColor);
            }
            // Deferred deletes can leave the last batch awaiting collection.
            verify(button._styledItems.length <= 4, "do not retain earlier delegates or loader items");
            wait(240);
            verify(before.equals(grabImage(capture)), "restoring the slots must restore the rendered button");
            mouseClick(button);
            tryCompare(button, "checked", true);
            tryCompare(findChild(button, "firstIcon"), "color", button.colors.checkedContentColor);
        }

        function test_betweenSizes() {
            compare(M.ButtonDefaults.contentPaddingFor(55, true, false).start, 16);
            compare(M.ButtonDefaults.iconSpacingFor(39), 4);
            compare(M.ButtonDefaults.iconSizeFor(95), 24);
            compare(M.ButtonDefaults.shapesFor(48).pressedShape, 8);
            compare(M.ButtonDefaults.shapesFor(49).pressedShape, 12);
            compare(M.ButtonDefaults.textStyleFor(135).pixelSize, 24);
            verify(M.ElevatedToggleButtonDefaults.elevation().copy() instanceof M.ToggleButtonElevation);
        }

        function test_reassignDefaultToggleShapes() {
            const item = createTemporaryObject(toggleFactory, host);
            const saved = item.shapes;
            item.buttonSize = 96;
            verify(item.shapes !== saved);
            item.shapes = saved;
            wait(1);
            verify(!!item.shapes && item.shapes === saved);
        }

        function test_toggleButtons() {
            const tb = createTemporaryObject(toggleFactory, host);
            compare(tb.checked, false);
            compare(tb.colors.containerColor, Theme.colors.surfaceContainer);
            compare(tb.colors.checkedContainerColor, Theme.colors.primary);
            mouseClick(tb);
            compare(tb.changes, 1);
            verify(tb.checked);
            tryCompare(tb.background, "topLeftRadius", 12);

            const ttb = createTemporaryObject(tonalToggleFactory, host);
            compare(ttb.colors.checkedContainerColor, Theme.colors.secondary);
            const otb = createTemporaryObject(outlinedToggleFactory, host);
            compare(otb.colors.checkedContainerColor, Theme.colors.inverseSurface);
            const etb = createTemporaryObject(elevatedToggleFactory, host);
            compare(etb.colors.checkedContainerColor, Theme.colors.primary);
        }
    }
}
