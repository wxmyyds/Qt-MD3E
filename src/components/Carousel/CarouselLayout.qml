import QtQuick
import MD3E.Theme

// All positions are logical (leading to trailing). Mirroring happens only in the view.
QtObject {
    id: geometry
    required property Item view
    readonly property int count: view.valid ? view.count : 0
    readonly property bool vertical: view.layout === "fullScreen"
    readonly property bool mixed: view.layout === "uncontainedMultiAspectRatio"
    readonly property bool free: mixed || view.layout === "uncontained"
    readonly property bool centered: view.layout === "centerAlignedHero"
    readonly property bool browse: view.layout === "multiBrowse"
    readonly property bool dynamic: !vertical && !free && !view.reducedMotion
    readonly property real gap: view.itemSpacing
    readonly property real inset: vertical || view.reducedMotion ? 0 : view.padding
    readonly property real extent: vertical ? view.height : view.width
    readonly property real available: Math.max(0, extent - 2 * inset)
    readonly property real itemHeight: Math.max(0, view.height - (vertical ? 0 : 2 * view.verticalPadding))
    readonly property real small: Math.min(Appearance.carousel.maximumSmallWidth,
        Math.max(Appearance.carousel.minimumSmallWidth, Appearance.carousel.smallWidth))
    readonly property int slots: {
        if (count <= 1 || available < 2 * small + gap)
            return 1;
        if (!browse)
            return centered && available >= 3 * small + 2 * gap ? 3 : 2;
        if (count === 2 || available < 3 * small + 2 * gap)
            return 2;
        const extra = Math.max(0, Math.floor((available - small - 2 * gap) / (view.preferredItemWidth + gap) - 0.5));
        return Math.min(count, 3 + extra, Math.floor((available + gap) / (small + gap)));
    }
    readonly property real large: {
        if (vertical)
            return extent;
        if (!dynamic)
            return Math.min(view.preferredItemWidth, extent);
        if (slots === 1)
            return available;
        if (!browse || slots === 2)
            return available - (slots - 1) * (small + gap);
        // Medium is midway between the two other widths.
        return (available - (slots - 1) * gap - 1.5 * small) / (slots - 1.5);
    }
    readonly property real step: Math.max(1, large + gap)
    readonly property var track: {
        const starts = [], sizes = [];
        let cursor = inset;
        for (let i = 0; i < count; ++i) {
            const length = mixed && !view.reducedMotion ? itemHeight * view.model[i].aspectRatio : large;
            starts.push(cursor);
            sizes.push(length);
            cursor += length + gap;
        }
        return { starts, sizes, end: Math.max(0, cursor - gap) };
    }
    readonly property real maximum: dynamic ? Math.max(0, count - 1) * step : Math.max(0, track.end - extent)

    function stop(index) {
        if (!count)
            return 0;
        if (dynamic)
            return index * step;
        const shift = centered ? (extent - large) / 2 : inset;
        return Math.max(0, Math.min(maximum, track.starts[index] - shift));
    }
    function nearest(offset) {
        if (!count)
            return -1;
        if (dynamic || vertical)
            return Math.max(0, Math.min(count - 1, Math.round(offset / step)));
        const shift = centered ? (extent - large) / 2 : inset;
        const i = indexAt(offset + shift);
        return i + 1 < count && Math.abs(stop(i + 1) - offset) < Math.abs(stop(i) - offset) ? i + 1 : i;
    }

    // Last item starting at or before this logical coordinate.
    function indexAt(position) {
        let low = 0, high = track.starts.length;
        while (low + 1 < high) {
            const mid = Math.floor((low + high) / 2);
            if (track.starts[mid] <= position)
                low = mid;
            else
                high = mid;
        }
        return low;
    }

    // A frame describes only the visible slots at a settled position. At the end,
    // move the previews to the leading side so the last item can grow to full size.
    function frame(index) {
        const positions = [];
        const center = centered && slots === 3;
        const first = center ? index - 1 : Math.min(index, Math.max(0, count - slots));
        const focal = index - first;
        let cursor = inset;
        for (let slot = 0; slot < slots; ++slot) {
            let size = large;
            if (center || slots === 2) {
                if (slot !== focal)
                    size = small;
            } else if (slots >= 3) {
                const smallSlot = focal === 0 ? slots - 1 : 0;
                const mediumSlot = focal <= 1 ? slots - 2 + focal : 1;
                if (slot === smallSlot)
                    size = small;
                else if (slot === mediumSlot)
                    size = (large + small) / 2;
            }
            positions.push({ start: cursor, size });
            cursor += size + gap;
        }
        return { first, positions };
    }
    function slotAt(frame, index) {
        const n = index - frame.first;
        if (n < 0)
            return { start: inset - gap, size: 0 };
        if (n >= frame.positions.length)
            return { start: extent - inset + gap, size: 0 };
        return frame.positions[n];
    }
    readonly property real offset: Math.max(0, Math.min(maximum, view.offset))
    readonly property int anchor: dynamic ? Math.floor(offset / step) : 0
    readonly property var frames: dynamic ? { from: frame(anchor), to: frame(Math.min(anchor + 1, count - 1)) } : null
    // Only these integer boundaries notify offscreen buttons, not each pixel of travel.
    readonly property int first: (frames ? frames.from.first : indexAt(offset)) - 1
    readonly property int last: frames ? frames.to.first + slots : indexAt(offset + extent) + 1

    function placement(index) {
        if (!frames)
            return { start: track.starts[index] - offset, size: track.sizes[index] };
        const a = slotAt(frames.from, index), b = slotAt(frames.to, index);
        const fraction = offset / step - anchor;
        return { start: a.start + (b.start - a.start) * fraction, size: a.size + (b.size - a.size) * fraction };
    }
}
