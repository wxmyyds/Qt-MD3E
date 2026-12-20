import QtQuick
import MD3E.Theme

Rectangle {
    id: root

    required property var model
    required property Component delegate
    property string layout: "multiBrowse"
    property int currentIndex: 0
    property real preferredItemWidth: Appearance.carousel.preferredItemWidth
    property real itemSpacing: geometry.vertical ? Appearance.carousel.pageSpacing : Appearance.carousel.spacing
    property real padding: Appearance.carousel.padding
    property real verticalPadding: Appearance.carousel.verticalPadding
    property bool reducedMotion: false
    property bool outlined: false
    property color containerColor: Theme.colors.surface
    property color outlineColor: Theme.colors.outline
    property color focusIndicatorColor: Theme.colors.secondary
    property color stateLayerColor: Theme.colors.onSurface
    property color rippleColor: stateLayerColor
    property color shadowColor: Theme.colors.shadow
    readonly property bool rtl: LayoutMirroring.enabled || Qt.application.layoutDirection === Qt.RightToLeft
    readonly property int count: Array.isArray(model) ? model.length : 0
    readonly property bool valid: Array.isArray(model) && !!delegate && preferredItemWidth > 0 && itemSpacing >= 0
        && padding >= 0 && verticalPadding >= 0
        && ["multiBrowse", "uncontained", "uncontainedMultiAspectRatio", "hero", "centerAlignedHero", "fullScreen"].includes(layout)
        && (!geometry.vertical || (height > width && width < 840))
        && model.every(entry => entry && typeof entry.text === "string" && entry.text.trim().length > 0
            && (!geometry.mixed || (typeof entry.aspectRatio === "number" && entry.aspectRatio >= 9/16 && entry.aspectRatio <= 16/9)))
    readonly property real offset: motion.position
    readonly property bool moving: drag.active || slide.running
    signal activated(int index)

    implicitWidth: preferredItemWidth + 2 * padding
    implicitHeight: geometry.vertical ? implicitWidth * 16 / 9 : Appearance.carousel.itemHeight + 2 * verticalPadding
    color: Theme.colors.surface
    clip: true
    Accessible.role: Accessible.Grouping
    Accessible.name: qsTr("Carousel")

    CarouselLayout { id: geometry; view: root }
    QtObject {
        id: motion
        property real position: 0
        property real origin: 0
        property int startIndex: 0
        property bool updating: false
        property bool ready: false
        function select(index) {
            updating = true;
            root.currentIndex = index;
            updating = false;
        }
        function move(destination, animate) {
            slide.stop();
            if (!animate || root.reducedMotion || Math.abs(destination - position) < 0.5) {
                position = destination;
                return;
            }
            slide.to = destination;
            slide.start();
        }
        function align(animate) {
            if (!ready)
                return;
            const i = Math.min(root.count - 1, Math.max(0, root.currentIndex));
            if (i !== root.currentIndex)
                select(i);
            move(geometry.count ? geometry.stop(i) : 0, animate);
        }
        function refresh() { align(false); }
        function settle(speed) {
            const projected = Math.max(0, Math.min(geometry.maximum, position + speed * 0.15));
            if (geometry.free) {
                select(geometry.nearest(projected));
                move(projected, true);
                return;
            }
            let i = geometry.nearest(projected);
            if (!geometry.browse) {
                const delta = position - origin;
                if (Math.abs(delta) > geometry.step / 4)
                    i = startIndex + Math.sign(delta);
                i = Math.max(startIndex - 1, Math.min(startIndex + 1, i));
            }
            root.positionViewAtIndex(Math.max(0, Math.min(root.count - 1, i)));
        }
    }
    NumberAnimation {
        id: slide
        target: motion
        property: "position"
        duration: Appearance.carousel.snapDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.curves.emphasizedDecel
    }
    Component.onCompleted: { motion.ready = true; motion.refresh(); }
    onCurrentIndexChanged: if (!motion.updating) motion.align(true)
    onModelChanged: Qt.callLater(motion.refresh)
    onVisibleChanged: if (!visible) motion.refresh()
    onEnabledChanged: if (!enabled) motion.refresh()
    Connections {
        target: geometry
        function onTrackChanged() { Qt.callLater(motion.refresh); }
        function onExtentChanged() { Qt.callLater(motion.refresh); }
    }
    function positionViewAtIndex(index) {
        if (!Number.isInteger(index) || index < 0 || index >= geometry.count)
            return;
        motion.select(index);
        motion.align(true);
    }
    function previous() { positionViewAtIndex(currentIndex - 1); }
    function next() { positionViewAtIndex(currentIndex + 1); }
    function focusItem(index, direction) {
        for (let i = index; i >= 0 && i < items.count; i += direction) {
            const item = items.itemAt(i);
            if (item.enabled) {
                item.forceActiveFocus(direction > 0 ? Qt.TabFocusReason : Qt.BacktabFocusReason);
                return;
            }
        }
    }
    function leave(forward) {
        const edge = items.itemAt(forward ? items.count - 1 : 0);
        const target = edge.nextItemInFocusChain(forward);
        if (target && target.parent !== root)
            target.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
    }

    Repeater {
        id: items
        model: geometry.count
        delegate: CarouselItem {
            required property int index
            view: root
            metrics: geometry
            itemIndex: index
            entry: root.model[index]
            onVisualFocusChanged: {
                if (visualFocus) {
                    motion.select(index);
                    motion.align(false);
                }
            }
            onClicked: {
                if (drag.active)
                    return;
                root.positionViewAtIndex(index);
                root.activated(index);
            }
        }
    }
    DragHandler {
        id: drag
        target: null
        enabled: root.visible && geometry.maximum > 0
        xAxis.enabled: !geometry.vertical
        yAxis.enabled: geometry.vertical
        readonly property real sign: !geometry.vertical && root.rtl ? 1 : -1
        onActiveChanged: {
            if (active) {
                slide.stop();
                motion.origin = motion.position;
                motion.startIndex = root.currentIndex;
            } else if (root.enabled && root.visible && geometry.count) {
                motion.settle(sign * (geometry.vertical ? centroid.velocity.y : centroid.velocity.x));
            }
        }
        onActiveTranslationChanged: {
            if (!active)
                return;
            const delta = sign * (geometry.vertical ? activeTranslation.y : activeTranslation.x);
            const distance = geometry.browse || geometry.free ? delta : Math.max(-geometry.step, Math.min(geometry.step, delta));
            motion.position = Math.max(0, Math.min(geometry.maximum, motion.origin + distance));
        }
    }
    MouseArea {
        anchors.fill: parent
        z: 3
        acceptedButtons: Qt.NoButton
        enabled: geometry.maximum > 0
        Accessible.ignored: true
        onWheel: event => {
            const d = event.pixelDelta.x || event.pixelDelta.y ? event.pixelDelta : event.angleDelta;
            const horizontal = Math.abs(d.x) > Math.abs(d.y);
            const amount = horizontal ? d.x * (root.rtl ? -1 : 1) : d.y;
            if (!amount || (geometry.vertical && horizontal)) {
                event.accepted = false;
                return;
            }
            if (geometry.free) {
                const next = Math.max(0, Math.min(geometry.maximum, motion.position - amount));
                event.accepted = next !== motion.position;
                motion.move(next, false);
                motion.select(geometry.nearest(next));
            } else {
                const index = root.currentIndex - Math.sign(amount);
                event.accepted = index >= 0 && index < root.count;
                if (event.accepted)
                    root.positionViewAtIndex(index);
            }
        }
    }
}
