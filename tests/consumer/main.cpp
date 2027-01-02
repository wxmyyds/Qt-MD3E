#include <QGuiApplication>

#ifdef HAS_Color
#include <md3e/ColorPalette.h>
#endif
#ifdef HAS_Theme
#include <md3e/ThemeController.h>
#endif
#ifdef HAS_Animation
#include <md3e/Motion.h>
#endif
#ifdef HAS_Icons
#include <md3e/MaterialSymbol.h>
#endif
#ifdef HAS_Components
#include <md3e/Button/Button.h>
#include <md3e/Checkbox/Checkbox.h>
#include <md3e/SliderState/SliderState.h>
#include <md3e/StateLayer/StateLayer.h>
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

    md3e::Button button;
    if (!button.colors() || button.colors()->containerColor() != theme->colors()->primary())
        return 5;

    md3e::Checkbox checkbox;
    checkbox.setChecked(true);
    if (!checkbox.checked())
        return 6;

    md3e::SliderState slider;
    slider.setTrackRange({0, 10});
    slider.setSteps(1);
    slider.setValue(4);
    if (slider.value() != 5 || slider.coercedValueAsFraction() != 0.5)
        return 7;
#endif
#ifdef HAS_Animation
    md3e::Motion motion;
    if (!motion.curves() || !motion.durations())
        return 8;
#endif
#ifdef HAS_Icons
    md3e::MaterialSymbol symbol;
    symbol.setIconSize(32);
    if (symbol.implicitWidth() != 32 || symbol.implicitHeight() != 32)
        return 9;
#endif
    return 0;
}
