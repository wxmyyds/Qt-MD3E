import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Theme

Item {
    width: 1200
    height: 760

    Gallery {
        id: gallery
        anchors.fill: parent
        currentId: "Tooltip"
    }

    TestCase {
        name: "GalleryTooltip"
        when: windowShown

        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }

        function test_plainAndRichExamples() {
            const plain = control("plainTooltipAnchor");
            const plainTooltip = findChild(plain, "iconButtonTooltip");
            mouseMove(plain, plain.width / 2, plain.height / 2);
            tryCompare(plainTooltip, "visible", true, 1000);
            compare(plainTooltip.text, plain.Accessible.name);
            compare(plainTooltip.contentItem.Accessible.role, Accessible.ToolTip);
            compare(plainTooltip.background.color, Theme.colors.inverseSurface);

            const trigger = control("richTooltipAnchor");
            mouseClick(trigger);
            const rich = control("richTooltipPreview");
            tryCompare(rich, "visible", true, 1000);
            verify(!plainTooltip.visible);
            compare(rich.variant, "rich");
            compare(rich.headline, "快速编辑");
            compare(rich.action1Text, "了解更多");
            compare(rich.action2Text, "关闭");
            mouseClick(findChild(rich.contentItem, "tooltipAction2"));
            verify(!rich.visible);
            compare(control("tooltipActionStatus").text, "关闭");
            control("tooltipHeadlineToggle").click();
            for (const count of [0, 1, 2]) {
                control("tooltipActions-" + count).click();
                mouseClick(trigger);
                tryCompare(rich, "visible", true);
                compare(rich.headline, "");
                compare(rich.contentItem.Accessible.name, rich.supportingText);
                compare(findChild(rich.contentItem, "tooltipAction1").visible, count > 0);
                compare(findChild(rich.contentItem, "tooltipAction2").visible, count === 2);
                if (count === 0) {
                    mouseClick(trigger);
                } else {
                    mouseClick(findChild(rich.contentItem, "tooltipAction1"));
                    compare(control("tooltipActionStatus").text, "了解更多");
                }
                verify(!rich.visible);
            }
            mouseClick(trigger);
            verify(rich.visible);
            gallery.currentId = "Badge";
            verify(!rich.visible);
        }
    }
}
