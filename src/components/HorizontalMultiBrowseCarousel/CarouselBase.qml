pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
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
        if (best && !hero && best.largeCount + best.mediumCount + best.smallCount > _count)
            best = fit(0, best.mediumCount);
        return best || one;
    }

    // Snapping uses logical page distances; the keylines below map them to screen
    // coordinates. A free-scrolling strip instead stops at its physical trailing edge.
    readonly property real _step: Math.max(1, _arrangement.large + _gap)
    readonly property real _maxScroll: Math.max(0, _uncontained
        ? _count * _step - _gap - _availWidth : (_count - 1) * _step)
    property real _scrollOffset: 0
    property bool _ready: false

    implicitWidth: Math.max(200, (_preferredWidth > 0 ? _preferredWidth : Appearance.carousel.preferredItemWidth) + _padStart + _padEnd)
    implicitHeight: Appearance.carousel.itemHeight + _padTop + _padBottom
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.List
    clip: true
    LayoutMirroring.childrenInherit: true

    NumberAnimation {
        id: settleAnim
        target: root
        property: "_scrollOffset"
        duration: Appearance.animation.expressiveDefaultSpatial.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.defaultSpatial.curve
        onStopped: root._syncState(false)
    }

    function _syncState(moving) {
        if (!state) return;
        state._scrolling = moving;
        if (_count <= 0) {
            state._currentItem = 0;
            state._offsetFraction = 0;
            return;
        }
        const raw = _scrollOffset / _step;
        const idx = Math.max(0, Math.min(_count - 1, Math.round(raw)));
        state._currentItem = idx;
        state._offsetFraction = Math.max(-0.5, Math.min(0.5, raw - idx));
    }

    function _settle(dest) {
        settleAnim.stop();
        settleAnim.from = _scrollOffset;
        settleAnim.to = Math.max(0, Math.min(_maxScroll, dest));
        if (settleAnim.from === settleAnim.to) {
            _syncState(false);
            return;
        }
        state._scrolling = true;
        settleAnim.start();
    }

    function _positionAt(item) {
        settleAnim.stop();
        _scrollOffset = Math.max(0, Math.min(_maxScroll, item * _step));
        _syncState(false);
    }

    on_ScrollOffsetChanged: _syncState(drag.active || settleAnim.running)
    on_MaxScrollChanged: if (_ready && state) _positionAt(state.currentItem)
    onStateChanged: if (_ready && state) _positionAt(state.currentItem)
    Component.onCompleted: {
        _ready = true;
        _positionAt(state.currentItem);
    }

    Connections {
        target: root.state
        function on_JumpRequested(item, animated) {
            if (!animated || !root.visible) {
                root._positionAt(item);
                return;
            }
            const current = root.state.currentItem;
            if (Math.abs(item - current) >= 3)
                root._positionAt(item > current ? item - 2 : item + 2);
            root._settle(item * root._step);
        }
    }

    // Each page has an ordered row of keylines. At the two bounds, move
    // the compressed items to the opposite side instead of leaving empty space.
    function _keylines(page) {
        const a = _arrangement;
        const compressed = a.mediumCount + a.smallCount;
        const slots = a.largeCount + compressed;
        const center = _mode === "centeredHero" && a.smallCount === 2 && _count >= slots;
        const start = Math.max(0, Math.min(page - (center ? 1 : 0), _count - slots));
        const leading = Math.min(compressed, page - start);
        const widths = [];
        for (let i = 0; i < leading; ++i)
            widths.push(i < leading - a.mediumCount ? a.small : a.medium);
        for (let i = 0; i < a.largeCount; ++i) widths.push(a.large);
        for (let i = leading; i < compressed; ++i)
            widths.push(i < a.mediumCount ? a.medium : a.small);
        const offsets = [0];
        for (let size of widths) offsets.push(offsets[offsets.length - 1] + size + _gap);
        return { start, widths, offsets };
    }

    readonly property real _page: Math.max(0, Math.min(_count - 1, _scrollOffset / _step))
    readonly property var _before: _keylines(Math.floor(_page))
    readonly property var _after: _keylines(Math.ceil(_page))
    function _keylineAt(row, index) {
        const i = index - row.start;
        const anchor = Math.min(Appearance.carousel.anchorSize, _arrangement.large);
        if (i < 0) return { x: i * (anchor + _gap), size: anchor };
        const count = row.widths.length;
        if (i >= count) return { x: row.offsets[count] + (i - count) * (anchor + _gap), size: anchor };
        return { x: row.offsets[i], size: row.widths[i] };
    }
    function _itemMetrics(index) {
        const a = _arrangement;
        if (_uncontained) {
            return { x: index * _step - _scrollOffset, visibleWidth: a.large,
                     maxWidth: a.large, minWidth: a.large };
        }
        const before = _keylineAt(_before, index);
        const after = _keylineAt(_after, index);
        const fraction = _page - Math.floor(_page);
        return {
            x: before.x + (after.x - before.x) * fraction,
            visibleWidth: before.size + (after.size - before.size) * fraction,
            maxWidth: a.large, minWidth: a.small || a.medium || a.large
        };
    }

    DragHandler {
        id: drag
        target: null
        enabled: root.enabled && root.userScrollEnabled && root._count > 1
        yAxis.enabled: false
        property real startScroll: 0
        property int startIndex: 0
        onActiveChanged: {
            if (active) {
                settleAnim.stop();
                startScroll = root._scrollOffset;
                startIndex = Math.round(startScroll / root._step);
                root._syncState(true);
            } else {
                const vx = (root._rtl ? 1 : -1) * centroid.velocity.x;
                if (root.flingBehavior === CarouselDefaults.noSnapFlingBehavior) {
                    root._settle(root._scrollOffset + vx * 0.18);
                } else if (root.flingBehavior === CarouselDefaults.multiBrowseFlingBehavior) {
                    const deltaPages = Math.round((root._scrollOffset - startScroll + vx * 0.18) / root._step);
                    root._settle((startIndex + deltaPages) * root._step);
                } else {
                    // singleAdvanceFlingBehavior (default for MultiBrowse & CenteredHero)
                    let stepDir = 0;
                    const moved = root._scrollOffset - startScroll;
                    if (Math.abs(vx) > 250) stepDir = vx > 0 ? 1 : -1;
                    else if (Math.abs(moved) > root._step * 0.25) stepDir = moved > 0 ? 1 : -1;
                    root._settle((startIndex + stepDir) * root._step);
                }
            }
        }
        onActiveTranslationChanged: {
            if (!active) return;
            const dx = (root._rtl ? 1 : -1) * activeTranslation.x;
            root._scrollOffset = Math.max(0, Math.min(root._maxScroll, startScroll + dx));
        }
    }

    WheelHandler {
        enabled: root.enabled && root.userScrollEnabled && root._count > 1
        onWheel: event => {
            const raw = event.angleDelta.x || event.angleDelta.y;
            if (!raw) return;
            event.accepted = true;
            const dir = raw < 0 ? 1 : -1;
            if (root.flingBehavior === CarouselDefaults.noSnapFlingBehavior) {
                settleAnim.stop();
                root._scrollOffset = Math.max(0, Math.min(root._maxScroll, root._scrollOffset + dir * 48));
                root._syncState(false);
            } else {
                const next = Math.max(0, Math.min(root._count - 1, root.state.currentItem + dir));
                root.state.animateScrollToItem(next);
            }
        }
    }

    Keys.onPressed: event => {
        if (!root.enabled || !root.userScrollEnabled || root._count <= 0) return;
        const forward = event.key === (root._rtl ? Qt.Key_Left : Qt.Key_Right);
        const backward = event.key === (root._rtl ? Qt.Key_Right : Qt.Key_Left);
        if (forward || backward) {
            event.accepted = true;
            root.state.animateScrollToItem(root.state.currentItem + (forward ? 1 : -1));
        } else if (event.key === Qt.Key_Home) {
            event.accepted = true;
            root.state.animateScrollToItem(0);
        } else if (event.key === Qt.Key_End) {
            event.accepted = true;
            root.state.animateScrollToItem(root._count - 1);
        }
    }

    Item {
        id: stage
        x: root._rtl ? root._padEnd : root._padStart
        y: root._padTop
        width: root._availWidth
        height: root._availHeight
        clip: true

        Repeater {
            model: root._count
            delegate: Item {
                id: slot
                required property int index
                readonly property var metrics: root._itemMetrics(index)
                readonly property real visibleWidth: Math.max(0, metrics.visibleWidth)
                readonly property real fullWidth: Math.max(1, metrics.maxWidth)
                readonly property bool onScreen: metrics.x + visibleWidth > 0 && metrics.x < stage.width
                clip: true

                visible: onScreen && visibleWidth > 0.5
                x: root._rtl ? stage.width - metrics.x - visibleWidth : metrics.x
                y: 0
                width: visibleWidth
                height: stage.height

                readonly property QtObject carouselItemDrawInfo: QtObject {
                    readonly property real size: slot.visibleWidth
                    readonly property real minSize: slot.metrics.minWidth
                    readonly property real maxSize: slot.fullWidth
                    readonly property rect maskRect: Qt.rect(
                        (slot.fullWidth - slot.visibleWidth) / 2, 0,
                        slot.visibleWidth, slot.height)
                }

                Loader {
                    active: slot.onScreen
                    sourceComponent: root.content
                    width: slot.fullWidth
                    height: slot.height
                    x: (slot.visibleWidth - slot.fullWidth) / 2
                    readonly property int itemIndex: slot.index
                    readonly property QtObject carouselItemDrawInfo: slot.carouselItemDrawInfo
                }
            }
        }
    }
}
