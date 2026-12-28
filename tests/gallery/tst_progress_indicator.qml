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
            let current = get("currentProgressIndicator");
            verify(current instanceof M.LinearProgressIndicator && current.visible && current.determinate);
            compare(current.trackColor, Theme.colors.secondaryContainer);
            get("progress-trackVisible").click();
            compare(current.trackColor.a, 0);
            get("progress-trackVisible").click();
            get("progress-stopIndicatorVisible").click();
            verify(!current.drawStopIndicator);
            get("progress-wavy").click();
            current = get("currentProgressIndicator");
            verify(current instanceof M.LinearWavyProgressIndicator && !current.drawStopIndicator);
            compare(current.implicitHeight, 10);
            get("progress-thick").click();
            compare(current.strokeWidth, 8);
            compare(current.trackStrokeWidth, 8);
            compare(current.implicitHeight, 14);
            get("progress-thick").click();

            const step = get("progress-step-3");
            step.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            verify(step.checked);
            tryVerify(() => Math.abs(current.progress - 0.35) < 0.01, 1500);
            get("progress-variant-circular").click();
            current = get("currentProgressIndicator");
            verify(current instanceof M.CircularWavyProgressIndicator);
            get("progress-size-2").click();
            verify(current.width > 60 && current.height === current.width);
            get("progress-flat").click();
            current = get("currentProgressIndicator");
            verify(current instanceof M.CircularProgressIndicator);
            get("progress-indeterminate").click();
            verify(!current.determinate);
            get("progress-running").click();
            verify(!current.visible);
            get("progress-delayed").click();
            get("progress-running").click();
            verify(!current.visible);
            tryVerify(() => current.visible);

            const handoff = get("handoffProgressIndicator");
            verify(handoff instanceof M.LinearProgressIndicator);
            get("handoffDemoButton").click();
            verify(!handoff.determinate);
            tryVerify(() => handoff.determinate && handoff.progress > 0, 2500);
            const inButton = get("inButtonProgress");
            verify(!inButton.visible);
            get("inButtonSample").click();
            verify(inButton.visible && !inButton.determinate && inButton.trackColor.a === 0);
        }
    }
}
