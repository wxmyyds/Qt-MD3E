import QtQuick
import MD3E.Icons

FabBase {
    id: root

    required iconName

    contentItem: MaterialSymbol {
        objectName: "fabIcon"
        text: root.valid ? root.iconName : ""
        textFormat: Text.PlainText
        iconSize: root.effectiveIconSize
        fill: 1
        color: root.effectiveContentColor
        Accessible.ignored: true
    }
}
