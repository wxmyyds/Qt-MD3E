import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 1020
    height: 680
    Gallery { id: gallery; anchors.fill: parent; currentId: "NavigationBar" }

    TestCase {
        name: "GalleryNavigationBar"
        when: windowShown

        function get(name) {
            const control = findChild(gallery, name);
            verify(!!control, name);
            return control;
        }

        function test_preview() {
            compare(get("pageHeading").text, "Navigation bar 导航栏");
            const current = get("currentNavigationBar");
            verify(current instanceof M.NavigationBar && current.visible && current.valid);
            compare(current.itemOrientation, "vertical");
            compare(current.count, 4);

            // Switch to horizontal & 6 items
            get("navbar-orientation-horizontal").click();
            compare(current.itemOrientation, "horizontal");
            get("navbar-count-6").click();
            compare(current.count, 6);

            // Switching back to vertical clamps count from 6 to 5
            get("navbar-orientation-vertical").click();
            compare(current.count, 5);

            // Scroll content down, then re-click active nav item to scroll back to top
            const flick = get("navDemoFlickable");
            get("scrollDownDemoButton").click();
            tryVerify(() => flick.contentY > 10, 1000);
            mouseClick(current.navItems[current.currentIndex]);
            tryVerify(() => flick.contentY < 1, 1000);

            // Text scale 200%
            get("navbar-scale-2").click();
            compare(current.textScale, 2.0);
            verify(current.height >= 64);

            // Declarative examples are valid and visible
            const decV = get("declarativeVerticalBar");
            const decH = get("declarativeHorizontalBar");
            verify(decV.valid && decV.visible && decV.currentIndex === 2);
            verify(decH.valid && decH.visible && decH.currentIndex === 1);
        }
    }
}
