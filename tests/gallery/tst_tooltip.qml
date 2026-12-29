import QtQuick
import QtTest
import QtMD3E.Gallery
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 1200
    height: 840
    Gallery { id: gallery; anchors.fill: parent; currentId: "Tooltip" }

    TestCase {
        name: "GalleryTooltip"
        when: windowShown
        function control(name) {
            const item = findChild(gallery.Window.window.contentItem, name);
            verify(!!item, name);
            return item;
        }

        function test_plainAndRichExamples() {
            const plain = control("plainTooltipAnchor");
            plain.forceActiveFocus(Qt.TabFocusReason);
            const label = control("plainTooltipText");
            tryCompare(label, "visible", true);
            compare(label.text, plain.Accessible.name);
            const rich = control("richTooltipBox"), anchor = control("richTooltipAnchor");
            anchor.forceActiveFocus(Qt.TabFocusReason);
            tryCompare(label, "visible", false);
            mouseClick(anchor);
            tryVerify(() => rich.state.isVisible && control("richTooltipPreview").visible);
            compare(control("tooltipHeadline").text, "快速编辑");
            mouseClick(control("tooltipClose"));
            tryVerify(() => !rich.state.isVisible);
            compare(control("tooltipActionStatus").text, "关闭");
            control("tooltipHeadlineToggle").click();
            for (const count of [0, 1, 2]) {
                control("tooltipActions-" + count).click();
                mouseClick(anchor);
                const tip = control("richTooltipPreview");
                tryCompare(tip, "visible", true);
                compare(tip.title, null);
                compare(!!tip.action, count > 0);
                if (count > 0) {
                    const learn = control("tooltipLearn"), close = control("tooltipClose");
                    compare(close.visible, count === 2);
                    // The second action becomes visible before Row positions it.
                    verify(waitForPolish(learn.parent));
                    if (close.visible) verify(close.x >= learn.x + learn.width);
                    mouseClick(learn);
                    compare(control("tooltipActionStatus").text, "了解更多");
                } else {
                    keyClick(Qt.Key_Escape);
                }
                tryVerify(() => !rich.state.isVisible);
            }
            mouseClick(anchor);
            gallery.currentId = "Badge";
            tryVerify(() => !rich.state.isVisible);
        }
    }
}
