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
        const QColor onPrimary = palette.color(QStringLiteral("on_primary"));
        QCOMPARE(palette.color(QStringLiteral("colPrimary")), primary);
        QCOMPARE(palette.colLayer0(), palette.color(QStringLiteral("surface")));
        QCOMPARE(palette.colLayer2(), palette.color(QStringLiteral("surface_container")));
        QCOMPARE(palette.colLayer4(), palette.color(QStringLiteral("surface_container_highest")));
        QCOMPARE(palette.colSubtext(), palette.color(QStringLiteral("outline")));
        QCOMPARE(palette.colPrimaryHover(), md3e::ColorPalette::mix(primary, onPrimary, 0.08));
        QCOMPARE(palette.colPrimaryActive(), md3e::ColorPalette::mix(primary, onPrimary, 0.12));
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
        palette.setBaseRoles(generated, false);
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
