import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    width: 1280
    height: 940
    Gallery { id: gallery; anchors.fill: parent; currentId: "Button" }

    TestCase {
        name: "GalleryButton"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function test_preview() {
            const sample = control("currentButton");
            const toggle = control("toggleMode");
            tryVerify(() => sample.visible && sample.mapToItem(gallery, 0, 0).x > 220);
            tryVerify(() => toggle.width > 250);
            compare(sample.size, "small");
            compare(sample.checkable, false);
            mouseMove(sample, 20, 20);
            tryCompare(sample, "hovered", true);
            compare(findChild(sample, "buttonState").activeState, "hovered");
            verify(!findChild(sample, "buttonShadow").visible);
            mouseClick(sample);
            compare(sample.clickCount, 1);
            verify(!sample.checked);
            mouseClick(toggle);
            verify(sample.checkable);
            mouseClick(sample);
            verify(sample.checked);
            compare(sample.variant, "filled");
            compare(sample.size, "small");
            control("leadingIcon").click();
            control("squareMode").click();
            compare(sample.shape, "square");
            verify(sample.showIcon);
            control("enablePreview").click();
            verify(!sample.enabled);
            mouseClick(sample);
            compare(sample.clickCount, 2);
            for (const name of ["extraSmall", "small", "medium", "large", "extraLarge"]) {
                control("size-" + name).click();
                compare(sample.size, name);
            }
            for (const style of ["filled", "elevated", "tonal", "outlined", "text"]) {
                control("variant-" + style).click();
                compare(sample.variant, style);
                verify(sample.visible);
            }
            verify(!sample.checkable && !sample.checked && !toggle.enabled && !toggle.checked);
            control("enablePreview").click();
            verify(sample.enabled && sample.showIcon);
            control("variant-filled").click();
            verify(toggle.enabled && !sample.checkable);
            toggle.click();
            verify(sample.checkable);
        }
    }
}
