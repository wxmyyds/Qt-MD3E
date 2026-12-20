#include <QtTest>

#include <QColor>
#include <QStringList>

#include "ColorPalette.h"
#include "ThemeController.h"

// Verifies the theme actually produces the expected colours in both build
// configurations: with MCU the dynamic engine generates the reference palette
// from a seed; without MCU the compiled-in default palette must stay exact.

namespace {

class TestEngine final : public md3e::ColorEngine {
  public:
    QVariantMap palette;
    QString error;

    QVariantMap generateRoles(const QColor &, const QString &, bool, int, double) const override
    {
        return palette;
    }
    QString errorString() const override { return error; }
};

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
        QCOMPARE(theme->colorSpec(), 2025);
        const bool dynamic = theme->dynamicColor();
        QCOMPARE(theme->effectiveColorSpec(), dynamic ? 2025 : 2021);
        QCOMPARE(theme->color("primary"), QColor(dynamic ? "#a0cde0" : "#88d0ec"));
        QCOMPARE(theme->color("surfaceContainer"), QColor(dynamic ? "#141b1d" : "#1b2023"));
        theme->setThemeMode(QStringLiteral("light"));
        QCOMPARE(theme->color("primary"), QColor(dynamic ? "#25667c" : "#09677f"));
        QCOMPARE(theme->color("surfaceContainer"), QColor(dynamic ? "#e8eff3" : "#eaeef2"));
        theme->setColorSpec(2021);
        QCOMPARE(theme->effectiveColorSpec(), 2021);
        QCOMPARE(theme->color("primary"), QColor("#09677f"));
        theme->setColorEngineName("static");
        QCOMPARE(theme->effectiveColorSpec(), 2021);
#ifdef MD3E_HAS_MCU
        QVERIFY(theme->setColorEngineName("mcu"));
        QCOMPARE(theme->effectiveColorSpec(), 2021);
        theme->setColorSpec(2025);
        QCOMPARE(theme->effectiveColorSpec(), 2025);
#else
        theme->setColorSpec(2025);
        QCOMPARE(theme->effectiveColorSpec(), 2021);
#endif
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
                 QStringLiteral("#cdc0ec"));
        QCOMPARE(theme->color(QStringLiteral("surfaceContainer")).name(QColor::HexRgb),
                 QStringLiteral("#1b181f"));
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
        QCOMPARE(md3e::ColorPalette::instance()->sourceColor().name(QColor::HexRgb),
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
        QCOMPARE(theme->color(QStringLiteral("surfaceContainer")).name(QColor::HexRgb),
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

    void staticEngineCannotEnableDynamicColor()
    {
        auto *theme = md3e::ThemeController::instance();
        QVERIFY(theme->setColorEngineName("static"));
        QCOMPARE(theme->engineName(), QStringLiteral("static"));
        theme->setDynamicColor(true);
        QVERIFY(!theme->dynamicColor());
        theme->setSeedColor(QColor("#ff0000"));
        QCOMPARE(md3e::ColorPalette::instance()->sourceColor().name(), QStringLiteral("#ff0000"));
        QCOMPARE(theme->color("primary").name(), QStringLiteral("#88d0ec"));
    }

    void rejectInvalidEngineResults()
    {
        auto *theme = md3e::ThemeController::instance();
        const QString original = theme->engineName();
        TestEngine engine;
        QVERIFY(!theme->setColorEngine(&engine));
        QCOMPARE(theme->engineName(), original);
        QVERIFY(!theme->errorString().isEmpty());
        for (const auto &role : md3e::ColorEngine::roleNames())
            engine.palette.insert(role, "#112233");
        engine.palette.insert("source_color", "#123456");
        QVERIFY(theme->setColorEngine(&engine));
        QVERIFY(theme->errorString().isEmpty());
        QCOMPARE(theme->color("primary").name(), QStringLiteral("#112233"));
        QSignalSpy changed(theme, &md3e::ThemeController::colorsChanged);
        engine.palette["primary"] = "#445566";
        engine.error = "generation failed";
        theme->refresh();
        QCOMPARE(theme->errorString(), engine.error);
        engine.error.clear();
        engine.palette.remove("outline");
        theme->refresh();
        QVERIFY(!theme->errorString().isEmpty());
        engine.palette["outline"] = "invalid-color";
        theme->setDark(false);
        QVERIFY(theme->dark());
        QVERIFY(!theme->errorString().isEmpty());
        QCOMPARE(changed.count(), 0);
        QCOMPARE(theme->color("primary").name(), QStringLiteral("#112233"));
        engine.palette["outline"] = "#abcdef";
        theme->refresh();
        QVERIFY(theme->errorString().isEmpty());
        QCOMPARE(theme->color("primary").name(), QStringLiteral("#445566"));
        QCOMPARE(changed.count(), 1);
    }

    void externalEngineLifetime()
    {
        auto *theme = md3e::ThemeController::instance();
        {
            TestEngine engine;
            for (const auto &role : md3e::ColorEngine::roleNames())
                engine.palette.insert(role, "#123456");
            engine.palette.insert("source_color", "#123456");
            QVERIFY(theme->setColorEngine(&engine));
        }
        QVERIFY(!theme->engineReady());
        QVERIFY(!theme->dynamicColor());
        QVERIFY(!theme->errorString().isEmpty());
        theme->refresh();
        QCOMPARE(theme->color("primary").name(), QStringLiteral("#123456"));
        QVERIFY(theme->setColorEngineName("static"));
        QVERIFY(theme->engineReady());
        QVERIFY(theme->errorString().isEmpty());
    }

    void nestedPaletteNotificationSeesCommittedTheme()
    {
        auto *theme = md3e::ThemeController::instance();
        auto *palette = theme->colors();
        QObject receiver;
        int snapshots = 0;
        connect(palette, &md3e::ColorPalette::roleValueChanged, &receiver, [&] {
            ++snapshots;
            QCOMPARE(theme->dark(), palette->dark());
            QCOMPARE(theme->seedColor(), palette->sourceColor());
            QVERIFY(theme->errorString().isEmpty());
            if (snapshots == 1)
                theme->setSeedColor(QColor("#80112233"));
        });
        theme->setThemeMode("invalid");
        theme->setDark(false);
        QCOMPARE(snapshots, 2);
        QCOMPARE(theme->seedColor(), QColor("#80112233"));
        QVERIFY(!theme->dark());
    }

    void resetPublishesOneCompletePalette()
    {
        auto *theme = md3e::ThemeController::instance();
        const QColor original = theme->color("primary");
        theme->setColorSpec(2021);
        theme->setDark(false);
        QVERIFY(theme->setRole("primary", QColor("#123456")));
        QSignalSpy colors(theme, &md3e::ThemeController::colorsChanged);
        QSignalSpy overrides(theme, &md3e::ThemeController::roleOverridesChanged);
        theme->reset();
        QCOMPARE(colors.count(), 1);
        QCOMPARE(overrides.count(), 1);
        QVERIFY(theme->roleOverrides().isEmpty());
        QVERIFY(theme->dark());
        QCOMPARE(theme->colorSpec(), 2025);
        QCOMPARE(theme->color("primary"), original);
    }

    void manualOverridesWinOverEngine()
    {
        md3e::ThemeController *theme = md3e::ThemeController::instance();
        const QColor original = theme->color("primary");
        QVERIFY(theme->setRole(QStringLiteral("primary"), QColor(QStringLiteral("#123456"))));
        QCOMPARE(theme->color(QStringLiteral("primary")).name(QColor::HexRgb),
                 QStringLiteral("#123456"));
        theme->clearRoleOverrides();
        QCOMPARE(theme->color("primary"), original);
    }
};

QTEST_MAIN(ThemeColorTest)
#include "test_theme_color.moc"
