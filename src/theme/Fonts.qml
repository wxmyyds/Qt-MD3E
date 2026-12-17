pragma Singleton
import QtQuick

// Family registry for MD3E.Theme. The bundled Google Sans Flex variable font
// is loaded from the MD3E.Theme module resources; system Material Symbols is
// resolved by family name. Unlike the source shell, no user-configuration
// files are read at this stage.
QtObject {
    id: root

    readonly property FontLoader bundledFont: FontLoader {
        source: "qrc:/MD3E/Theme/fonts/GoogleSansFlex-VariableFont_GRAD,ROND,opsz,slnt,wdth,wght.ttf"
    }
    readonly property string bundledFamilyName: root.bundledFont.name || "Google Sans Flex"
    readonly property string ui: root.familyAvailable(root.defaultUi) ? root.defaultUi : root.bundledFamilyName
    readonly property string mono: root.familyAvailable(root.defaultMono) ? root.defaultMono : "monospace"
    readonly property string numeric: root.mono
    readonly property string expressive: root.bundledFamilyName
    readonly property string systemClock: root.bundledFamilyName
    readonly property string materialSymbolsRounded: "Material Symbols Rounded"
    readonly property string materialSymbolsOutlined: "Material Symbols Outlined"
    readonly property string defaultUi: "Google Sans Flex"
    readonly property string defaultMono: "JetBrainsMono Nerd Font"

    function familyAvailable(family) {
        const value = String(family || "").trim();
        if (value === "")
            return false;
        if (value === root.bundledFamilyName)
            return root.bundledFont.status === FontLoader.Ready;
        return Qt.fontFamilies().indexOf(value) !== -1;
    }
}
