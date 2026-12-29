import QtQuick
import MD3E.Theme

QtObject {
    id: provider

    property var _position: MenuAnchorPosition.Below
    property point _offset: Qt.point(0, 0)
    readonly property point transformOrigin: _origin
    property point _origin: Qt.point(0.5, 0.5)
    property real _horizontalMargin: Appearance.menu.edge

    // Test candidates in priority order. Only the last one may be clamped.
    function _fit(candidates, delta, window, extent, margin) {
        const limit = window - extent - margin;
        if (limit <= margin) return Math.round((window - extent) / 2);
        for (let i = 0; i < candidates.length; ++i) {
            const value = Math.round(candidates[i]) + delta;
            if (value >= margin && value <= limit) return value;
            if (i === candidates.length - 1) return Math.max(margin, Math.min(value, limit));
        }
        return 0;
    }

    function _pivot(start, end, origin, extent) {
        if (origin >= end) return 0;
        if (origin + extent <= start) return 1;
        if (extent <= 0) return 0;
        const center = Math.floor((Math.max(start, origin) + Math.min(end, origin + extent)) / 2);
        return (center - origin) / extent;
    }

    function calculatePosition(anchorBounds, windowSize, layoutDirection, popupContentSize) {
        const position = _position;
        const rtl = layoutDirection === Qt.RightToLeft;
        const w = popupContentSize.width, h = popupContentSize.height;
        const left = anchorBounds.x, right = left + anchorBounds.width;
        const top = anchorBounds.y, bottom = top + anchorBounds.height;
        let xs, ys;
        if (typeof position === "object") {
            const scope = { anchorBounds, windowSize, layoutDirection, menuSize: popupContentSize };
            xs = position.xCandidates(scope);
            ys = position.yCandidates(scope);
        } else {
            if (position === MenuAnchorPosition.Above || position === MenuAnchorPosition.Below) {
                xs = rtl ? [right - w, left] : [left, right - w];
                ys = position === MenuAnchorPosition.Above ? [top - h, bottom] : [bottom, top - h];
                ys.push(top - Math.round(h / 2));
            } else {
                const toLeft = position === MenuAnchorPosition.Left
                    || position === (rtl ? MenuAnchorPosition.End : MenuAnchorPosition.Start);
                xs = toLeft ? [left - w, right] : [right, left - w];
                ys = [top, bottom - h];
            }
            xs.push(left + right < windowSize.width ? 0 : windowSize.width - w);
            ys.push(top + bottom < windowSize.height ? 0 : windowSize.height - h);
        }
        const x = _fit(xs, Math.round(_offset.x) * (rtl ? -1 : 1), windowSize.width, w, _horizontalMargin);
        const y = _fit(ys, Math.round(_offset.y), windowSize.height, h, Appearance.menu.verticalMargin);
        _origin = Qt.point(_pivot(left, right, x, w), _pivot(top, bottom, y, h));
        return Qt.point(x, y);
    }
}
