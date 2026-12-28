import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "IconButton" }

    TestCase {
        name: "GalleryIconButton"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function test_preview() {
            const example = control("IconButtonExample");
            const toggle = control("iconToggleMode");
            let sample = control("currentIconButton");
            verify(sample instanceof M.FilledIconButton);
            compare(sample.Accessible.name, "收藏");
            mouseClick(sample);
            compare(example.clicks, 1);
            toggle.click();
            sample = control("currentIconButton");
            verify(sample instanceof M.FilledIconToggleButton);
            mouseClick(sample);
            verify(sample.checked);
            control("iconSquareMode").click();
            compare(sample.shapes.shape, 12);
            control("iconEnablePreview").click();
            for (const [style, type] of [["standard", M.IconToggleButton], ["tonal", M.FilledTonalIconToggleButton],
                     ["outlined", M.OutlinedIconToggleButton], ["filled", M.FilledIconToggleButton]]) {
                control("icon-variant-" + style).click();
                sample = control("currentIconButton");
                verify(sample instanceof type, style);
                verify(sample.checked && !sample.enabled);
            }
            for (const size of ["extraSmall", "small", "medium", "large", "extraLarge"]) {
                control("icon-size-" + size).click();
                for (const option of ["narrow", "wide", "uniform"]) {
                    control("icon-widthOption-" + option).click();
                    compare(sample.containerSize, M.IconButtonDefaults[size + "ContainerSize"](M.IconButtonDefaults[option[0].toUpperCase() + option.slice(1)]));
                }
            }
            control("iconEnablePreview").click();
            control("action-bookmark").click();
            compare(sample.Accessible.name, "书签");
            verify(!sample.checked);
            sample.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            verify(sample.checked);
            toggle.click();
            verify(control("currentIconButton") instanceof M.FilledIconButton);
            gallery.currentId = "Button";
            verify(!control("currentIconButton").visible);
        }
    }
}
