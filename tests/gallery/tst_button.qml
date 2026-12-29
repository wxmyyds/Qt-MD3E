import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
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
