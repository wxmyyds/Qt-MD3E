pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

M.DropdownMenuPopup {
    id: root
    required property var entries
    required property string mode
    required property bool vibrant
    signal picked(string label)
    property var selection: []
    property var path: []
    readonly property var current: path.length ? path[path.length - 1].children : entries
    readonly property var groups: {
        const rows = [[]];
        for (let i = 0; i < current.length; ++i) {
            if (current[i].groupBreak) rows.push([]);
            rows[rows.length - 1].push({index: i, entry: current[i]});
        }
        return rows;
    }
    onEntriesChanged: {
        path = [];
        selection = entries.map(entry => !!entry.selected);
    }
    onExpandedChanged: if (expanded) path = []
    function choose(index) {
        const entry = current[index];
        if (entry.children) {
            path = path.concat(entry);
            return;
        }
        if (mode === "multiple") selection = selection.map((v, i) => index === i ? !v : v);
        if (mode === "single") selection = selection.map((v, i) => index === i);
        picked(path.concat(entry).map(item => item.text).join(" › "));
        if (mode !== "multiple") onDismissRequest();
    }
    Repeater {
        model: root.groups
        delegate: M.DropdownMenuGroup {
            id: group
            required property var modelData
            required property int index
            objectName: root.objectName + "Group" + index
            shapes: M.MenuDefaults.groupShape(index, root.groups.length)
            containerColor: root.vibrant ? M.MenuDefaults.groupVibrantContainerColor : M.MenuDefaults.groupStandardContainerColor
            M.DropdownMenuItem {
                visible: root.path.length > 0 && group.index === 0
                leadingIcon: MaterialSymbol { text: "arrow_back" }
                text: Text { text: "返回" }
                onClick: () => root.path = root.path.slice(0, -1)
            }
            Repeater {
                model: group.modelData
                delegate: Loader {
                    id: row
                    required property int index
                    required property var modelData
                    readonly property var entry: modelData.entry
                    readonly property int position: modelData.index
                    readonly property var shapeSpec: M.MenuDefaults.itemShape(index, group.modelData.length)
                    readonly property var choiceColors: root.vibrant ? M.MenuDefaults.selectableItemVibrantColors() : M.MenuDefaults.selectableItemColors()
                    enabled: entry.enabled !== false
                    sourceComponent: root.mode === "multiple" ? checkable : root.mode === "single" ? exclusive : action
                    onLoaded: item.objectName = Qt.binding(() => root.objectName + "Row" + position)
                    Component { id: leading; MaterialSymbol { text: row.entry.iconName } }
                    Component { id: description; Text { text: row.entry.supportingText } }
                    Component { id: shortcut; M.MenuDefaults.DropdownMenuItemTrailingLabel { text: row.entry.trailingText } }
                    Component { id: more; MaterialSymbol { text: "chevron_right" } }
                    Component { id: badge; M.Badge { Text { text: row.entry.badge } } }
                    Component {
                        id: action
                        M.DropdownMenuItem {
                            shape: row.shapeSpec.shape
                            colors: root.vibrant ? M.MenuDefaults.itemVibrantColors() : M.MenuDefaults.itemColors()
                            leadingIcon: row.entry.iconName ? leading : null
                            text: Text { text: row.entry.text }
                            supportingText: row.entry.supportingText ? description : null
                            trailingContent: row.entry.children ? more : row.entry.trailingText ? shortcut : row.entry.badge ? badge : null
                            onClick: () => root.choose(row.position)
                        }
                    }
                    Component {
                        id: checkable
                        M.CheckableDropdownMenuItem {
                            shapes: row.shapeSpec
                            colors: row.choiceColors
                            text: Text { text: row.entry.text }
                            checked: !!root.selection[row.position]
                            onCheckedChange: () => root.choose(row.position)
                        }
                    }
                    Component {
                        id: exclusive
                        M.SelectableDropdownMenuItem {
                            shapes: row.shapeSpec
                            colors: row.choiceColors
                            text: Text { text: row.entry.text }
                            selected: !!root.selection[row.position]
                            onClick: () => root.choose(row.position)
                        }
                    }
                }
            }
        }
    }
}
