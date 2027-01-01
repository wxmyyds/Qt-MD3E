#include <QGuiApplication>

#ifdef HAS_Color
#include <md3e/ColorPalette.h>
#endif
#ifdef HAS_Theme
#include <md3e/ThemeController.h>
#endif
#ifdef HAS_Components
#include <md3e/StateLayer.h>
#endif
#ifdef HAS_MCU
#include <md3e/McuFactory.h>
#endif

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
#ifdef HAS_Color
    if (md3e::ColorPalette::roleNamesList().size() != 46)
        return 1;
#endif
#ifdef HAS_Theme
    auto *theme = md3e::ThemeController::instance();
    if (!theme->engineReady() || !theme->errorString().isEmpty() || !theme->color("primary").isValid())
        return 2;
#endif
#ifdef HAS_MCU
    const auto *engine = md3e::createMcuColorEngine(&app);
    const auto roles = engine->generateRoles(QColor("#669cb1"), "scheme-tonal-spot", true, 2021, 0.0);
    if (roles.value("primary").toString() != "#88d0ec")
        return 3;
#endif
#ifdef HAS_Components
    md3e::StateLayer layer;
    layer.setHovered(true);
    if (!layer.active() || layer.activeColor() != theme->colors()->onSurface() || layer.activeOpacity() != 0.08)
        return 4;
#endif
    return 0;
}
