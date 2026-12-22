import QtQuick

Loader {
    id: slot
    required property QtObject style
    required property color ink
    required property bool centered
    required property bool multiline
    property bool headline: false
    property bool exposed: true
    required property real lineHeight
    // Text.implicitHeight includes the font's last-line descent, even with FixedHeight.
    height: !item ? 0 : item instanceof Text ? item.lineCount * lineHeight : implicitHeight
    onLoaded: {
        if (!(item instanceof Text)) return;
        item.font.family = Qt.binding(() => slot.style.family);
        item.font.pixelSize = Qt.binding(() => slot.style.pixelSize);
        item.font.weight = Qt.binding(() => slot.style.weight);
        item.font.letterSpacing = Qt.binding(() => slot.style.letterSpacing);
        item.verticalAlignment = Text.AlignVCenter;
        item.lineHeightMode = Text.FixedHeight;
        item.lineHeight = Qt.binding(() => slot.lineHeight);
        item.color = Qt.binding(() => slot.ink);
        item.horizontalAlignment = Qt.binding(() => slot.centered ? Text.AlignHCenter : Text.AlignLeft);
        item.wrapMode = multiline ? Text.Wrap : Text.NoWrap;
        if (!multiline) {
            item.maximumLineCount = 1;
            item.elide = Text.ElideRight;
        }
        if (headline) {
            item.Accessible.role = Accessible.Heading;
            if (!item.Accessible.name) item.Accessible.name = Qt.binding(() => slot.item.text);
        }
        item.Accessible.ignored = Qt.binding(() => !slot.exposed);
    }
}
