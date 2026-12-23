import QtQuick

// Shared thumb positioning math for horizontal, vertical, and range sliders.
QtObject {
    function fractionPosition(axisLen, corner, ticks, frac) {
        const hasTicks = ticks && ticks.length > 0;
        const onEdge = hasTicks && (frac === ticks[0] || frac === ticks[ticks.length - 1]);
        if (hasTicks && !onEdge) {
            return Math.max(0, axisLen - corner * 2) * frac + corner;
        }
        return axisLen * frac;
    }

    function formatValue(val, steps) {
        if (steps > 0 || Math.abs(val - Math.round(val)) < 1e-4) {
            return String(Math.round(val));
        }
        return Number(val).toFixed(1).replace(/\.0$/, "");
    }
}
