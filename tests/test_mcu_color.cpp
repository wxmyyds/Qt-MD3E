#include <QtTest>

#include <algorithm>
#include <cmath>
#include <cstdint>

#include <QFile>
#include <QImage>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonValue>
#include <QString>
#include <QTemporaryDir>
#include <limits>

#include "McuColorEngine.h"

// Verifies that the bundled MCU engine reproduces the official
// material-color-utilities roles (tests/data/mcu_reference.json was generated
// from the upstream JavaScript package). A single channel may differ by one
// due to floating-point rounding; that is the port's documented bound.

namespace {

int channelDiff(const QString &a, const QString &b)
{
    const int av = a.mid(1).toInt(nullptr, 16);
    const int bv = b.mid(1).toInt(nullptr, 16);
    int worst = 0;
    for (int shift = 0; shift <= 16; shift += 8) {
        const int ca = (av >> shift) & 0xff;
        const int cb = (bv >> shift) & 0xff;
        worst = std::max(worst, std::abs(ca - cb));
    }
    return worst;
}

} // namespace

class McuColorTest : public QObject {
    Q_OBJECT

  private slots:
    void rolesMatchOfficialReference()
    {
        QFile file(QStringLiteral(MD3E_MCU_REFERENCE));
        QVERIFY2(file.open(QIODevice::ReadOnly), qPrintable(file.errorString()));
        const QJsonObject root = QJsonDocument::fromJson(file.readAll()).object();
        const QJsonArray cases = root["cases"].toArray();
        QVERIFY(!cases.isEmpty());

        md3e::McuColorEngine engine;
        int checked = 0;
        for (const QJsonValue &caseValue : cases) {
            const QJsonObject c = caseValue.toObject();
            const QString seed = c["seed"].toString();
            const bool dark = c["dark"].toBool();
            const int spec = c["spec"].toString().toInt();
            bool ok = false;
            const QColor seedColor = engine.seedFromColorString(seed, &ok);
            QVERIFY(ok);
            const QVariantMap roles = engine.generateRoles(seedColor, c["scheme"].toString(), dark, spec, 0.0);

            QJsonObject expected = c["roles"].toObject();
            expected.remove("background");
            expected.remove("on_background");
            expected.remove("surface_variant");
            QCOMPARE(expected.size(), 46);
            QCOMPARE(roles.size(), expected.size() + 1);
            QCOMPARE(roles.value("source_color").toString(), seed);
            for (auto it = expected.begin(); it != expected.end(); ++it) {
                QVERIFY2(roles.contains(it.key()), qPrintable("missing role " + it.key()));
                const QString produced = roles.value(it.key()).toString();
                const QString want = it.value().toString();
                const int diff = channelDiff(produced, want);
                const QString context =
                    QStringLiteral("seed %1 spec %2 dark %3 role %4: got %5 want %6 (diff %7)")
                        .arg(seed)
                        .arg(spec)
                        .arg(dark ? QStringLiteral("true") : QStringLiteral("false"))
                        .arg(it.key(), produced, want)
                        .arg(diff);
                QVERIFY2(diff <= 1, qPrintable(context));
                ++checked;
            }
        }
        QCOMPARE(checked, 46 * cases.size());
    }

    void defaultPaletteMatchesMcuForDefaultSeed()
    {
        md3e::McuColorEngine engine;
        const QVariantMap dark =
            engine.generateRoles(QColor(QStringLiteral("#669cb1")), QStringLiteral("scheme-tonal-spot"), true, 2021, 0.0);
        QCOMPARE(dark.value(QStringLiteral("primary")).toString(), QStringLiteral("#88d0ec"));
        QCOMPARE(dark.value(QStringLiteral("surface_container")).toString(), QStringLiteral("#1b2023"));
        QCOMPARE(dark.value(QStringLiteral("source_color")).toString(), QStringLiteral("#669cb1"));
        const QVariantMap light =
            engine.generateRoles(QColor(QStringLiteral("#669cb1")), QStringLiteral("scheme-tonal-spot"), false, 2021, 0.0);
        QCOMPARE(light.value(QStringLiteral("primary")).toString(), QStringLiteral("#09677f"));
    }

    void spec2025OnlyAppliesToSupportedSchemes()
    {
        QVERIFY(md3e::ColorEngine::schemeSupportsSpec(QStringLiteral("scheme-tonal-spot"), 2025));
        QVERIFY(md3e::ColorEngine::schemeSupportsSpec(QStringLiteral("scheme-expressive"), 2025));
        QVERIFY(!md3e::ColorEngine::schemeSupportsSpec(QStringLiteral("scheme-rainbow"), 2025));
        QCOMPARE(md3e::ColorEngine::effectiveSpec(QStringLiteral("scheme-rainbow"), 2025), 2021);
        QCOMPARE(md3e::ColorEngine::effectiveSpec(QStringLiteral("scheme-tonal-spot"), 2025), 2025);
    }

    void imageSeedMatchesOfficialReference()
    {
        // The PNGs are fixtures; the expected seeds come from the official
        // material-color-utilities JS package (Celebi quantize + Score).
        // The C++ engine decodes images the way a native app would, then runs
        // the same quantize + score pipeline.
        md3e::McuColorEngine engine;
        const QColor image = engine.seedFromImage(
            QStringLiteral(MD3E_DATA_DIR "/mcu_seed_image.png"));
        QVERIFY(image.isValid());
        QVERIFY2(channelDiff(image.name(QColor::HexRgb), QStringLiteral("#4a672d")) <= 1,
                 qPrintable(image.name(QColor::HexRgb)));

        const QColor gradient = engine.seedFromImage(
            QStringLiteral(MD3E_DATA_DIR "/mcu_seed_gradient.png"));
        QVERIFY(gradient.isValid());
        QVERIFY2(channelDiff(gradient.name(QColor::HexRgb), QStringLiteral("#8b65a4")) <= 1,
                 qPrintable(gradient.name(QColor::HexRgb)));
    }

    void seedMetadataAndValidation()
    {
        md3e::McuColorEngine engine;
        const auto seed = engine.seedFromColorString("#80112233");
        QCOMPARE(seed, QColor("#80112233"));
        const auto scheme = QStringLiteral("scheme-tonal-spot");
        const auto roles = engine.generateRoles(seed, scheme, false, 2021, 0);
        QCOMPARE(roles.value("source_color").toString(), QStringLiteral("#80112233"));
        QCOMPARE(roles.value("primary"), engine.generateRoles(QColor("#112233"), scheme, false, 2021, 0).value("primary"));
        QVERIFY(engine.generateRoles(seed, scheme, false, 2021, std::numeric_limits<double>::quiet_NaN()).isEmpty());
        QVERIFY(engine.generateRoles(seed, "invalid", false, 2021, 0).isEmpty());
        QVERIFY(engine.generateRoles(seed, scheme, false, 2024, 0).isEmpty());
    }

    void imageSeedUsesOnlyOpaquePixels()
    {
        md3e::McuColorEngine engine;
        QTemporaryDir directory;
        QVERIFY(directory.isValid());
        const auto path = directory.filePath("seed.png");
        QImage image(32, 32, QImage::Format_ARGB32);
        for (int alpha : {0, 128, 254}) {
            image.fill(qRgba(255, 0, 0, alpha));
            QVERIFY(image.save(path));
            QVERIFY(!engine.seedFromImage(path).isValid());
            image.setPixel(2, 3, qRgb(0, 255, 0));
            QVERIFY(image.save(path));
            QCOMPARE(engine.seedFromImage(path), QColor(Qt::green));
        }
    }

    void imageSeedRejectsMissingFile()
    {
        md3e::McuColorEngine engine;
        QVERIFY(!engine.seedFromImage(QStringLiteral("/nonexistent/seed.png")).isValid());
    }

    void invalidSeedIsRejected()
    {
        md3e::McuColorEngine engine;
        bool ok = true;
        QVERIFY(!engine.seedFromColorString(QStringLiteral("nope"), &ok).isValid());
        QVERIFY(!ok);
        QVERIFY(!engine.seedFromColorString(QStringLiteral("#12345"), &ok).isValid());
    }
};

QTEST_MAIN(McuColorTest)
#include "test_mcu_color.moc"
