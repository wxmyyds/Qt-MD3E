import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "Card" }

    TestCase {
        name: "GalleryCard"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function test_disabledFilled() {
            const card = control("currentCard");
            const toggle = control("card-enabled");
            toggle.click();
            try {
                verify(!card.enabled && card instanceof M.Card);
                for (const dark of [true, false]) {
                    Theme.setDark(dark);
                    verify(waitForRendering(gallery));
                    const point = card.mapToItem(gallery, 8, card.height / 2);
                    compare(grabImage(gallery).pixel(point.x, point.y), card.colors.disabledContainerColor);
                }
            } finally {
                toggle.click();
                Theme.reset();
            }
        }
        function test_preview() {
            let card = control("currentCard");
            const status = control("cardStatus");
            mouseClick(card, 30, 30);
            compare(status.text, "尚未操作");
            mouseClick(control("cardDetails"));
            compare(status.text, "卡内按钮 · 查看行程 × 1");
            for (const [variant, type] of [["elevated", M.ElevatedCard], ["outlined", M.OutlinedCard], ["filled", M.Card]]) {
                control("card-variant-" + variant).click();
                card = control("currentCard");
                verify(card instanceof type);
            }
            control("card-clickable").click();
            tryVerify(() => !!card.onClick && !control("cardDetails").visible);
            mouseClick(card, 30, 30);
            compare(status.text, "整卡 · 查看行程 × 2");
            control("card-dragged").click();
            tryCompare(findChild(card, "cardShadow"), "elevation", 6);
            mouseClick(card);
            control("card-dragged").click();
            control("card-enabled").click();
            verify(!card.enabled);
            mouseClick(card);
            compare(status.text, "整卡 · 查看行程 × 2");
            control("card-enabled").click();
            control("card-rtl").click();
            verify(card.LayoutMirroring.enabled);
            scene.width = 900;
            tryVerify(() => card.width < 360);
            const input = findChild(card, "cardInput");
            input.forceActiveFocus(Qt.TabFocusReason);
            keyPress(Qt.Key_Space);
            verify(input.pressed);
            gallery.currentId = "Menu";
            keyRelease(Qt.Key_Space);
            verify(!input.pressed && !input.visible);
            compare(status.text, "整卡 · 查看行程 × 2");
        }
    }
}
