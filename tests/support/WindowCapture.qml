import QtQuick

// Place at the scene origin. The software backend crops grabImage(item)
// in physical pixels, using the item's local position and size. Capture
// the full window instead, then map each sample from its actual control.
Item {
    readonly property real cropScale: GraphicsInfo.api === GraphicsInfo.Software ? Screen.devicePixelRatio : 1
    width: parent.width * cropScale
    height: parent.height * cropScale

    function pixelRatio(image) {
        // On fractional Wayland displays the window and screen DPR can differ.
        return GraphicsInfo.api === GraphicsInfo.Software ? cropScale : image.width / width;
    }

    function point(image, item, x, y, round = Math.round) {
        const p = item.mapToItem(this, x, y);
        const dpr = pixelRatio(image);
        return Qt.point(round(p.x * dpr), round(p.y * dpr));
    }

    function pixel(image, item, x, y, round = Math.round) {
        const p = point(image, item, x, y, round);
        return image.pixel(p.x, p.y);
    }

    function hasContent(image, item) {
        const origin = point(image, item, 0, 0);
        const corner = image.pixel(origin.x, origin.y);
        const dpr = pixelRatio(image);
        for (let y = 1; y < item.height * dpr; ++y) {
            for (let x = 1; x < item.width * dpr; ++x) {
                if (!Qt.colorEqual(image.pixel(origin.x + x, origin.y + y), corner)) return true;
            }
        }
        return false;
    }
}
