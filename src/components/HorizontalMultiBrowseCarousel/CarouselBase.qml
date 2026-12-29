pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Theme

FocusScope {
    id: root

    required property CarouselState state
    required property Component content
    required property real _preferredWidth
    property real itemSpacing: CarouselDefaults.itemSpacing
    property string flingBehavior: CarouselDefaults.singleAdvanceFlingBehavior
    property bool userScrollEnabled: true
    property real _minSmallWidth: CarouselDefaults.minSmallItemSize
    property real _maxSmallWidth: CarouselDefaults.maxSmallItemSize
    property var contentPadding: CarouselDefaults.contentPadding
    property string _mode: "multiBrowse" // "multiBrowse" | "uncontained" | "centeredHero"

    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property int _count: state ? state._count : 0
    readonly property real _padStart: contentPadding?.start ?? 0
    readonly property real _padEnd: contentPadding?.end ?? 0
    readonly property real _padTop: contentPadding?.top ?? 0
    readonly property real _padBottom: contentPadding?.bottom ?? 0
    readonly property real _availWidth: Math.max(0, width - _padStart - _padEnd)
    readonly property real _availHeight: Math.max(0, height - _padTop - _padBottom)

    readonly property real _gap: Math.max(0, itemSpacing)
    readonly property bool _uncontained: _mode === "uncontained"
    readonly property var _arrangement: {
        const width = _availWidth;
        const target = _preferredWidth > 0 ? Math.min(width, _preferredWidth) : width;
        const one = { large: Math.max(1, width), medium: 0, small: 0,
                      largeCount: 1, mediumCount: 0, smallCount: 0 };
        if (!width) return one;
        if (_uncontained) {
            const size = Math.max(1, Math.min(width, _preferredWidth));
            return { large: size, medium: 0, small: 0, largeCount: Math.max(1, Math.floor((width + _gap) / (size + _gap))),
                     mediumCount: 0, smallCount: 0 };
        }
        if (_count <= 1) return one;
        const hero = _mode === "centeredHero";
        const min = Math.max(1, _minSmallWidth);
        const max = Math.max(min, _maxSmallWidth);
        let smallCount = hero && _count >= 3 ? 2 : 1;
        if (width < min * (hero ? smallCount + 1.25 : 2)) smallCount = 0;
        const smallTarget = Math.max(min, Math.min(max, target / 3));
        const mediumTarget = (target + smallTarget) / 2;
        const reserve = hero ? smallCount * min : smallCount * max + mediumTarget;
        const maxLarge = Math.min(_count, Math.ceil(width / target));
        const minLarge = Math.min(maxLarge, Math.max(1, Math.floor((width - reserve) / target)));

        // Distribute the available space in priority order. Small items flex to their
        // bounds, then medium items can absorb up to 10% before large items resize.
        function fit(smallCount, maxMedium) {
            let best = null, priority = 0;
            for (let l = maxLarge; l >= minLarge; --l) {
                for (let m = maxMedium; m >= 0; --m) {
                    if (l + m + smallCount > _count) continue;
                    ++priority;
                    const space = width - (l + m + smallCount - 1) * _gap;
                    const small = smallCount ? Math.max(min, Math.min(max,
                        (space - l * target - m * mediumTarget) / smallCount)) : 0;
                    let large = (space - (smallCount + m / 2) * small) / (l + m / 2);
                    let medium = m ? (large + small) / 2 : 0;
                    if (m) {
                        const flex = medium * 0.1;
                        const adjustment = Math.max(-flex, Math.min(flex, (target - large) * l));
                        medium -= adjustment;
                        large += adjustment / l;
                    }
                    if (large <= small || (m && (medium >= large || medium <= small))) continue;
                    const cost = priority * Math.abs(large - target);
                    if (!best || cost < best.cost)
                        best = { cost, large, medium, small, largeCount: l, mediumCount: m, smallCount };
                }
            }
            return best;
        }
        let best = fit(smallCount, hero ? 0 : 1);
        if (!best && smallCount) best = fit(0, hero ? 0 : 1);
        return best || one;
    }

    // Each edge step trades one preview for a full item. Its travel is the
    // difference in their widths, not another full page. Cache these few rows
    // for the whole gesture; the middle of the strip repeats a single row.
    readonly property real _step: Math.max(1, _arrangement.large + _gap)
    readonly property real _maxScroll: Math.max(0, _count * _step - _gap - _availWidth)
    readonly property var _layout: {
        const a = _arrangement;
        const previews = [];
        for (let i = 0; i < a.smallCount; ++i) previews.push(a.small);
        if (a.mediumCount) previews.push(a.medium);
        const slots = a.largeCount + previews.length;
        const center = _mode === "centeredHero" && previews.length === 2 ? 1 : 0;
        const rows = [];
        let shift = 0;
        for (let leading = 0; leading <= previews.length; ++leading) {
            const widths = previews.slice(0, leading);
            for (let i = 0; i < a.largeCount; ++i) widths.push(a.large);
            for (let i = previews.length - 1; i >= leading; --i) widths.push(previews[i]);
            const x = [0];
            for (const w of widths) x.push(x[x.length - 1] + w + _gap);
            rows.push({ x, widths, shift });
            if (leading < previews.length) shift += a.large - previews[leading];
        }
        const run = Math.max(0, _count - slots);
        return { slots, rows, center, run, last: _uncontained ? Math.ceil(_maxScroll / _step) : run + previews.length };
    }
    readonly property bool _free: flingBehavior === CarouselDefaults.noSnapFlingBehavior
    readonly property real _scrollOffset: _clamp(_rtl ? _maxScroll - view.contentX : view.contentX)
    // Publish the two interpolation rows and their coordinates together. A
    // resize or count change must not sample the old page in the new rows.
    readonly property var _frame: {
        const l = _layout;
        const page = _pageAt(_scrollOffset);
        const stop = Math.floor(page);
        const first = Math.max(0, Math.min(l.run, stop - l.center));
        const row = stop - first;
        const shift = row < l.center || first === l.run;
        return { page, first, fraction: page - stop, before: l.rows[row],
                 after: l.rows[shift ? row + 1 : row], advance: shift ? 0 : 1 };
    }
    readonly property real _page: _frame.page
    readonly property bool _interactive: enabled && userScrollEnabled && _maxScroll > 0
    property bool _ready: false
    property bool _gesturing: false
    property int _requested: -1
    property int _navigationReason: Qt.OtherFocusReason

    implicitWidth: Math.max(200, (_preferredWidth > 0 ? _preferredWidth : Appearance.carousel.preferredItemWidth) + _padStart + _padEnd)
    implicitHeight: Appearance.carousel.itemHeight + _padTop + _padBottom
    // Pointer presses focus the delegate itself, not the tab entry point.
    focusPolicy: Qt.TabFocus
    Accessible.role: Accessible.List
    clip: true
    LayoutMirroring.childrenInherit: true

    function _clamp(value) {
        return Math.max(0, Math.min(_maxScroll, value));
    }
    function _offsetAt(stop) {
        const a = _layout;
        if (stop <= 0) return 0;
        if (stop >= a.last) return _maxScroll;
        if (_uncontained) return stop * _step;
        const first = Math.max(0, Math.min(a.run, stop - a.center));
        return first * _step + a.rows[stop - first].shift;
    }
    function _pageAt(offset) {
        const a = _layout;
        if (offset <= 0) return 0;
        if (offset >= _maxScroll) return a.last;
        if (_uncontained) {
            const lastStart = (a.last - 1) * _step;
            return offset < lastStart ? offset / _step : a.last - 1 + (offset - lastStart) / (_maxScroll - lastStart);
        }
        const middle = a.rows[a.center].shift;
        const relative = (offset - middle) / _step;
        if (relative >= 0 && relative < a.run) return a.center + relative;
        const start = relative < 0 ? 0 : a.run + a.center;
        for (let i = start; i < a.last; ++i) {
            const next = _offsetAt(i + 1);
            if (offset < next) {
                const previous = _offsetAt(i);
                return i + (offset - previous) / (next - previous);
            }
        }
        return a.last;
    }
    // Several full items can share the last unshifted row. Keep the requested
    // selection for direct navigation, but never add empty travel between them.
    function _stopForItem(item) {
        const a = _layout;
        const tail = Math.min(a.run + a.center, Math.max(0, a.last - 1));
        return Math.max(0, Math.min(item, tail), item - (_count - 1 - a.last));
    }
    function _itemAt(stop) {
        const a = _layout;
        if (_requested >= 0 && _requested < _count && _stopForItem(_requested) === stop) return _requested;
        if (stop <= 0) return 0;
        return stop > a.run + a.center || stop === a.last ? stop + _count - 1 - a.last : stop;
    }
    function _line(row, i) {
        const anchor = Math.min(Appearance.carousel.anchorSize, _arrangement.large);
        if (i < 0) return { x: i * (anchor + _gap), size: anchor };
        const n = row.widths.length;
        if (i >= n) return { x: row.x[n] + (i - n) * (anchor + _gap), size: anchor };
        return { x: row.x[i], size: row.widths[i] };
    }
    function _itemMetrics(index) {
        if (_uncontained) return { x: index * _step - _scrollOffset, visibleWidth: _arrangement.large };
        const frame = _frame;
        const i = index - frame.first;
        const before = _line(frame.before, i);
        if (frame.fraction === 0) return { x: before.x, visibleWidth: before.size };
        const after = _line(frame.after, i - frame.advance);
        return { x: before.x + (after.x - before.x) * frame.fraction,
                 visibleWidth: before.size + (after.size - before.size) * frame.fraction };
    }

    function _syncState() {
        if (!_ready || !state) return;
        const stop = Math.round(_page);
        state._currentItem = _count ? _itemAt(stop) : 0;
        state._offsetFraction = _page - stop;
        state._scrolling = _gesturing || snap.running || wheelEnd.running;
        if (!state._scrolling) {
            const reason = _navigationReason;
            _navigationReason = Qt.OtherFocusReason;
            _focusCurrentItem(reason);
        }
    }
    function _focusCurrentItem(reason) {
        if (!activeFocus || Window.window?.activeFocusItem !== root) return;
        const slot = delegates.itemAt(state.currentItem - stage.windowStart);
        if (!slot?.enabled) return;
        // A delegate may contain a nested control, or no tab stop at all.
        // Never follow the focus chain out of the requested item.
        const target = slot.nextItemInFocusChain(true);
        for (let item = target; item; item = item.parent) {
            if (item === slot) {
                target.forceActiveFocus(reason);
                return;
            }
        }
    }
    function _setOffset(value) {
        const bounded = _clamp(value);
        view.contentX = _rtl ? _maxScroll - bounded : bounded;
    }
    function _interrupt(retarget = false) {
        _gesturing = false;
        wheelEnd.stop();
        if (!retarget) snap.stop();
        if (view.flicking) view.cancelFlick();
    }
    function _positionAt(item, animated = false) {
        const stop = _stopForItem(item);
        const jump = Math.abs(stop - _page) > 3;
        _interrupt(animated && visible && !jump);
        _requested = item;
        if (animated && visible && jump)
            _setOffset(_offsetAt(stop + (stop > _page ? -2 : 2)));
        _settle(_offsetAt(stop), snap.running ? snap.speed : 0, animated && visible);
    }
    function _settle(destination, velocity = 0, animated = true) {
        snap.destination = _clamp(destination);
        const distance = snap.destination - _scrollOffset;
        if (!animated || Math.abs(distance) < 0.25) {
            snap.stop();
            _setOffset(snap.destination);
        } else {
            // Keep the release velocity but never overshoot a snap point.
            snap.speed = Math.sign(distance) * Math.min(Math.max(0, Math.sign(distance) * velocity),
                                                       Math.abs(distance) * snap.frequency);
            if (!snap.running) snap.start();
        }
        _syncState();
    }
    function _advance(steps, byPixel = false) {
        const base = snap.running ? snap.destination : _scrollOffset;
        _interrupt(true);
        _requested = -1;
        const target = byPixel ? base + steps : _offsetAt(Math.round(_pageAt(base)) + steps);
        _settle(target, snap.running ? snap.speed : 0);
    }
    function _reset() {
        if (!_ready || !state) return;
        _positionAt(state.currentItem);
    }
    onActiveFocusChanged: if (_ready && state && !state.isScrollInProgress) _focusCurrentItem(Qt.TabFocusReason)
    on_PageChanged: if (_gesturing) _syncState()
    on_LayoutChanged: _reset()
    on_RtlChanged: _reset()
    onStateChanged: _reset()
    on_InteractiveChanged: if (!_interactive && (_gesturing || wheelEnd.running || snap.running)) _reset()
    Component.onCompleted: { _ready = true; _reset(); }
    Connections {
        target: root.state
        function on_JumpRequested(item, animated) { root._positionAt(item, animated); }
    }

    // Exact critically damped spring solution. Retargeting preserves the current
    // position and velocity, independent of the display refresh rate.
    FrameAnimation {
        id: snap
        property real destination: 0
        property real speed: 0
        readonly property real frequency: Math.sqrt(Appearance.carousel.snapStiffness)
        onTriggered: {
            const t = frameTime;
            const delta = root._scrollOffset - destination;
            const c = speed + frequency * delta;
            const decay = Math.exp(-frequency * t);
            const remaining = (delta + c * t) * decay;
            speed = (speed - frequency * c * t) * decay;
            if (Math.abs(remaining) < 0.25) {
                stop();
                root._setOffset(destination);
            } else {
                root._setOffset(destination + remaining);
            }
            root._syncState();
        }
    }
    Timer {
        id: wheelEnd
        interval: Appearance.carousel.wheelSettleDelay
        onTriggered: {
            if (!root._free) root._settle(root._offsetAt(Math.round(root._page)));
            else root._syncState();
        }
    }
    function _wheel(event) {
        const horizontal = event.pixelDelta.x || (!event.pixelDelta.y && event.angleDelta.x);
        const sign = horizontal && _rtl ? 1 : -1;
        const pixels = horizontal ? event.pixelDelta.x : event.pixelDelta.y;
        const angle = horizontal ? event.angleDelta.x : event.angleDelta.y;
        event.accepted = !!(pixels || angle);
        if (event.accepted) _navigationReason = Qt.MouseFocusReason;
        if (pixels) {
            _interrupt();
            _requested = -1;
            wheelEnd.restart();
            _setOffset(_scrollOffset + sign * pixels);
            _syncState();
        } else if (angle) {
            const notches = sign * angle / 120;
            if (_free) {
                _advance(notches * Qt.styleHints.wheelScrollLines * Appearance.carousel.wheelLineHeight, true);
            } else {
                view.remainder += notches;
                const steps = Math.trunc(view.remainder);
                view.remainder -= steps;
                if (steps) _advance(steps);
            }
        }
    }

    Keys.onPressed: event => {
        if (!root.visible || !root.userScrollEnabled || root._count < 2) return;
        const forward = event.key === (root._rtl ? Qt.Key_Left : Qt.Key_Right);
        const backward = event.key === (root._rtl ? Qt.Key_Right : Qt.Key_Left);
        if (!forward && !backward && event.key !== Qt.Key_Home && event.key !== Qt.Key_End) return;
        event.accepted = true;

        // Keys navigate items, not physical stops. Release the old action while
        // moving, even if it will remain visible as a preview at the new stop.
        let from = snap.running && root._requested >= 0 ? root._requested : root.state.currentItem;
        for (let i = 0; i < delegates.count; ++i) {
            const slot = delegates.itemAt(i);
            if (!slot.activeFocus) continue;
            from = slot.itemIndex;
            slot.focus = false;
            break;
        }
        const target = event.key === Qt.Key_Home ? 0 : event.key === Qt.Key_End ? root._count - 1
            : from + (forward ? 1 : -1);
        root._navigationReason = Qt.TabFocusReason;
        root.state.animateScrollToItem(target);
    }

    Flickable {
        id: view
        x: root._rtl ? root._padEnd : root._padStart
        y: root._padTop
        width: root._availWidth
        height: root._availHeight
        contentWidth: width + root._maxScroll
        contentHeight: height
        clip: true
        interactive: root._interactive
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.StopAtBounds
        synchronousDrag: true
        maximumFlickVelocity: Appearance.carousel.maxFlickPagesPerSecond * root._step
        flickDeceleration: Appearance.carousel.decelerationPagesPerSecondSquared * root._step
        property real remainder: 0
        property real releaseX: 0
        onDragStarted: {
            snap.stop();
            wheelEnd.stop();
            root._requested = -1;
            root._navigationReason = Qt.MouseFocusReason;
            root._gesturing = true;
            root._syncState();
        }
        onDragEnded: releaseX = contentX
        property real previousSpeed: 0
        onFlickStarted: previousSpeed = 0
        onHorizontalVelocityChanged: {
            if (!root._gesturing || !flicking || root.flingBehavior !== CarouselDefaults.multiBrowseFlingBehavior) return;
            // Let Flickable decay naturally until the final item. Hand off to
            // the spring before velocity reaches zero to avoid a second start.
            const speed = Math.abs(horizontalVelocity);
            const decaying = speed < previousSpeed;
            previousSpeed = speed;
            if (!decaying || !speed) return;
            const velocity = root._rtl ? -horizontalVelocity : horizontalVelocity;
            const end = root._clamp(root._scrollOffset + velocity * speed / (2 * flickDeceleration));
            const destination = root._offsetAt(Math.round(root._pageAt(end)));
            const travel = destination - root._scrollOffset;
            if (travel * velocity <= 0 || Math.abs(travel) > root._step) return;
            root._interrupt();
            root._settle(destination, velocity);
        }
        onContentXChanged: {
            if (!root._gesturing || !flicking || contentX === releaseX
                    || root.flingBehavior !== CarouselDefaults.singleAdvanceFlingBehavior) return;
            // Limit only the kinetic part of the gesture, starting at release.
            const release = root._pageAt(root._rtl ? root._maxScroll - releaseX : releaseX);
            const forward = root._rtl ? contentX < releaseX : contentX > releaseX;
            const stop = forward ? Math.floor(release) + 1 : Math.ceil(release) - 1;
            const velocity = (root._rtl ? -1 : 1) * horizontalVelocity;
            root._interrupt();
            root._settle(root._offsetAt(stop), velocity);
        }
        onMovementEnded: {
            if (!root._gesturing) return;
            root._gesturing = false;
            if (root._free) root._syncState();
            else root._settle(root._offsetAt(Math.round(root._page)));
        }

        Item {
            id: stage
            // Flickable owns the physical scroll. Keylines provide all visual
            // translation, including the compressed ends of the viewport.
            x: view.contentX
            width: view.width
            height: view.height
            PointHandler {
                property bool interrupted: false
                onActiveChanged: {
                    if (active) {
                        interrupted = snap.running;
                        if (interrupted) {
                            root._navigationReason = Qt.MouseFocusReason;
                            root._interrupt();
                            root._syncState();
                        }
                    } else if (interrupted && !root._gesturing && !root._free) {
                        root._settle(root._offsetAt(Math.round(root._page)));
                    }
                }
            }
            WheelHandler {
                target: null
                enabled: root._interactive
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => root._wheel(event)
            }
            WheelHandler {
                target: null
                orientation: Qt.Horizontal
                enabled: root._interactive
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => root._wheel(event)
            }

            // Keep two neighbours on either side. Retain the same delegate for
            // every overlapping index as the window moves, including on reverse.
            ListModel { id: windowItems }
            readonly property int firstIndex: root._frame.first
            readonly property int windowSize: Math.min(root._count, root._layout.slots + 4)
            readonly property int windowStart: Math.max(0, Math.min(firstIndex - 2, root._count - windowSize))
            function updateWindow() {
                const start = windowStart, end = start + windowSize;
                while (windowItems.count && windowItems.get(0).itemIndex < start) windowItems.remove(0);
                while (windowItems.count && windowItems.get(windowItems.count - 1).itemIndex >= end)
                    windowItems.remove(windowItems.count - 1);
                while (windowItems.count && windowItems.get(0).itemIndex > start)
                    windowItems.insert(0, { itemIndex: windowItems.get(0).itemIndex - 1 });
                while (windowItems.count < windowSize) windowItems.append({ itemIndex: start + windowItems.count });
            }
            onWindowStartChanged: updateWindow()
            onWindowSizeChanged: updateWindow()
            Component.onCompleted: updateWindow()
            Repeater {
                id: delegates
                model: windowItems
                delegate: FocusScope {
                    id: slot
                    required property int itemIndex
                    readonly property var metrics: root._itemMetrics(itemIndex)
                    readonly property real fullWidth: root._arrangement.large
                    width: metrics.visibleWidth
                    height: stage.height
                    x: root._rtl ? stage.width - metrics.x - width : metrics.x
                    visible: height > 0 && Math.min(metrics.x + width, stage.width) > Math.max(metrics.x, 0)
                    // Hiding a cached Qt Quick item alone does not release keyboard focus.
                    enabled: visible
                    clip: true
                    Loader {
                        width: slot.fullWidth
                        height: slot.height
                        x: (slot.width - width) / 2
                        readonly property int itemIndex: slot.itemIndex
                        readonly property QtObject carouselItemDrawInfo: QtObject {
                            readonly property real size: slot.width
                            readonly property real minSize: root._arrangement.small || root._arrangement.medium || slot.fullWidth
                            readonly property real maxSize: slot.fullWidth
                            readonly property rect maskRect: Qt.rect((slot.fullWidth - slot.width) / 2, 0, slot.width, slot.height)
                        }
                        sourceComponent: root.content
                    }
                }
            }
        }
    }
}
