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
            const line = get("currentDivider");
            verify(line instanceof M.Divider && line.visible);
            compare(line.orientation, Qt.Horizontal);
            compare(line.width, line.parent.width); compare(line.height, 1);
            compare(line.color, Theme.colors.outlineVariant);
            get("divider-startInset").click(); compare(line.startInset, 16);
            get("divider-rtl").click(); verify(line.LayoutMirroring.enabled);
            get("divider-endInset").click(); compare(line.endInset, 16);
            get("divider-thick").click(); compare(line.height, 2);
            get("divider-accent").click(); compare(line.color, Theme.colors.primary);
            get("divider-vertical").click(); compare(line.orientation, Qt.Vertical);
            compare(line.height, line.parent.height); compare(line.width, 2);
            compare(get("divider-startInset").text, "顶部缩进");
            get("divider-vertical").click(); compare(line.height, 2);
        }
    }
}
