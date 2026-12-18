pragma Singleton
import QtQuick

// Font family registry for MD3E.Theme. The bundled Google Sans Flex variable
// font ships inside the module resources; other families are resolved from the
// system by name.
QtObject {
    id: root

    readonly property FontLoader bundledFont: FontLoader {
        source: "qrc:/MD3E/Theme/GoogleSansFlex-VariableFont_GRAD,ROND,opsz,slnt,wdth,wght.ttf"
    }

    readonly property string bundledFamilyName: root.bundledFont.name || root.defaultUi
    readonly property string defaultUi: "Google Sans Flex"
    readonly property string defaultMono: "monospace"

    readonly property string ui: root.familyAvailable(root.defaultUi) ? root.defaultUi : root.bundledFamilyName
    readonly property string mono: root.familyAvailable(root.defaultMono) ? root.defaultMono : root.bundledFamilyName
    readonly property string numeric: root.mono
    readonly property string expressive: root.bundledFamilyName
    readonly property string materialSymbolsRounded: "Material Symbols Rounded"
    readonly property string materialSymbolsOutlined: "Material Symbols Outlined"

    function familyAvailable(family) {
        const name = String(family || "").trim();
        if (name === "")
            return false;
        if (name === root.bundledFamilyName)
            return root.bundledFont.status === FontLoader.Ready;
        return Qt.fontFamilies().indexOf(name) !== -1;
    }
}
