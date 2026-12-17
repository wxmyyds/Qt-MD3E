pragma Singleton
import QtQuick
import MD3E.Color

// MD3E.Theme public singleton. Forwards state to the C++ ThemeController and
// exposes the live semantic colour roles through `colors` (alias of
// MD3E.Color's ColorScheme) so components can also read Theme.colors.colPrimary.
QtObject {
    id: root

    property string themeMode: ThemeController.themeMode
    property bool dark: ThemeController.dark
    property string themeScheme: ThemeController.themeScheme
    property color seedColor: ThemeController.seedColor
    property int colorSpec: ThemeController.colorSpec
    property real contrastLevel: ThemeController.contrastLevel
    property bool dynamicColor: ThemeController.dynamicColor
    readonly property bool engineReady: ThemeController.engineReady
    readonly property string engineName: ThemeController.engineName
    readonly property var availableEngines: ThemeController.availableEngines
    readonly property string errorString: ThemeController.errorString
    readonly property var schemeNames: ThemeController.schemeNames
    readonly property var roleOverrides: ThemeController.roleOverrides

    // Live derived semantic roles (MD3E.Color.ColorScheme.colors).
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
