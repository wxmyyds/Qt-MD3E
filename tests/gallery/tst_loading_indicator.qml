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
            let current = get("currentLoadingIndicator");
            verify(current instanceof M.LoadingIndicator && current.visible && !current.determinate);
            compare(current.width, M.LoadingIndicatorDefaults.containerWidth);
            compare(current.color, Theme.colors.primary);
            verify(get("uncontainedSample") instanceof M.LoadingIndicator);
            verify(get("containedSample") instanceof M.ContainedLoadingIndicator);

            get("loading-contained").click();
            current = get("currentLoadingIndicator");
            verify(current instanceof M.ContainedLoadingIndicator);
            compare(current.indicatorColor, Theme.colors.onPrimaryContainer);
            get("loading-size-2").click();
            compare(current.width, 96);
            compare(current.height, 96);
            get("loading-determinate").click();
            verify(current.determinate);
            const step = get("loading-progress-4");
            step.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            verify(step.checked);
            compare(current.progress, 1);
            get("loading-determinate").click();
            verify(!current.determinate);
            get("loading-running").click();
            verify(!current.visible);
            get("loading-delayed").click();
            get("loading-running").click();
            verify(!current.visible);
            tryVerify(() => current.visible);

            const btnIndicator = get("buttonLoadingIndicator");
            verify(!btnIndicator.visible);
            get("loadingActionButton").click();
            verify(!btnIndicator.visible && !get("loadingActionButton").enabled);
            tryVerify(() => btnIndicator.visible, 1000);
            tryVerify(() => !btnIndicator.visible && get("loadingActionButton").enabled, 2500);
        }
    }
}
