import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 900; height: 560
    Gallery { id: gallery; anchors.fill: parent; currentId: "Divider" }
    TestCase {
        name: "GalleryDivider"
        when: windowShown
        function get(name) {
            const control = findChild(gallery, name);
            verify(!!control, name);
            return control;
        }
        function test_preview() {
            compare(get("pageHeading").text, "Divider 分隔线");
            const line = get("horizontalDivider"), vertical = get("verticalDivider");
            verify(line instanceof M.HorizontalDivider && line.visible);
            verify(vertical instanceof M.VerticalDivider && !vertical.visible);
            compare(line.width, line.parent.width);
            compare(line.height, M.DividerDefaults.thickness);
            compare(line.color, Theme.colors.outlineVariant);
            get("divider-startInset").click();
            compare(line.x, 16);
            compare(line.width, line.parent.width - 16);
            get("divider-rtl").click();
            compare(line.x, 0);
            get("divider-endInset").click();
            compare(line.width, line.parent.width - 32);
            get("divider-thick").click();
            compare(line.height, 2);
            get("divider-accent").click();
            compare(line.color, Theme.colors.primary);
            get("divider-vertical").click();
            verify(!line.visible && vertical.visible);
            compare(vertical.y, 16);
            compare(vertical.height, vertical.parent.height - 32);
            compare(vertical.width, 2);
            compare(vertical.color, Theme.colors.primary);
            compare(get("divider-startInset").text, "顶部缩进");
            get("divider-vertical").click();
            verify(line.visible && !vertical.visible);
        }
    }
}
