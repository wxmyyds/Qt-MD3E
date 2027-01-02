import QtQuick
import QtTest
import "../support"
import MD3E.Components
import MD3E.Theme

Rectangle {
    id: surface
    width: 240
    height: 100
    color: "black"

    Component {
        id: rippleComponent
        RippleEffect {
            width: 120
            height: 48
        }
    }

    WindowCapture { id: capture }

    TestCase {
        name: "RippleEffect"
        when: windowShown

        function channel(name, x, y) {
            const image = grabImage(capture);
            const p = capture.point(image, surface, x, y);
            return image[name](p.x, p.y);
        }

        function test_unboundedAndRadius() {
            const r = createTemporaryObject(rippleComponent, surface, {
                x: 60, y: 26, bounded: false, color: "white", effectOpacity: 1,
                fadeInDuration: 0, expandDuration: 0
            });
            r.startAt(0, 0);
            compare(r.centerX, 60);
            compare(r.centerY, 24);
            compare(r.currentRadius, Math.hypot(120, 48) / 2);
            tryVerify(() => channel("red", 120, 15) > 240);
            r.radius = 12;
            compare(r.currentRadius, 12);
            tryVerify(() => channel("red", 120, 15) === 0);
            verify(channel("red", 120, 50) > 240);
            r.clear();
        }
        function test_rippleLifecycle() {
            const ripple = createTemporaryObject(rippleComponent, surface);
            verify(ripple);
            compare(ripple.active, false);
            compare(ripple.effectOpacity, Appearance.interaction.rippleOpacity);
            compare(ripple.fadeInDuration, Appearance.interaction.rippleFadeInDuration);
            compare(ripple.expandDuration, Appearance.interaction.rippleExpandDuration);
            compare(ripple.fadeOutDuration, Appearance.interaction.rippleFadeOutDuration);
            compare(ripple.startRadiusFactor, Appearance.interaction.rippleStartRadiusFactor);
            ripple.startAt(30, 20);
            verify(ripple.active);
            compare(ripple.centerX, 30);
            compare(ripple.centerY, 20);
            compare(ripple.currentRadius, Math.max(ripple.width, ripple.height)
                * Appearance.interaction.rippleStartRadiusFactor);
            verify(ripple.targetDiameter > Math.hypot(ripple.width, ripple.height));
            ripple.finish();
            wait(ripple.expandDuration + ripple.fadeOutDuration + 150);
            compare(ripple.active, false);
        }

        function test_rippleExpandsMovesToCenterAndHoldsUntilRelease() {
            const ripple = createTemporaryObject(rippleComponent, surface);
            ripple.startAt(10, 10);
            tryVerify(function() { return ripple.progress >= 1; }, 500);
            compare(ripple.alpha, 1);
            compare(ripple.centerX, ripple.width / 2);
            compare(ripple.centerY, ripple.height / 2);
            verify(ripple.currentRadius > ripple.width / 2);
            wait(150);
            verify(ripple.active);
            ripple.finish();
            wait(ripple.fadeOutDuration + 120);
            compare(ripple.active, false);
        }

        function test_rippleFinishBeforeExpandFadesAfterExpand() {
            const ripple = createTemporaryObject(rippleComponent, surface);
            // Observe the first fading frame rather than sampling the render clock with wait().
            let previousAlpha = 0;
            let firstFade = null;
            ripple.alphaChanged.connect(() => {
                if (!firstFade && ripple.alpha < previousAlpha)
                    firstFade = { progress: ripple.progress, active: ripple.active, alpha: ripple.alpha };
                previousAlpha = ripple.alpha;
            });
            ripple.startAt(10, 10);
            ripple.finish();
            verify(ripple.active);
            tryVerify(() => firstFade !== null);
            compare(firstFade.progress, 1);
            verify(firstFade.active && firstFade.alpha > 0 && firstFade.alpha < 1);
            tryCompare(ripple, "active", false);
        }

        function test_rippleDisabled() {
            const ripple = createTemporaryObject(rippleComponent, surface);
            ripple.enabled = false;
            ripple.startAt(10, 10);
            verify(!ripple.active);
            ripple.enabled = true;
            ripple.startAt(10, 10);
            verify(ripple.active);
            ripple.enabled = false;
            verify(!ripple.active);
        }

        function test_holdResizeAndClip() {
            const r = createTemporaryObject(rippleComponent, surface, {
                width: 40, height: 40, color: "red", shapeRadius: 20, effectOpacity: 1
            });
            let paints = 0;
            r.startAt(0, 0);
            r.children[0].item.painted.connect(() => ++paints);
            tryCompare(r, "progress", 1);
            tryVerify(() => channel("red", 20, 20) > 245);
            wait(60);
            paints = 0;
            wait(180);
            compare(paints, 0);
            r.width = 220;
            compare(r.centerX, 110);
            compare(r.currentRadius, Math.hypot(220, 40) / 2 + 10);
            compare(r.targetDiameter, r.currentRadius * 2);
            tryVerify(() => channel("red", 213, 20) > 245);
            compare(channel("red", 1, 1), 0);
            r.shapeRadius = 0;
            r.color = "blue";
            r.effectOpacity = 0.5;
            tryVerify(() => channel("blue", 1, 1) > 120);
            verify(channel("blue", 1, 1) < 135);
            r.clear();
            tryVerify(() => channel("blue", 1, 1) === 0);
        }

        function test_resizeDuringExpansionAndFade() {
            const r = createTemporaryObject(rippleComponent, surface, {
                expandDuration: 400, fadeOutDuration: 400
            });
            r.startAt(10, 5);
            tryVerify(() => r.progress > 0.2 && r.progress < 1);
            const progress = r.progress;
            r.width = 200;
            r.height = 80;
            compare(r.progress, progress);
            fuzzyCompare(r.centerX, 10 + 90 * progress, 0.001);
            fuzzyCompare(r.centerY, 5 + 35 * progress, 0.001);
            compare(r.targetDiameter, Math.hypot(200, 80) + 20);
            tryCompare(r, "progress", 1);
            r.finish();
            tryVerify(() => r.alpha > 0 && r.alpha < 1);
            const alpha = r.alpha;
            r.width = 40;
            compare(r.alpha, alpha);
            compare(r.centerX, 20);
            compare(r.currentRadius, Math.hypot(40, 80) / 2 + 10);
            tryCompare(r, "active", false);
            compare(r.targetDiameter, 0);
        }

        function test_releaseBeforeFadeInCompletes() {
            const r = createTemporaryObject(rippleComponent, surface, {
                fadeInDuration: 800, expandDuration: 60, fadeOutDuration: 500
            });
            let peak = 0;
            r.alphaChanged.connect(() => { peak = Math.max(peak, r.alpha); });
            r.startAt(0, 0);
            r.finish();
            r.finish();
            tryCompare(r, "active", false, 1200);
            verify(peak > 0 && peak < 0.3, "unexpected peak alpha: " + peak);
        }

        function test_restartAndDisable() {
            const r = createTemporaryObject(rippleComponent, surface, {
                expandDuration: 80, fadeOutDuration: 300
            });
            r.startAt(15, 12);
            r.finish();
            tryVerify(() => r.progress === 1 && r.alpha < 1);
            r.startAt(80, 32);
            compare(r.centerX, 80);
            compare(r.centerY, 32);
            compare(r.alpha, 0);
            compare(r.progress, 0);
            wait(400);
            verify(r.active);
            compare(r.alpha, 1);
            r.finish();
            r.enabled = false;
            verify(!r.active);
            compare(r.alpha, 0);
            compare(r.progress, 0);
            compare(r.currentRadius, 0);
            r.enabled = true;
            r.startAt(2, 4);
            r.clear();
            r.finish();
            wait(120);
            verify(!r.active);
            compare(r.alpha, 0);
        }

        function test_inkLifetime_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_inkLifetime(data) {
            const r = createTemporaryObject(rippleComponent, surface, {
                color: data.tag === "light" ? "black" : "white", effectOpacity: 1,
                expandDuration: 120, fadeInDuration: 60, fadeOutDuration: 160
            });
            surface.color = data.tag === "light" ? "white" : "black";
            const ink = r.children[0];
            const center = () => capture.pixel(grabImage(capture), r, r.width / 2, r.height / 2).toString();
            const backdrop = surface.color.toString();
            compare(ink.item, null);
            tryCompare(surface, "visible", true);
            tryVerify(() => center() === backdrop);
            r.startAt(60, 24);
            const first = ink.item;
            verify(!!first);
            tryVerify(() => center() === r.color.toString());
            r.finish();
            tryVerify(() => r.alpha > 0 && r.alpha < 1);
            r.startAt(30, 12);
            compare(ink.item, first);
            compare(r.centerX, 30);
            r.enabled = false;
            compare(ink.item, null);
            tryVerify(() => center() === backdrop);
            r.enabled = true;
            r.startAt(60, 24);
            tryVerify(() => center() === r.color.toString());
            r.finish();
            tryCompare(ink, "item", null);
            tryVerify(() => center() === backdrop);
            surface.color = "black";
        }

        function test_replaceInkDuringRestart() {
            const r = createTemporaryObject(rippleComponent, surface, {
                fadeInDuration: 0, expandDuration: 0, fadeOutDuration: 0
            });
            r.startAt(10, 10);
            const replace = () => {
                if (r.progress !== 0) return;
                r.progressChanged.disconnect(replace);
                r.clear();
                r.startAt(20, 20);
            };
            r.progressChanged.connect(replace);
            r.startAt(15, 15);
            verify(r.active);
            compare(r.progress, 1);
            compare(r.alpha, 1);
            r.finish();
            verify(!r.active);
        }

        function test_restartDuringClear() {
            const r = createTemporaryObject(rippleComponent, surface, {
                fadeInDuration: 0, expandDuration: 0, fadeOutDuration: 0
            });
            r.startAt(10, 10);
            const restart = () => { if (!r.active) r.startAt(20, 20); };
            r.progressChanged.connect(restart);
            r.clear();
            r.progressChanged.disconnect(restart);
            verify(r.active);
            compare(r.progress, 1);
            compare(r.alpha, 1);
            r.finish();
            verify(!r.active);
        }

        function test_instantMotion() {
            const r = createTemporaryObject(rippleComponent, surface, {
                fadeInDuration: 0, expandDuration: 0, fadeOutDuration: 0
            });
            r.startAt(5, 10);
            compare(r.progress, 1);
            compare(r.alpha, 1);
            compare(r.centerX, 60);
            compare(r.centerY, 24);
            r.finish();
            verify(!r.active);
            compare(r.alpha, 0);
            let rejected = false;
            try {
                r.targetDiameter = 4;
            } catch (error) {
                rejected = true;
            }
            verify(rejected);
        }
    }
}
