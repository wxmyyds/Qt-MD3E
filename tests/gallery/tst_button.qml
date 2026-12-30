import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "Button" }

    TestCase {
        name: "GalleryButton"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function icons(button) {
            return Array.from(button.content).filter(item => item instanceof MaterialSymbol);
        }

        function iconPainted(icon) {
            const window = gallery.Window.window.contentItem;
            const image = grabImage(window);
            const pos = icon.mapToItem(window, 0, 0);
            const scale = scene.Screen.devicePixelRatio;
            const x = Math.round(pos.x * scale), y = Math.round(pos.y * scale);
            const corner = image.pixel(x, y);
            for (let dy = 1; dy < icon.height * scale; ++dy) {
                for (let dx = 1; dx < icon.width * scale; ++dx) {
                    if (!Qt.colorEqual(image.pixel(x + dx, y + dy), corner)) return true;
                }
            }
            return false;
        }

        function test_leadingIcon_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_leadingIcon(data) {
            Theme.setThemeMode(data.tag);
            const option = control("leadingIcon");
            const preview = control("currentButton");
            const samples = [preview, ...["elevated", "filled", "tonal", "outlined", "text"].map(key => control("variant-" + key)),
                ...["extraSmall", "small", "medium", "large", "extraLarge"].map(key => control("size-" + key))];
            verify(!option.checked);
            for (const button of samples) compare(icons(button).length, 0, button.objectName);
            tryCompare(preview.background, "color", preview.colors.containerColor);
            const initialWidth = preview.width;
            for (let i = 0; i < 2; ++i) {
                option.click();
                for (const button of samples) {
                    const symbols = icons(button);
                    compare(symbols.length, 1, button.objectName);
                    compare(symbols[0].text, "save");
                    compare(symbols[0].color, button.colors.contentColor);
                    compare(symbols[0].iconSize, M.ButtonDefaults.iconSizeFor(button.minContainerHeight));
                }
                tryVerify(() => preview.width > initialWidth);
                const icon = icons(preview)[0];
                const label = preview.content.find(item => item instanceof Text);
                verify(icon.x + icon.width <= label.x);
                tryVerify(() => iconPainted(icon));
                option.click();
                for (const button of samples) compare(icons(button).length, 0, button.objectName);
                tryCompare(preview, "width", initialWidth);
                compare(control("currentButton"), preview);
            }
        }

        function test_preview() {
            const example = control("ButtonExample");
            const toggle = control("toggleMode");
            let button = control("currentButton");
            verify(button instanceof M.Button);
            compare(button.minContainerHeight, 40);
            mouseMove(button, 20, 20);
            tryCompare(button, "hovered", true);
            tryCompare(findChild(button, "buttonShadow"), "elevation", 1);
            mouseClick(button);
            compare(example.clicks, 1);
            toggle.click();
            button = control("currentButton");
            verify(button instanceof M.ToggleButton && !button.checked);
            mouseClick(button);
            verify(button.checked);
            control("leadingIcon").click();
            control("squareMode").click();
            verify(!!button.icon);
            compare(button.shapes.shape, 12);
            control("enablePreview").click();
            verify(!button.enabled);
            mouseClick(button);
            compare(example.clicks, 2);
            for (const key of ["extraSmall", "small", "medium", "large", "extraLarge"]) {
                control("size-" + key).click();
                compare(button.buttonSize, M.ToggleButtonSize[key]);
            }
            for (const [style, type] of [["elevated", M.ElevatedToggleButton], ["tonal", M.FilledTonalToggleButton],
                     ["outlined", M.OutlinedToggleButton], ["filled", M.ToggleButton], ["text", M.TextButton]]) {
                control("variant-" + style).click();
                button = control("currentButton");
                verify(button instanceof type, style);
                verify(!button.enabled);
            }
            verify(!toggle.enabled && !toggle.checked);
            control("enablePreview").click();
            control("variant-filled").click();
            verify(control("currentButton") instanceof M.Button && toggle.enabled);
        }
    }
}
