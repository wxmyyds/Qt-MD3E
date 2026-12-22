import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 900; height: 560
    Gallery { id: gallery; anchors.fill: parent; currentId: "ProgressIndicator" }

    TestCase {
        name: "GalleryProgressIndicator"
        when: windowShown

        function get(name) {
            const control = findChild(gallery, name);
            verify(!!control, name);
            return control;
        }

        function test_preview() {
            compare(get("pageHeading").text, "Progress indicators 进度指示器");
            const current = get("currentProgressIndicator");
            verify(current instanceof M.ProgressIndicator && current.visible && current.active);
            compare(current.variant, "linear");
            compare(current.wavy, false);

            get("progress-wavy").click();
            compare(current.wavy, true);
            compare(current.implicitHeight, 10);

            get("progress-thick").click();
            compare(current.activeThickness, 8);
            compare(current.implicitHeight, 14);
            get("progress-thick").click();

            get("progress-step-4").click();
            tryVerify(() => Math.abs(current.clampedProgress - 0.65) < 0.01, 1000);

            get("progress-variant-circular").click();
            compare(current.variant, "circular");
            get("progress-size-2").click();
            verify(current.width > 60);

            get("progress-indeterminate").click();
            verify(!current.determinate);
            get("progress-running").click();
            verify(!current.running && !current.active);
            get("progress-running").click();
            verify(current.running && current.active);

            const handoff = get("handoffProgressIndicator");
            get("handoffDemoButton").click();
            verify(!handoff.determinate);
            tryVerify(() => handoff.determinate, 2500);
        }
    }
}
