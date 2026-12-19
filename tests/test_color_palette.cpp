#include <QtTest>

#include <QColor>
#include <QJsonDocument>
#include <QJsonObject>
#include <QString>

#include "ColorEngine.h"
#include "ColorPalette.h"

namespace {

QJsonObject loadJson(const QString &path)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return {};
    return QJsonDocument::fromJson(file.readAll()).object();
}

} // namespace

class ColorPaletteTest : public QObject {
    Q_OBJECT

  private slots:
    void defaultsMatchBundledPalette_data()
    {
        QTest::addColumn<bool>("dark");
        QTest::addColumn<QString>("file");
        QTest::newRow("dark") << true << QStringLiteral(MD3E_DATA_DIR "/default-palette-dark.json");
        QTest::newRow("light") << false << QStringLiteral(MD3E_DATA_DIR "/default-palette-light.json");
    }

    void defaultsMatchBundledPalette()
    {
        QFETCH(bool, dark);
        QFETCH(QString, file);
        const QJsonObject payload = loadJson(file);
        QVERIFY(!payload.isEmpty());
        const QJsonObject expected = payload.value(QStringLiteral("roles")).toObject();
        QVERIFY(!expected.isEmpty());

        md3e::ColorPalette palette(nullptr);
        palette.resetToDefaults(dark);

        const QStringList roles = md3e::ColorPalette::roleNamesList();
        for (auto it = expected.begin(); it != expected.end(); ++it) {
            if (it.key() == QStringLiteral("source_color"))
                continue;
            const QColor got = palette.color(it.key());
            QCOMPARE(got.name(QColor::HexRgb), it.value().toString().toLower());
        }
        QCOMPARE(palette.sourceColor().name(QColor::HexRgb), QStringLiteral("#669cb1"));
        QCOMPARE(roles.size(), 49);
    }

    void derivedRolesFollowStateLayerModel()
    {
        md3e::ColorPalette palette(nullptr);
        palette.resetToDefaults(true);
        const QColor primary = palette.color(QStringLiteral("primary"));
        QCOMPARE(palette.color(QStringLiteral("colPrimary")), primary);
        QCOMPARE(palette.colLayer0(), palette.color(QStringLiteral("surface")));
        QCOMPARE(palette.colLayer2(), palette.color(QStringLiteral("surface_container")));
        QCOMPARE(palette.colLayer4(), palette.color(QStringLiteral("surface_container_highest")));
        QCOMPARE(palette.colSubtext(), palette.color(QStringLiteral("outline")));
        QCOMPARE(palette.colPrimaryHover().name(), QStringLiteral("#7dc4df"));
        const QStringList bases = {"Layer0", "Layer1", "Layer2", "Layer3", "Layer4", "Primary",
                                   "PrimaryContainer", "Secondary", "SecondaryContainer", "Tertiary",
                                   "TertiaryContainer", "Error", "ErrorContainer", "SurfaceContainerHighest"};
        for (const QString &base : bases) {
            const QString container = QStringLiteral("col") + base;
            const QString content = base == QStringLiteral("SurfaceContainerHighest")
                ? QStringLiteral("colOnSurface") : QStringLiteral("colOn") + base;
            QVERIFY(palette.setRole(container, QColor(Qt::white)));
            QVERIFY(palette.setRole(content, QColor(Qt::black)));
            QCOMPARE(palette.color(container + QStringLiteral("Hover")).name(), QStringLiteral("#ebebeb"));
            QCOMPARE(palette.color(container + QStringLiteral("Active")).name(), QStringLiteral("#e6e6e6"));
        }
    }

    void managedBaseRejectsExternalWrites()
    {
        md3e::ColorPalette palette(nullptr);
        const auto dark = md3e::ColorPalette::defaultRoles(true, QColor("#123456"));
        const auto light = md3e::ColorPalette::defaultRoles(false, QColor("#abcdef"));
        {
            QObject owner;
            QObject other;
            QVERIFY(palette.setBaseRoles(dark, true, false, &owner));
            QVERIFY(palette.setRole("primary", QColor("#445566")));
            QSignalSpy changes(&palette, &md3e::ColorPalette::roleValueChanged);
            QVERIFY(!palette.resetToDefaults(false));
            QVERIFY(!palette.setBaseRoles(light, false));
            QVERIFY(!palette.setBaseRoles(light, false, true, &other));
            QCOMPARE(changes.count(), 0);
            QVERIFY(palette.dark());
            QCOMPARE(palette.m3primary().name(), QStringLiteral("#445566"));
            QVERIFY(palette.setBaseRoles(light, false, false, &owner));
            QCOMPARE(changes.count(), 1);
            QVERIFY(!palette.dark());
            QCOMPARE(palette.m3primary().name(), QStringLiteral("#445566"));
        }
        QVERIFY(palette.resetToDefaults(true));
        QVERIFY(palette.dark());
        QVERIFY(palette.roleOverrides().isEmpty());
    }

    void invalidBatchIsAtomic()
    {
        md3e::ColorPalette palette(nullptr);
        palette.set_m3primary(QColor(Qt::green));
        const auto original = palette.roleOverrides();
        QSignalSpy changes(&palette, &md3e::ColorPalette::roleValueChanged);
        QSignalSpy sourceChanges(&palette, &md3e::ColorPalette::sourceColorChanged);
        bool ok = true;
        QVERIFY(!palette.applyOverrides({{"sourceColor", "#123456"}, {"primary", "red"}, {"zzz", "blue"}}, &ok));
        QVERIFY(!ok);
        QVERIFY(!palette.applyOverrides({{"primary", "blue"}, {"secondary", "invalid-color"}}));
        QVERIFY(!palette.applyOverrides({{"primary", "red"}, {"m3primary", "blue"}}));
        QCOMPARE(palette.roleOverrides(), original);
        QCOMPARE(changes.count(), 0);
        QCOMPARE(sourceChanges.count(), 0);
        QVERIFY(palette.applyOverrides({{"m3primary", "#80112233"}, {"colOnSurface", "red"}}, &ok));
        QVERIFY(ok);
        QCOMPARE(changes.count(), 1);
        QCOMPARE(palette.roles().value("primary").toString(), QStringLiteral("#80112233"));
        QCOMPARE(palette.roleOverrides().value("primary").toString(), QStringLiteral("#80112233"));
    }

    void canonicalNames()
    {
        md3e::ColorPalette palette(nullptr);
        for (const QString &role : palette.roleNames()) {
            const QString prop = palette.roleToProperty(role);
            QCOMPARE(md3e::ColorEngine::roleToProperty(role), prop);
            QCOMPARE(palette.propertyToRole(prop), role);
            QVERIFY(palette.hasRole(prop));
            QCOMPARE(palette.color(prop), palette.color(role));
        }
        QVERIFY(!palette.hasRole("m3Primary"));
        QVERIFY(!palette.hasRole("m3on_surface"));
        QVERIFY(!palette.hasRole("colprimary"));
        QVERIFY(!palette.setRole("m3Primary", QColor(Qt::red)));
        QVERIFY(palette.setRole(" m3primary ", QColor(Qt::blue)));
        palette.clearRole("primary");
        QVERIFY(palette.roleOverrides().isEmpty());
    }

    void explicitOverridesWinOverComputedValues()
    {
        md3e::ColorPalette palette(nullptr);
        palette.resetToDefaults(true);
        const QColor base = palette.color(QStringLiteral("primary"));
        QVERIFY(palette.setRole(QStringLiteral("primary"), QColor(QStringLiteral("#123456"))));
        QCOMPARE(palette.color(QStringLiteral("primary")).name(QColor::HexRgb), QStringLiteral("#123456"));
        QCOMPARE(palette.colPrimary().name(QColor::HexRgb), QStringLiteral("#123456"));
        QVERIFY(palette.setRole(QStringLiteral("colLayer3"), QColor(QStringLiteral("#abcdef"))));
        QCOMPARE(palette.colLayer3().name(QColor::HexRgb), QStringLiteral("#abcdef"));
        QVERIFY(!palette.setRole(QStringLiteral("no_such_role"), QColor(QStringLiteral("#000000"))));

        palette.clearOverrides();
        QCOMPARE(palette.color(QStringLiteral("primary")), base);
        QVERIFY(palette.color(QStringLiteral("colLayer3")).alpha() == 255);
    }

    void engineResultsReplaceBaseRolesAndKeepOverrides()
    {
        md3e::ColorPalette palette(nullptr);
        palette.resetToDefaults(true);
        QVERIFY(palette.setRole(QStringLiteral("primary"), QColor(QStringLiteral("#00ff00"))));
        palette.resetToDefaults(true);
        QCOMPARE(palette.m3primary().name(QColor::HexRgb),
                 md3e::ColorPalette::defaultDark().at(21).name());

        QVariantMap generated;
        for (const QString &role : md3e::ColorPalette::roleNamesList())
            generated.insert(role, QStringLiteral("#112233"));
        generated.insert(QStringLiteral("source_color"), QStringLiteral("#445566"));
        const auto original = palette.roles();
        QVariantMap partial = generated;
        partial.remove("source_color");
        QVERIFY(!palette.setBaseRoles(partial, false));
        partial = generated;
        partial.remove("primary");
        QVERIFY(!palette.setBaseRoles(partial, false));
        QCOMPARE(palette.roles(), original);
        QVERIFY(palette.dark());
        QVERIFY(palette.setBaseRoles(generated, false));
        QCOMPARE(palette.m3primary().name(QColor::HexRgb), QStringLiteral("#112233"));
        QCOMPARE(palette.sourceColor().name(QColor::HexRgb), QStringLiteral("#445566"));
        QVERIFY(!palette.dark());
    }

    void roleNameHelpersCoverAllForms()
    {
        QCOMPARE(md3e::ColorPalette::snakeToM3(QStringLiteral("on_surface_variant")),
                 QStringLiteral("m3onSurfaceVariant"));
        QCOMPARE(md3e::ColorPalette::roleToProperty(QStringLiteral("on_surface")),
                 QStringLiteral("m3onSurface"));
        QCOMPARE(md3e::ColorPalette::roleToProperty(QStringLiteral("m3onSurface")),
                 QStringLiteral("m3onSurface"));
        QCOMPARE(md3e::ColorPalette::propertyToRole(QStringLiteral("m3surfaceContainerHigh")),
                 QStringLiteral("surface_container_high"));
        QCOMPARE(md3e::ColorPalette::roleToProperty(QStringLiteral("background")),
                 QStringLiteral("m3background"));
        QVERIFY(md3e::ColorPalette::roleToProperty(QStringLiteral("no_such_role")).isEmpty());
    }
};

QTEST_MAIN(ColorPaletteTest)
#include "test_color_palette.moc"
