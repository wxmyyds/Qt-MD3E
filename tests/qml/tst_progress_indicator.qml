import QtQuick
import QtTest
import "../support"
import MD3E.Theme
import MD3E.Components as M

Rectangle {
    id: scene
    width: 360; height: 260
    color: Theme.colors.surface

    MouseArea {
        id: behind
        anchors.fill: parent
        property int clicks: 0
        onClicked: clicks++
    }

    Component { id: linearFactory; M.LinearProgressIndicator { x: 24; y: 24; Accessible.name: "正在加载" } }
    Component { id: circularFactory; M.CircularProgressIndicator { x: 24; y: 24; Accessible.name: "正在加载" } }
    Component { id: linearWavyFactory; M.LinearWavyProgressIndicator { x: 24; y: 24; Accessible.name: "正在加载" } }
    Component { id: circularWavyFactory; M.CircularWavyProgressIndicator { x: 24; y: 24; Accessible.name: "正在加载" } }

    WindowCapture { id: capture }

    TestCase {
        name: "ProgressIndicator"
        when: windowShown

        function cleanup() { Theme.reset(); }

        function test_defaultsAndSizes() {
            const lin = createTemporaryObject(linearFactory, scene, { progress: 0 });
            verify(lin.determinate);
            compare(lin.implicitWidth, 240);
            compare(lin.implicitHeight, 4);
            compare(lin.Accessible.role, Accessible.ProgressBar);
            verify(!lin.activeFocusOnTab);

            const lw = createTemporaryObject(linearWavyFactory, scene, { progress: 0.5 });
            compare(lw.implicitHeight, 10);
            lw.strokeWidth = 8;
            lw.trackStrokeWidth = 8;
            compare(lw.implicitHeight, 14);

            const cir = createTemporaryObject(circularFactory, scene, { progress: 0.5 });
            compare(cir.implicitWidth, 40);
            compare(cir.implicitHeight, 40);

            const cw = createTemporaryObject(circularWavyFactory, scene, { progress: 0.5 });
            verify(Math.abs(cw.implicitWidth - 48) < 0.01);
            cw.strokeWidth = 8;
            cw.trackStrokeWidth = 8;
            verify(Math.abs(cw.implicitWidth - 52) < 0.01);
            compare(cw.wavelength, 24);
        }

        function test_themeAndPassThrough_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_themeAndPassThrough(data) {
            Theme.setThemeMode(data.tag);
            const lin = createTemporaryObject(linearFactory, scene, { progress: 0.3 });
            compare(lin.color, Theme.colors.primary);
            compare(lin.trackColor, Theme.colors.secondaryContainer);

            const cirInd = createTemporaryObject(circularFactory, scene);
            verify(!cirInd.determinate);
            compare(cirInd.trackColor, Qt.rgba(0, 0, 0, 0));

            const before = behind.clicks;
            mouseClick(lin, 20, 2);
            compare(behind.clicks, before + 1);
            verify(!lin.activeFocus);
        }

        function test_wavyAmplitudeAndIndeterminate() {
            const lw = createTemporaryObject(linearWavyFactory, scene, { progress: 0.05 });
            lw.advance(600);
            compare(lw._ampCurrent, 0);

            lw.progress = 0.5;
            lw.advance(550);
            compare(lw._ampCurrent, 1);

            lw.progress = 0.96;
            lw.advance(550);
            compare(lw._ampCurrent, 0);

            const lwInd = createTemporaryObject(linearWavyFactory, scene);
            verify(!lwInd.determinate);
            lwInd.advance(550);
            compare(lwInd._ampCurrent, 1);
            compare(lwInd.wavelength, 20);
            lwInd.progress = 0.7;
            verify(lwInd.determinate);
            compare(lwInd._handoffStage, 1);
            lwInd.advance(800);
            compare(lwInd.wavelength, 40);
        }

        function test_staticWaveReachesTarget() {
            const lw = createTemporaryObject(linearWavyFactory, scene, {
                progress: 0.5, waveSpeed: 0, amplitude: 0
            });
            for (const target of [0.0009, 1, 0]) {
                lw.amplitude = target;
                verify(lw._animating);
                tryCompare(lw, "_animating", false);
                compare(lw._ampCurrent, target);
            }
        }

        function test_circularIndeterminate() {
            const cw = createTemporaryObject(circularWavyFactory, scene);
            verify(!cw.determinate);
            cw.advance(1600);
            const st = cw.math.circularIndeterminateState(cw._cycleMs);
            verify(st.sweep > 0.3 && st.sweep < 0.87);
            cw.progress = 0.6;
            compare(cw._handoffStage, 2);
            cw.advance(700);
            compare(cw._handoffStage, 0);
        }

        function test_pixelsRtlStopDotAndNoShadow() {
            Theme.setThemeMode("light");
            const indicator = createTemporaryObject(linearFactory, scene, {
                width: 200, height: 8, strokeWidth: 8, trackStrokeWidth: 8, progress: 0
            });
            wait(40);
            let shot = grabImage(capture);
            // At 0% the round start cap and stop dot flank the gap and inactive track.
            compare(capture.pixel(shot, indicator, 4, 4), Theme.colors.primary);
            compare(capture.pixel(shot, indicator, 10, 4), Theme.colors.surface);
            compare(capture.pixel(shot, indicator, 18, 4), Theme.colors.secondaryContainer);
            compare(capture.pixel(shot, indicator, 196, 4), Theme.colors.primary);

            indicator.progress = 0.25;
            wait(40);
            shot = grabImage(capture);
            compare(capture.pixel(shot, indicator, 12, 4), Theme.colors.primary);
            compare(capture.pixel(shot, indicator, 120, 4), Theme.colors.secondaryContainer);
            compare(capture.pixel(shot, indicator, 196, 4), Theme.colors.primary);
            compare(capture.pixel(shot, indicator, 100, -2), Theme.colors.surface);

            indicator.drawStopIndicator = false;
            wait(40);
            shot = grabImage(capture);
            compare(capture.pixel(shot, indicator, 196, 4), Theme.colors.secondaryContainer);

            indicator.drawStopIndicator = true;
            indicator.LayoutMirroring.enabled = true;
            wait(40);
            shot = grabImage(capture);
            compare(capture.pixel(shot, indicator, 188, 4), Theme.colors.primary);
            compare(capture.pixel(shot, indicator, 80, 4), Theme.colors.secondaryContainer);
        }
    }
}
