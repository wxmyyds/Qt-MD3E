#include <QtTest>

#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QMetaProperty>

#include "ColorEngine.h"
#include "ColorPalette.h"

using md3e::ColorEngine;
using md3e::ColorPalette;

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
        QFile input(file);
        QVERIFY(input.open(QIODevice::ReadOnly));
        const auto payload = QJsonDocument::fromJson(input.readAll()).object();
        const auto expected = payload.value("roles").toObject();
        QCOMPARE(expected.size(), 46);
        ColorPalette palette(nullptr);
        QVERIFY(palette.resetToDefaults(dark));
        QCOMPARE(palette.sourceColor().name(), payload.value("seed").toString());
        QCOMPARE(palette.roleNames().size(), 46);
        QCOMPARE(palette.roles().size(), 46);
        QCOMPARE(ColorEngine::roleNames().size(), 46);
        for (auto it = expected.begin(); it != expected.end(); ++it) {
            QVERIFY(ColorEngine::roleNames().contains(it.key()));
            const QString name = ColorEngine::roleToProperty(it.key());
            QCOMPARE(ColorEngine::propertyToRole(name), it.key());
            QVERIFY(palette.roleNames().contains(name));
            const QColor want(it.value().toString());
            QCOMPARE(palette.defaultColor(name, dark), want);
            QCOMPARE(palette.color(name), want);
            QCOMPARE(palette.roles().value(name).toString(), want.name());
            QCOMPARE(palette.property(name.toLatin1().constData()).value<QColor>(), want);
        }
    }

    void publicRoleContract()
    {
        ColorPalette palette(nullptr);
        const auto *meta = palette.metaObject();
        int writable = 0;
        for (int i = meta->propertyOffset(); i < meta->propertyCount(); ++i) {
            const auto property = meta->property(i);
            if (!property.isWritable())
                continue;
            const QString name = QString::fromLatin1(property.name());
            QVERIFY(palette.hasRole(name));
            const QColor color = QColor::fromRgb(20, 60, ++writable);
            QVERIFY(property.write(&palette, color));
            QCOMPARE(palette.color(name), color);
        }
        QCOMPARE(writable, 46);
        QCOMPARE(palette.roleOverrides().size(), 46);
        QCOMPARE(ColorEngine::roleToProperty("on_surface_variant"), QStringLiteral("onSurfaceVariant"));
        QCOMPARE(ColorEngine::propertyToRole("inverseOnSurface"), QStringLiteral("inverse_on_surface"));
        QVERIFY(ColorEngine::roleToProperty("source_color").isEmpty());
        QVERIFY(ColorEngine::propertyToRole("sourceColor").isEmpty());
        for (const char *name : {"m3primary", "colPrimary", "colLayer0", "colPrimaryHover", "colPrimaryActive",
                                 "background", "onBackground", "surfaceVariant", "on_primary", "source_color"}) {
            QCOMPARE(meta->indexOfProperty(name), -1);
            QVERIFY(!palette.hasRole(name));
            QVERIFY(!palette.color(name).isValid());
            QVERIFY(!palette.setRole(name, QColor(Qt::red)));
        }
    }

    void managedBaseRejectsExternalWrites()
    {
        ColorPalette palette(nullptr);
        const auto dark = ColorPalette::defaultRoles(true, QColor("#123456"));
        const auto light = ColorPalette::defaultRoles(false, QColor("#abcdef"));
        {
            QObject owner;
            QObject other;
            QVERIFY(palette.setBaseRoles(dark, true, false, &owner));
            palette.setPrimary(QColor("#445566"));
            QSignalSpy changes(&palette, &ColorPalette::roleValueChanged);
            QVERIFY(!palette.resetToDefaults(false));
            QVERIFY(!palette.setBaseRoles(light, false));
            QVERIFY(!palette.setBaseRoles(light, false, true, &other));
            QCOMPARE(changes.count(), 0);
            QVERIFY(palette.dark());
            QCOMPARE(palette.primary().name(), QStringLiteral("#445566"));
            QVERIFY(palette.setBaseRoles(light, false, false, &owner));
            QCOMPARE(changes.count(), 1);
            QVERIFY(!palette.dark());
            QCOMPARE(palette.primary().name(), QStringLiteral("#445566"));
        }
        QVERIFY(palette.resetToDefaults(true));
        QVERIFY(palette.dark());
        QVERIFY(palette.roleOverrides().isEmpty());
    }

    void invalidBatchIsAtomic()
    {
        ColorPalette palette(nullptr);
        palette.setPrimary(QColor(Qt::green));
        const auto original = palette.roleOverrides();
        QSignalSpy changes(&palette, &ColorPalette::roleValueChanged);
        QSignalSpy overrides(&palette, &ColorPalette::overridesChanged);
        QSignalSpy sourceChanges(&palette, &ColorPalette::sourceColorChanged);
        QVERIFY(!palette.applyOverrides({{"primary", "red"}, {"zzz", "blue"}}));
        QVERIFY(!palette.applyOverrides({{"primary", "blue"}, {"secondary", "invalid-color"}}));
        QVERIFY(!palette.applyOverrides({{"primary", "red"}, {"sourceColor", "blue"}}));
        QCOMPARE(palette.roleOverrides(), original);
        QCOMPARE(changes.count(), 0);
        QCOMPARE(overrides.count(), 0);
        QCOMPARE(sourceChanges.count(), 0);
        QVERIFY(palette.applyOverrides({{"primary", "#80112233"}, {"onSurface", "red"}}));
        QCOMPARE(changes.count(), 1);
        QCOMPARE(overrides.count(), 1);
        QCOMPARE(palette.roles().value("primary").toString(), QStringLiteral("#80112233"));
        QCOMPARE(palette.roleOverrides().value("primary").toString(), QStringLiteral("#80112233"));
        QCOMPARE(palette.onSurface(), QColor(Qt::red));
    }

    void engineResultsReplaceBaseRolesAndKeepOverrides()
    {
        ColorPalette palette(nullptr);
        const auto generated = ColorPalette::defaultRoles(false, QColor("#445566"));
        QCOMPARE(generated.size(), 47);
        palette.setOnPrimary(QColor("#80123456"));
        const auto original = palette.roles();
        QSignalSpy changes(&palette, &ColorPalette::roleValueChanged);
        for (const auto *key : {"source_color", "primary", "on_primary"}) {
            auto partial = generated;
            partial.remove(key);
            QVERIFY(!palette.setBaseRoles(partial, false, true));
            partial.insert(key, "not-a-color");
            QVERIFY(!palette.setBaseRoles(partial, false, true));
        }
        auto extra = generated;
        extra.insert("background", "#123456");
        QVERIFY(!palette.setBaseRoles(extra, false, true));
        QCOMPARE(changes.count(), 0);
        QCOMPARE(palette.roles(), original);
        QVERIFY(palette.dark());
        QVERIFY(palette.setBaseRoles(generated, false));
        QCOMPARE(changes.count(), 1);
        QCOMPARE(palette.primary().name(), QStringLiteral("#09677f"));
        QCOMPARE(palette.sourceColor().name(), QStringLiteral("#445566"));
        QCOMPARE(palette.onPrimary(), QColor("#80123456"));
        QVERIFY(!palette.dark());
        palette.clearRole("onPrimary");
        QCOMPARE(palette.onPrimary(), palette.defaultColor("onPrimary", false));
    }
};

QTEST_MAIN(ColorPaletteTest)
#include "test_color_palette.moc"
