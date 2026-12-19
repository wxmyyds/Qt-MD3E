pragma Singleton
import QtQuick
import MD3E.Color

// MD3E.Theme public singleton. State lives in ThemeController; the live
// semantic roles are exposed through `colors` and `m3colors`.
QtObject {
    id: root

    readonly property string themeMode: ThemeController.themeMode
    readonly property bool dark: ThemeController.dark
    readonly property string themeScheme: ThemeController.themeScheme
    readonly property color seedColor: ThemeController.seedColor
    readonly property int colorSpec: ThemeController.colorSpec
    readonly property real contrastLevel: ThemeController.contrastLevel
    readonly property bool dynamicColor: ThemeController.dynamicColor
    readonly property bool engineReady: ThemeController.engineReady
    readonly property string engineName: ThemeController.engineName
    readonly property var availableEngines: ThemeController.availableEngines
    readonly property string errorString: ThemeController.errorString
    readonly property var schemeNames: ThemeController.schemeNames
    readonly property var roleOverrides: ThemeController.roleOverrides

    readonly property QtObject colors: ColorScheme
    readonly property QtObject m3colors: ColorScheme

    function setThemeMode(mode) { ThemeController.themeMode = mode; }
    function setDark(value) { ThemeController.dark = value; }
    function setThemeScheme(scheme) { ThemeController.themeScheme = scheme; }
    function setSeedColor(color) { ThemeController.seedColor = color; }
    function setColorSpec(spec) { ThemeController.colorSpec = Number(spec); }
    function setContrastLevel(level) { ThemeController.contrastLevel = level; }
    function setDynamicColor(enabled) { ThemeController.dynamicColor = enabled; }

    function color(role) { return ThemeController.color(role); }
    function setRole(role, value) { return ThemeController.setRole(role, value); }
    function setRoles(roles) { return ThemeController.setRoles(roles); }
    function clearRole(role) { ThemeController.clearRole(role); }
    function clearRoleOverrides() { ThemeController.clearRoleOverrides(); }
    function setColorEngine(engine) { return ThemeController.setColorEngine(engine); }
    function setColorEngineName(name) { return ThemeController.setColorEngineName(name); }
    function refresh() { ThemeController.refresh(); }
    function reset() { ThemeController.reset(); }
}
