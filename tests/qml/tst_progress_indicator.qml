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

    Component {
        id: factory
        M.ProgressIndicator {
            x: 24; y: 24
            Accessible.name: "正在加载新闻"
        }
    }

    TestCase {
        name: "ProgressIndicator"
        when: windowShown
        property var indicator

        function init() {
            indicator = createTemporaryObject(factory, scene);
            verify(!!indicator);
        }

        function cleanup() {
            Theme.reset();
        }

        function test_defaultsAndSizes() {
            compare(indicator.variant, "linear");
            compare(indicator.wavy, false);
            compare(indicator.determinate, true);
            compare(indicator.progress, 0);
            compare(indicator.implicitWidth, 240);
            compare(indicator.implicitHeight, 4);
            compare(indicator.Accessible.role, Accessible.ProgressBar);
            compare(indicator.Accessible.ignored, false);
            verify(!indicator.activeFocusOnTab);

            indicator.wavy = true;
            compare(indicator.implicitHeight, 10);
            indicator.strokeWidth = 8;
            indicator.trackThickness = 8;
            compare(indicator.implicitHeight, 14);
            indicator.wavy = false;
            compare(indicator.implicitHeight, 8);

            indicator.strokeWidth = Appearance.progressIndicator.activeThickness;
            indicator.trackThickness = Appearance.progressIndicator.trackThickness;
            indicator.variant = "circular";
            compare(indicator.implicitWidth, 40);
            compare(indicator.implicitHeight, 40);
            indicator.wavy = true;
            verify(Math.abs(indicator.implicitWidth - 48) < 0.01);

            indicator.strokeWidth = 8;
            indicator.trackThickness = 8;
            verify(Math.abs(indicator.implicitWidth - 52) < 0.01);
            compare(indicator.wavelength, 24);

            indicator.wavy = false;
            compare(indicator.implicitWidth, 48);
        }

        function test_themeAndPassThrough_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_themeAndPassThrough(data) {
            Theme.setThemeMode(data.tag);
            compare(indicator.color, Theme.colors.primary);
            compare(indicator.trackColor, Theme.colors.secondaryContainer);
            compare(indicator.stopIndicatorColor, Theme.colors.primary);
            indicator.color = Theme.colors.tertiary;
            compare(indicator.stopIndicatorColor, Theme.colors.tertiary);

            const before = behind.clicks;
            mouseClick(indicator, 20, 2);
            compare(behind.clicks, before + 1);
            verify(!indicator.activeFocus);
        }

        function test_determinateAndWavyAmplitude() {
            indicator.wavy = true;
            indicator.progress = 0.05;
            indicator.advance(600);
            compare(indicator._ampCurrent, 0);

            indicator.progress = 0.5;
            compare(indicator.value, 50);
            indicator.advance(200);
            verify(indicator._ampCurrent > 0.5 && indicator._ampCurrent < 1);
            indicator.advance(350);
            compare(indicator._ampCurrent, 1);

            indicator.progress = 0.96;
            indicator.advance(550);
            compare(indicator._ampCurrent, 0);

            indicator.progress = 1.5;
            compare(indicator.clampedProgress, 1);
            compare(indicator.value, 100);
            indicator.progress = -0.3;
            compare(indicator.clampedProgress, 0);
            compare(indicator.value, 0);
        }

        function test_indeterminateAndHandoffLinear() {
            indicator.wavy = true;
            indicator.progress = NaN;
            verify(!indicator.determinate && indicator.active);
            indicator.advance(550);
            compare(indicator._ampCurrent, 1);
            verify(indicator._cycleMs > 500);

            // Transition from indeterminate -> determinate keeps 20dp indeterminate wavelength during Stage 1 exit.
            compare(indicator.wavelength, 20);
            indicator.progress = 0.7;
            verify(indicator.determinate);
            compare(indicator._handoffStage, 1);
            compare(indicator.wavelength, 20);
            indicator.advance(800);
            compare(indicator.wavelength, 40);
            indicator.advance(600);
            compare(indicator._handoffStage, 0);
            compare(indicator._handoffFraction, 1);
        }

        function test_circularEasing() {
            const math = indicator.math;
            fuzzyCompare(math.circularIndeterminateState(1500).sweep, 0.485, 0.001);
            fuzzyCompare(math.circularIndeterminateState(4500).sweep, 0.87 - 0.77 * math.standard(0.5), 0.001);
        }
        function test_indeterminateAndHandoffCircular() {
            indicator.variant = "circular";
            indicator.wavy = true;
            indicator.progress = NaN;
            verify(!indicator.determinate && indicator.active);
            indicator.advance(1600);
            const st = indicator.math.circularIndeterminateState(indicator._cycleMs);
            verify(st.sweep > 0.3 && st.sweep < 0.87);

            indicator.progress = 0.6;
            compare(indicator._handoffStage, 2);
            verify(indicator._handoffFraction < 1);
            indicator.advance(700);
            compare(indicator._handoffStage, 0);
            compare(indicator._handoffFraction, 1);

            indicator.progress = NaN;
            indicator.running = false;
            verify(!indicator.active);
            compare(indicator.Accessible.ignored, true);
        }

        function test_showDelayAndValidation() {
            const delayed = createTemporaryObject(factory, scene, { progress: NaN, showDelay: 120 });
            verify(delayed.valid && !delayed.active);
            compare(delayed.Accessible.ignored, true);
            wait(45);
            verify(!delayed.active);
            tryVerify(() => delayed.active, 400);
            compare(delayed.Accessible.ignored, false);

            indicator.variant = "unknown";
            verify(!indicator.valid && !indicator.visible && !indicator.active);
            indicator.variant = "linear";
            verify(indicator.valid);

            indicator.progress = Infinity;
            verify(!indicator.valid && !indicator.visible);
            indicator.progress = 0.4;
            verify(indicator.valid);

            indicator.strokeWidth = 0;
            verify(!indicator.valid);
            indicator.strokeWidth = 4;
            verify(indicator.valid);
        }

        function test_pixelsRtlStopDotAndNoShadow() {
            Theme.setThemeMode("light");
            indicator.width = 200;
            indicator.height = 8;
            indicator.strokeWidth = 8;
            indicator.trackThickness = 8;
            indicator.progress = 0;
            wait(40);
            let shot = grabImage(scene);
            // At exact 0%, no active dot is drawn; start cap at x=24+4 is trackColor, stop dot at right is primary.
            compare(shot.pixel(24 + 4, 24 + 4), Theme.colors.secondaryContainer);
            compare(shot.pixel(24 + 196, 24 + 4), Theme.colors.primary);

            // At 1% (>0), active start dot appears at x=24+4 with a clean 4dp gap at x=24+10 before track at x=24+16.
            indicator.progress = 0.01;
            wait(40);
            shot = grabImage(scene);
            compare(shot.pixel(24 + 4, 24 + 4), Theme.colors.primary);
            compare(shot.pixel(24 + 10, 24 + 4), Theme.colors.surface);
            compare(shot.pixel(24 + 18, 24 + 4), Theme.colors.secondaryContainer);

            indicator.progress = 0.25;
            wait(40);
            shot = grabImage(scene);
            // LTR: start cap at x=24+4=28 is primary, middle x=24+120=144 is secondaryContainer, stop dot at x=24+196=220 is primary.
            compare(shot.pixel(24 + 12, 24 + 4), Theme.colors.primary);
            compare(shot.pixel(24 + 120, 24 + 4), Theme.colors.secondaryContainer);
            compare(shot.pixel(24 + 196, 24 + 4), Theme.colors.primary);
            // Outside bounds: no shadow.
            compare(shot.pixel(24 + 100, 22), Theme.colors.surface);
            compare(shot.pixel(24 + 100, 34), Theme.colors.surface);

            // Hide stop indicator -> trailing pixel becomes trackColor.
            indicator.stopIndicatorVisible = false;
            wait(40);
            shot = grabImage(scene);
            compare(shot.pixel(24 + 196, 24 + 4), Theme.colors.secondaryContainer);

            // RTL mirrors linear indicator horizontally (active at right, track at left).
            indicator.stopIndicatorVisible = true;
            indicator.LayoutMirroring.enabled = true;
            wait(40);
            shot = grabImage(scene);
            compare(shot.pixel(24 + 188, 24 + 4), Theme.colors.primary);
            compare(shot.pixel(24 + 80, 24 + 4), Theme.colors.secondaryContainer);
        }
    }
}
