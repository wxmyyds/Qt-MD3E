import QtQuick

QtObject {
    // Evaluates a cubic Bézier easing y(x) for x in [0, 1].
    function cubicBezier(x, x1, y1, x2, y2) {
        if (x <= 0) return 0;
        if (x >= 1) return 1;
        let t = x;
        for (let i = 0; i < 6; ++i) {
            const u = 1 - t;
            const bx = 3 * u * u * t * x1 + 3 * u * t * t * x2 + t * t * t - x;
            const dx = 3 * u * u * x1 + 6 * u * t * (x2 - x1) + 3 * t * t * (1 - x2);
            if (Math.abs(bx) < 1e-5 || Math.abs(dx) < 1e-6) break;
            t = Math.max(0, Math.min(1, t - bx / dx));
        }
        const u = 1 - t;
        return 3 * u * u * t * y1 + 3 * u * t * t * y2 + t * t * t;
    }

    function standard(t) { return cubicBezier(t, 0.2, 0.0, 0.0, 1.0); }
    function emphasizedAccel(t) { return cubicBezier(t, 0.3, 0.0, 0.8, 0.15); }
    function emphasizedDecel(t) { return cubicBezier(t, 0.05, 0.7, 0.1, 1.0); }

    function segmentEase(ms, delay, dur, easeFn) {
        if (ms <= delay) return 0;
        if (ms >= delay + dur) return 1;
        return easeFn((ms - delay) / dur);
    }

    // Indeterminate linear 2-bar cycle (1750ms): returns [tail1, head1, tail2, head2].
    function linearIndeterminateFractions(cycleMs, drawSecond) {
        const t = ((cycleMs % 1750) + 1750) % 1750;
        const h1 = segmentEase(t, 0, 1000, emphasizedAccel);
        const t1 = segmentEase(t, 250, 1000, emphasizedAccel);
        const h2 = drawSecond ? segmentEase(t, 650, 850, emphasizedAccel) : 0;
        const t2 = drawSecond ? segmentEase(t, 900, 850, emphasizedAccel) : 0;
        return [t1, h1, t2, h2];
    }

    // Indeterminate circular 6000ms cycle: returns { sweep, rotation }.
    // Sweep oscillates 0.10 <-> 0.87; rotation combines 1080 deg linear + 4x90 deg steps.
    function circularIndeterminateState(cycleMs) {
        const t = ((cycleMs % 6000) + 6000) % 6000;
        const sweep = t < 3000
            ? 0.10 + (0.87 - 0.10) * standard(t / 3000)
            : 0.87 - (0.87 - 0.10) * (t - 3000) / 3000;
        const stepIdx = Math.floor(t / 1500);
        const stepLocal = t - stepIdx * 1500;
        const additional = stepIdx * 90 + 90 * Math.min(1, emphasizedDecel(Math.min(1, stepLocal / 300)));
        const global = (t / 6000) * 1080;
        return { sweep: sweep, rotation: (global + additional) % 360 };
    }
}
