import QtQuick

QtObject {
    function fractionPosition(length, corner, ticks, fraction) {
        if (!ticks.length || fraction <= 0 || fraction >= 1 || length <= 2 * corner)
            return length * fraction;
        return corner + (length - 2 * corner) * fraction;
    }

    function valueAt(state, position, length, corner) {
        const ticks = state.tickFractions;
        let fraction = length > 0 ? position / length : 0;
        if (ticks.length && length > 2 * corner)
            fraction = (position - corner) / (length - 2 * corner);
        const range = state.trackRange;
        return state._snap(range.x + (range.y - range.x) * fraction, range.x, range.y);
    }

    function formatValue(value, steps) {
        return steps > 0 ? String(Number(value.toPrecision(10))) : String(Number(value.toFixed(1)));
    }
}
