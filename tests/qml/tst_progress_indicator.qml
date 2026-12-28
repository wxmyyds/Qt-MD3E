import QtQuick
import QtTest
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
            let shot = grabImage(scene);
            // Compose M3 Round cap at 0%: start dot at x=24+4 is primary, gap at x=24+10 is surface, track at x=24+18 is secondaryContainer, stop dot at x=24+196 is primary
            compare(shot.pixel(24 + 4, 24 + 4), Theme.colors.primary);
            compare(shot.pixel(24 + 10, 24 + 4), Theme.colors.surface);
            compare(shot.pixel(24 + 18, 24 + 4), Theme.colors.secondaryContainer);
            compare(shot.pixel(24 + 196, 24 + 4), Theme.colors.primary);

            indicator.progress = 0.25;
            wait(40);
            shot = grabImage(scene);
            compare(shot.pixel(24 + 12, 24 + 4), Theme.colors.primary);
            compare(shot.pixel(24 + 120, 24 + 4), Theme.colors.secondaryContainer);
            compare(shot.pixel(24 + 196, 24 + 4), Theme.colors.primary);
            compare(shot.pixel(24 + 100, 22), Theme.colors.surface);

            indicator.drawStopIndicator = false;
            wait(40);
            shot = grabImage(scene);
            compare(shot.pixel(24 + 196, 24 + 4), Theme.colors.secondaryContainer);

            indicator.drawStopIndicator = true;
            indicator.LayoutMirroring.enabled = true;
            wait(40);
            shot = grabImage(scene);
            compare(shot.pixel(24 + 188, 24 + 4), Theme.colors.primary);
            compare(shot.pixel(24 + 80, 24 + 4), Theme.colors.secondaryContainer);
        }
    }
}
