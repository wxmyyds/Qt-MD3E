#include <QtTest>

#include <QColor>
#include <QStringList>

#include "ThemeController.h"

// Verifies the theme actually produces the expected colours in both build
// configurations: with MCU the dynamic engine generates the reference palette
// from a seed; without MCU the compiled-in default palette must stay exact.

namespace {

bool engineIsMcu(const QString &name)
{
    return name.contains(QStringLiteral("McuColorEngine"));
}

} // namespace

class ThemeColorTest : public QObject {
    Q_OBJECT

  private slots:
    void init()
    {
        md3e::ThemeController *theme = md3e::ThemeController::instance();
        theme->reset();
    }

    void withMcu()
    {
#ifdef MD3E_HAS_MCU
        QVERIFY(true);
#else
        QSKIP("built with MD3E_WITH_MCU=OFF");
#endif
    }

    void withoutMcu()
    {
#ifdef MD3E_HAS_MCU
        QSKIP("built with MD3E_WITH_MCU=ON");
#else
        QVERIFY(true);
#endif
    }

    void defaultPaletteForDefaultSeed()
    {
        md3e::ThemeController *theme = md3e::ThemeController::instance();
        theme->setThemeMode(QStringLiteral("dark"));
        QCOMPARE(theme->color(QStringLiteral("primary")).name(QColor::HexRgb),
                 QStringLiteral("#88d0ec"));
        QCOMPARE(theme->color(QStringLiteral("surface_container")).name(QColor::HexRgb),
                 QStringLiteral("#1b2023"));
        theme->setThemeMode(QStringLiteral("light"));
        QCOMPARE(theme->color(QStringLiteral("primary")).name(QColor::HexRgb),
                 QStringLiteral("#09677f"));
        QCOMPARE(theme->color(QStringLiteral("surface_container")).name(QColor::HexRgb),
                 QStringLiteral("#eaeef2"));
    }

    void engineSelectionMatchesBuild()
    {
        md3e::ThemeController *theme = md3e::ThemeController::instance();
        const QStringList engines = theme->availableEngines();
#ifdef MD3E_HAS_MCU
        QVERIFY(engines.contains(QStringLiteral("mcu")));
        QVERIFY(engineIsMcu(theme->engineName()));
        QVERIFY(theme->dynamicColor());
#else
        QVERIFY(!engines.contains(QStringLiteral("mcu")));
        QVERIFY(!engineIsMcu(theme->engineName()));
        QVERIFY(!theme->dynamicColor());
#endif
        QVERIFY(theme->engineReady());
        QVERIFY(theme->errorString().isEmpty());
    }

    void seedProducesExpectedPrimaryWithMcu()
    {
        if (!md3e::ThemeController::instance()->dynamicColor())
            QSKIP("MCU disabled");
        md3e::ThemeController *theme = md3e::ThemeController::instance();
        theme->setThemeMode(QStringLiteral("dark"));
        theme->setSeedColor(QColor(QStringLiteral("#6750a4")));
        // Reference values from tests/data/mcu_reference.json.
        QCOMPARE(theme->color(QStringLiteral("primary")).name(QColor::HexRgb),
                 QStringLiteral("#cfbdfe"));
        QCOMPARE(theme->color(QStringLiteral("surface_container")).name(QColor::HexRgb),
                 QStringLiteral("#211f24"));
    }

    void seedKeepsStaticPaletteWithoutMcu()
    {
        if (md3e::ThemeController::instance()->dynamicColor())
            QSKIP("MCU enabled");
        md3e::ThemeController *theme = md3e::ThemeController::instance();
        theme->setThemeMode(QStringLiteral("dark"));
        theme->setSeedColor(QColor(QStringLiteral("#6750a4")));
        QCOMPARE(theme->color(QStringLiteral("primary")).name(QColor::HexRgb),
                 QStringLiteral("#88d0ec"));
        QCOMPARE(theme->color(QStringLiteral("source_color")).name(QColor::HexRgb),
                 QStringLiteral("#6750a4"));
    }

    void schemeSwitchWithMcu()
    {
        if (!md3e::ThemeController::instance()->dynamicColor())
            QSKIP("MCU disabled");
        md3e::ThemeController *theme = md3e::ThemeController::instance();
        theme->setThemeMode(QStringLiteral("dark"));
        theme->setSeedColor(QColor(QStringLiteral("#6750a4")));
        theme->setColorSpec(2025);
        theme->setThemeScheme(QStringLiteral("scheme-expressive"));
        QCOMPARE(theme->color(QStringLiteral("primary")).name(QColor::HexRgb),
                 QStringLiteral("#c7b4f5"));
        QCOMPARE(theme->color(QStringLiteral("surface_container")).name(QColor::HexRgb),
                 QStringLiteral("#1f152a"));
    }

    void schemeSwitchKeepsStaticPaletteWithoutMcu()
    {
        if (md3e::ThemeController::instance()->dynamicColor())
            QSKIP("MCU enabled");
        md3e::ThemeController *theme = md3e::ThemeController::instance();
        theme->setThemeMode(QStringLiteral("dark"));
        theme->setSeedColor(QColor(QStringLiteral("#6750a4")));
        theme->setColorSpec(2025);
        theme->setThemeScheme(QStringLiteral("scheme-expressive"));
        QCOMPARE(theme->color(QStringLiteral("primary")).name(QColor::HexRgb),
                 QStringLiteral("#88d0ec"));
    }

    void mcuEngineToggleRespectsBuild()
    {
        md3e::ThemeController *theme = md3e::ThemeController::instance();
#ifdef MD3E_HAS_MCU
        QVERIFY(theme->setColorEngineName(QStringLiteral("mcu")));
        QVERIFY(engineIsMcu(theme->engineName()));
        QVERIFY(theme->dynamicColor());
#else
        QVERIFY(!theme->setColorEngineName(QStringLiteral("mcu")));
        QVERIFY(!theme->errorString().isEmpty());
        QVERIFY(!theme->dynamicColor());
#endif
        QVERIFY(theme->setColorEngineName(QStringLiteral("static")));
        QVERIFY(!theme->dynamicColor());
        QCOMPARE(theme->color(QStringLiteral("primary")).name(QColor::HexRgb),
                 QStringLiteral("#88d0ec"));
    }

    void manualOverridesWinOverEngine()
    {
        md3e::ThemeController *theme = md3e::ThemeController::instance();
        QVERIFY(theme->setRole(QStringLiteral("primary"), QColor(QStringLiteral("#123456"))));
        QCOMPARE(theme->color(QStringLiteral("primary")).name(QColor::HexRgb),
                 QStringLiteral("#123456"));
        theme->clearRoleOverrides();
        QCOMPARE(theme->color(QStringLiteral("primary")).name(QColor::HexRgb),
                 QStringLiteral("#88d0ec"));
    }
};

QTEST_MAIN(ThemeColorTest)
#include "test_theme_color.moc"
