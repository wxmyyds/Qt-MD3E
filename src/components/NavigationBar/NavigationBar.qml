import QtQuick
import QtQuick.Layouts
import MD3E.Theme

NavigationGroup {
    id: root
    _style: Appearance.navigationBar
    readonly property bool isNavigationBar: true
    property string itemOrientation: "vertical"
    property string arrangement: "auto"
    readonly property bool isHorizontal: itemOrientation === "horizontal"
    readonly property string effectiveArrangement: arrangement === "auto"
        ? (isHorizontal ? "centered" : "equalWeight")
        : arrangement

    declaredItems: Array.from(children).filter(c => c instanceof NavigationBarItem && c._hostBar === null)
    generatedItems: collect(repeater)
    readonly property int maxAllowedCount: isHorizontal ? spec.maximumHorizontalItems : spec.maximumVerticalItems

    _configurationValid: (itemOrientation === "vertical" || isHorizontal)
        && (arrangement === "auto" || arrangement === "equalWeight" || arrangement === "centered")
        && Number.isFinite(textScale) && textScale > 0
        && validSource
        && count >= spec.minimumItems && count <= maxAllowedCount
        && navItems.every(it => it && it.valid)

    readonly property real resolvedHeight: {
        if (!valid || !count) return 0;
        let h = spec.containerHeight;
        for (let i = 0; i < count; ++i) {
            h = Math.max(h, Math.ceil(navItems[i].naturalHeight));
        }
        return h;
    }

    // Measure independently of the selected destination and the window width.
    readonly property real slotWidth: valid ? Math.max(...navItems.map(it => it.naturalWidth)) : 0
    readonly property var slots: {
        if (!valid) return [];
        const span = Math.max(0, width);
        const step = effectiveArrangement === "centered" ? Math.min(slotWidth, span / count) : span / count;
        const margin = (span - count * step) / 2;
        const result = [];
        for (let i = 0; i < count; ++i) {
            const start = Math.round(margin + i * step);
            const end = Math.round(margin + (i + 1) * step);
            result.push({ x: mirrored ? span - end : start, width: end - start });
        }
        return result;
    }

    implicitWidth: valid ? Math.max(spec.defaultWidth, count * slotWidth) : 0
    implicitHeight: valid ? resolvedHeight : 0
    Layout.fillWidth: true
    Layout.minimumHeight: implicitHeight

    Rectangle {
        id: containerSurface
        objectName: "navigationBarSurface"
        anchors.fill: parent
        z: -1
        color: root.containerColor
        radius: 0
    }

    Item {
        id: generatedHost
        anchors.fill: parent
        visible: root.hasModelItems

        Repeater {
            id: repeater
            model: root.hasModelItems && Array.isArray(root.items) ? root.items : 0
            delegate: NavigationBarItem {
                required property int index
                required property var modelData
                objectName: "navigationBarItem-" + index
                _hostBar: root
                text: typeof modelData?.text === "string" ? modelData.text : ""
                iconName: typeof modelData?.iconName === "string" ? modelData.iconName : ""
                badge: modelData ? modelData.badge : null
                enabled: modelData?.enabled === undefined ? true : Boolean(modelData.enabled)
                accessibleText: typeof modelData?.accessibleText === "string" ? modelData.accessibleText : ""
            }
        }
    }
}
