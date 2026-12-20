import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Color as MD3EColor
import QtMD3E.Gallery

Item {
    width: 1100
    height: 760
    Gallery { id: gallery; width: parent.width; height: parent.height; currentId: "Card" }
    TestCase {
        name: "GalleryCard"
        when: windowShown
        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }
        function test_disabledFilled() {
            const card = control("currentCard");
            const toggle = control("card-enabled");
            toggle.click();
            try {
                verify(!card.enabled);
                compare(card.variant, "filled");
                for (const dark of [true, false]) {
                    Theme.setDark(dark);
                    verify(waitForRendering(gallery));
                    const point = card.mapToItem(gallery, 8, card.height / 2);
                    const expected = MD3EColor.ColorScheme.mix(Theme.colors.surfaceContainerHighest, Theme.colors.surface, 0.38);
                    compare(grabImage(gallery).pixel(point.x, point.y).toString(), expected.toString());
                }
            } finally {
                toggle.click();
                Theme.reset();
            }
        }
        function test_preview() {
            verify(gallery.pages.some(page => page.id === "Card"));
            const card = control("currentCard");
            const details = control("cardDetails");
            const status = control("cardStatus");
            tryVerify(() => details.visible && details.enabled);
            mouseClick(card, 30, 30);
            compare(status.text, "尚未操作");
            mouseClick(details);
            compare(status.text, "卡内按钮 · 查看行程 × 1");
            for (const variant of ["elevated", "outlined", "filled"]) {
                control("card-variant-" + variant).click();
                compare(card.variant, variant);
            }
            control("card-clickable").click();
            tryVerify(() => card.clickable && !details.visible);
            mouseClick(card, 30, 30);
            compare(status.text, "整卡 · 查看行程 × 2");
            control("card-dragged").click();
            compare(card.elevation, 6);
            mouseClick(card);
            control("card-dragged").click();
            control("card-enabled").click();
            verify(!card.enabled);
            mouseClick(card);
            compare(status.text, "整卡 · 查看行程 × 2");
            control("card-enabled").click();
            control("card-rtl").click();
            verify(card.LayoutMirroring.enabled);
            gallery.width = 900;
            tryVerify(() => card.width < 360 && card.content.width === card.width - 32);
            control("cardAction").forceActiveFocus(Qt.TabFocusReason);
            keyPress(Qt.Key_Space);
            verify(card.pressed);
            gallery.currentId = "Menu";
            keyRelease(Qt.Key_Space);
            verify(!card.pressed && !card.visualFocus);
            compare(status.text, "整卡 · 查看行程 × 2");
        }
    }
}
