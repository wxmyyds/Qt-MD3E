import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    id: viewport
    width: 1280
    height: 940
    Gallery { id: gallery; anchors.fill: parent; currentId: "IconButton" }

    TestCase {
        name: "GalleryIconButton"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function test_preview() {
            const sample = control("currentIconButton");
            const toggle = control("iconToggleMode");
            tryVerify(() => sample.visible && sample.mapToItem(gallery, 0, 0).x > 220);
            tryVerify(() => toggle.width > 250);
            mouseClick(sample);
            compare(sample.clickCount, 1);
            verify(!sample.checkable && !sample.checked);
            mouseClick(toggle);
            mouseClick(sample);
            verify(sample.checkable && sample.checked);
            compare(sample.variant, "filled");
            compare(sample.size, "small");
            compare(sample.widthOption, "uniform");
            mouseClick(control("icon-variant-tonal"));
            compare(sample.variant, "tonal");
            verify(sample.checked);
            compare(sample.clickCount, 2);
            control("iconSquareMode").click();
            compare(sample.shape, "square");
            control("iconEnablePreview").click();
            verify(!sample.enabled);
            mouseClick(sample);
            compare(sample.clickCount, 2);
            const options = {
                variant: ["filled", "tonal", "standard", "outlined"],
                size: ["extraSmall", "small", "medium", "large", "extraLarge"],
                widthOption: ["uniform", "narrow", "wide"]
            };
            for (const key of Object.keys(options)) {
                for (const value of options[key]) {
                    const selector = control("icon-" + key + "-" + value);
                    verify(selector.enabled && !selector.checkable);
                    selector.click();
                    compare(sample[key], value);
                    verify(sample.checked && !sample.enabled);
                }
            }
            control("iconEnablePreview").click();
            verify(sample.enabled);
            control("action-bookmark").click();
            compare(sample.iconName, "bookmark");
            compare(sample.Accessible.name, "书签");
            verify(!sample.checked);
            sample.click();
            verify(sample.checked);
            toggle.click();
            verify(!sample.checkable && !sample.checked);
            compare(sample.variant, "outlined");
            compare(sample.widthOption, "wide");
            compare(sample.size, "extraLarge");

            viewport.width = 900;
            viewport.height = 560;
            const page = control("componentPage");
            tryCompare(page, "width", 332);
            const last = control("icon-widthOption-wide");
            tryVerify(() => page.contentHeight > page.height && last.mapToItem(page, last.width, 0).x <= page.width);
            page.contentItem.contentY = page.contentHeight - page.height;
            tryVerify(() => last.mapToItem(page, 0, 0).y >= 0
                && last.mapToItem(page, 0, last.height).y <= page.height);
            const other = control("icon-widthOption-uniform");
            mouseClick(other);
            compare(sample.widthOption, "uniform");
            mouseClick(last);
            compare(sample.widthOption, "wide");
            gallery.currentId = "Button";
            compare(page.contentItem.contentY, 0);
            gallery.currentId = "IconButton";
            compare(sample.iconName, "bookmark");
            compare(sample.widthOption, "wide");
        }
    }
}
