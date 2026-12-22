import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 900; height: 560
    Gallery { id: gallery; anchors.fill: parent; currentId: "LoadingIndicator" }

    TestCase {
        name: "GalleryLoadingIndicator"
        when: windowShown

        function get(name) {
            const control = findChild(gallery, name);
            verify(!!control, name);
            return control;
        }

        function test_preview() {
            compare(get("pageHeading").text, "Loading indicator 加载指示器");
            const current = get("currentLoadingIndicator");
            verify(current instanceof M.LoadingIndicator && current.visible && current.active);
            compare(current.contained, false);
            compare(current.width, 48);

            get("loading-contained").click();
            compare(current.contained, true);
            compare(current.indicatorColor, Theme.colors.onPrimaryContainer);

            get("loading-size-2").click();
            compare(current.width, 96);
            compare(current.height, 96);

            get("loading-determinate").click();
            verify(current.determinate);
            get("loading-progress-4").click();
            compare(current.clampedProgress, 1);

            get("loading-determinate").click();
            verify(!current.determinate);

            get("loading-running").click();
            verify(!current.running && !current.active);
            get("loading-running").click();
            verify(current.running && current.active);

            const btnIndicator = get("buttonLoadingIndicator");
            verify(!btnIndicator.active);
            get("loadingActionButton").click();
            verify(!btnIndicator.active); // 200ms showDelay prevents immediate flash
            tryVerify(() => btnIndicator.active, 500);
        }
    }
}
