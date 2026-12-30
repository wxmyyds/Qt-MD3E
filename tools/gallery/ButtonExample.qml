pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

ColumnLayout {
    id: root
    required property QtObject settings
    required property var labels
    required property bool icons
    property int clicks: 0
    property bool selected: false
    spacing: 16

    Connections {
        target: root.settings
        function onToggleChanged() { root.selected = false; }
    }
    Connections {
        target: root.icons ? root.settings : null
        function onActionIndexChanged() { root.selected = false; }
    }

    // Keep the symbol directly in the button row for its sizing and color bindings.
    component OptionalIcon: Repeater {
        id: icon
        required property string symbol
        model: root.settings.withIcon ? 1 : 0
        delegate: MaterialSymbol { text: icon.symbol }
    }

    component Sample: Loader {
        id: sample
        property string styleKey: root.settings.variant
        property string sizeKey: root.settings.size
        property string widthKey: root.icons ? root.settings.widthOption : "uniform"
        property bool preview: false
        required property string name
        required property var activate
        readonly property bool square: root.settings.shape === "square"
        readonly property bool toggle: preview && root.settings.toggle
        readonly property real buttonHeight: M.ToggleButtonSize[sizeKey]
        readonly property size iconContainer: M.IconButtonDefaults[sizeKey + "ContainerSize"](M.IconButtonDefaults[widthKey[0].toUpperCase() + widthKey.slice(1)])
        readonly property string caption: preview ? (toggle ? (root.selected ? "已收藏" : "收藏") : "保存")
            : (name.startsWith("variant-") ? root.labels[styleKey] : root.labels[sizeKey])
        readonly property string symbol: root.icons ? root.settings.action.icon : toggle ? "favorite" : "save"
        enabled: !preview || root.settings.enabled
        focus: preview
        sourceComponent: {
            if (root.icons) {
                if (toggle) return ({standard: iconToggle, filled: filledIconToggle, tonal: tonalIconToggle, outlined: outlinedIconToggle})[styleKey];
                return ({standard: standardIcon, filled: filledIcon, tonal: tonalIcon, outlined: outlinedIcon})[styleKey];
            }
            if (toggle) return ({filled: toggleButton, elevated: elevatedToggle, tonal: tonalToggle, outlined: outlinedToggle})[styleKey];
            return ({filled, elevated, tonal, outlined, text: textOnly})[styleKey];
        }
        onLoaded: {
            item.objectName = Qt.binding(() => name);
            if (root.icons) {
                item.Accessible.name = Qt.binding(() => preview ? root.settings.action.label : name);
                item.containerSize = Qt.binding(() => iconContainer);
                item.shapes = toggle
                    ? Qt.binding(() => M.IconButtonDefaults.toggleableShapesFor(iconContainer.height, square))
                    : Qt.binding(() => M.IconButtonDefaults.shapesFor(iconContainer.height, square));
            } else if (toggle) {
                item.buttonSize = Qt.binding(() => buttonHeight);
                item.icon = Qt.binding(() => root.settings.withIcon ? leading : null);
                item.shapes = Qt.binding(() => square ? M.ToggleButtonDefaults.squareShapesFor(buttonHeight)
                                                     : M.ToggleButtonDefaults.shapesFor(buttonHeight));
            } else {
                item.minContainerHeight = Qt.binding(() => buttonHeight);
                item.shapes = Qt.binding(() => square ? M.ButtonDefaults.squareShapesFor(buttonHeight)
                                                     : M.ButtonDefaults.shapesFor(buttonHeight));
            }
        }
        function select(value) {
            root.selected = value;
            activate();
        }
        Component { id: leading; MaterialSymbol { text: sample.symbol; fill: root.selected ? 1 : 0 } }
        Component {
            id: filled
            M.Button {
                onClick: sample.activate
                OptionalIcon { symbol: sample.symbol }
                Text { text: sample.caption }
            }
        }
        Component {
            id: elevated
            M.ElevatedButton {
                onClick: sample.activate
                OptionalIcon { symbol: sample.symbol }
                Text { text: sample.caption }
            }
        }
        Component {
            id: tonal
            M.FilledTonalButton {
                onClick: sample.activate
                OptionalIcon { symbol: sample.symbol }
                Text { text: sample.caption }
            }
        }
        Component {
            id: outlined
            M.OutlinedButton {
                onClick: sample.activate
                OptionalIcon { symbol: sample.symbol }
                Text { text: sample.caption }
            }
        }
        Component {
            id: textOnly
            M.TextButton {
                onClick: sample.activate
                OptionalIcon { symbol: sample.symbol }
                Text { text: sample.caption }
            }
        }
        Component {
            id: toggleButton
            M.ToggleButton {
                checked: root.selected
                onCheckedChange: sample.select
                Text { text: sample.caption }
            }
        }
        Component {
            id: elevatedToggle
            M.ElevatedToggleButton {
                checked: root.selected
                onCheckedChange: sample.select
                Text { text: sample.caption }
            }
        }
        Component {
            id: tonalToggle
            M.FilledTonalToggleButton {
                checked: root.selected
                onCheckedChange: sample.select
                Text { text: sample.caption }
            }
        }
        Component {
            id: outlinedToggle
            M.OutlinedToggleButton {
                checked: root.selected
                onCheckedChange: sample.select
                Text { text: sample.caption }
            }
        }
        Component {
            id: standardIcon
            M.IconButton {
                onClick: sample.activate
                MaterialSymbol { text: sample.symbol; fill: sample.toggle && !root.selected ? 0 : 1 }
            }
        }
        Component {
            id: filledIcon
            M.FilledIconButton {
                onClick: sample.activate
                MaterialSymbol { text: sample.symbol; fill: sample.toggle && !root.selected ? 0 : 1 }
            }
        }
        Component {
            id: tonalIcon
            M.FilledTonalIconButton {
                onClick: sample.activate
                MaterialSymbol { text: sample.symbol; fill: sample.toggle && !root.selected ? 0 : 1 }
            }
        }
        Component {
            id: outlinedIcon
            M.OutlinedIconButton {
                onClick: sample.activate
                MaterialSymbol { text: sample.symbol; fill: sample.toggle && !root.selected ? 0 : 1 }
            }
        }
        Component {
            id: iconToggle
            M.IconToggleButton {
                checked: root.selected
                onCheckedChange: sample.select
                MaterialSymbol { text: sample.symbol; fill: sample.toggle && !root.selected ? 0 : 1 }
            }
        }
        Component {
            id: filledIconToggle
            M.FilledIconToggleButton {
                checked: root.selected
                onCheckedChange: sample.select
                MaterialSymbol { text: sample.symbol; fill: sample.toggle && !root.selected ? 0 : 1 }
            }
        }
        Component {
            id: tonalIconToggle
            M.FilledTonalIconToggleButton {
                checked: root.selected
                onCheckedChange: sample.select
                MaterialSymbol { text: sample.symbol; fill: sample.toggle && !root.selected ? 0 : 1 }
            }
        }
        Component {
            id: outlinedIconToggle
            M.OutlinedIconToggleButton {
                checked: root.selected
                onCheckedChange: sample.select
                MaterialSymbol { text: sample.symbol; fill: sample.toggle && !root.selected ? 0 : 1 }
            }
        }
    }

    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        color: Theme.colors.onSurface
        text: root.labels[root.settings.variant] + " · " + root.labels[root.settings.size] + " · " + root.labels[root.settings.shape]
            + (root.settings.toggle ? (root.selected ? " · 已选中" : " · 未选中") : "") + " · 已点击 " + root.clicks + " 次"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 176
        radius: Appearance.rounding.large
        color: Theme.colors.surfaceBright
        Sample {
            anchors.centerIn: parent
            preview: true
            name: root.icons ? "currentIconButton" : "currentButton"
            activate: () => ++root.clicks
        }
    }
    Repeater {
        model: [
            { key: "variant", label: "样式", values: root.icons ? ["filled", "tonal", "outlined", "standard"] : ["elevated", "filled", "tonal", "outlined", "text"] },
            { key: "size", label: "尺寸", values: ["extraSmall", "small", "medium", "large", "extraLarge"] },
            { key: "widthOption", label: "宽度", values: root.icons ? ["narrow", "uniform", "wide"] : [] }
        ]
        delegate: ColumnLayout {
            id: section
            required property var modelData
            readonly property string key: modelData.key
            Layout.fillWidth: true
            visible: modelData.values.length > 0
            spacing: 8
            Text { text: section.modelData.label + "（点击切换）"; color: Theme.colors.onSurfaceVariant }
            Flow {
                Layout.fillWidth: true
                spacing: 12
                Repeater {
                    model: section.modelData.values
                    delegate: Sample {
                        required property string modelData
                        name: (root.icons ? "icon-" : "") + section.key + "-" + modelData
                        styleKey: section.key === "variant" ? modelData : root.settings.variant
                        sizeKey: section.key === "size" ? modelData : "small"
                        widthKey: section.key === "widthOption" ? modelData : "uniform"
                        activate: () => root.settings[section.key] = modelData
                    }
                }
            }
        }
    }
}
