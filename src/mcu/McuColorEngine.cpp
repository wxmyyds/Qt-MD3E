#include "McuColorEngine.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <vector>

#include <QImage>
#include <QImageReader>

// Upstream C++ MCU (2021 building blocks: HCT, quantization, scoring).
#include "cpp/cam/hct.h"
#include "cpp/quantize/celebi.h"
#include "cpp/score/score.h"
#include "cpp/utils/utils.h"

// C++ implementation of the official Material Color Utilities dynamic-color specs (2021/2025).
#include "cirrus/color_spec.h"
#include "cirrus/dynamic_scheme.h"

namespace md3e {
namespace {

namespace mcu = material_color_utilities;
namespace ts = material_color_utilities::ts;

constexpr int kDecodeEdge = 128; // MD3 recommends ~112-128 px for quantization.
constexpr int kQuantizeColors = 128;

struct RoleEntry {
    const char *key;
    const ts::DynamicColor &(ts::ColorSpec2021::*accessor)() const;
};

constexpr RoleEntry kRoles[] = {
    {"surface", &ts::ColorSpec2021::surface},
    {"on_surface", &ts::ColorSpec2021::onSurface},
    {"on_surface_variant", &ts::ColorSpec2021::onSurfaceVariant},
    {"surface_dim", &ts::ColorSpec2021::surfaceDim},
    {"surface_bright", &ts::ColorSpec2021::surfaceBright},
    {"surface_container_lowest", &ts::ColorSpec2021::surfaceContainerLowest},
    {"surface_container_low", &ts::ColorSpec2021::surfaceContainerLow},
    {"surface_container", &ts::ColorSpec2021::surfaceContainer},
    {"surface_container_high", &ts::ColorSpec2021::surfaceContainerHigh},
    {"surface_container_highest", &ts::ColorSpec2021::surfaceContainerHighest},
    {"surface_tint", &ts::ColorSpec2021::surfaceTint},
    {"inverse_surface", &ts::ColorSpec2021::inverseSurface},
    {"inverse_on_surface", &ts::ColorSpec2021::inverseOnSurface},
    {"inverse_primary", &ts::ColorSpec2021::inversePrimary},
    {"outline", &ts::ColorSpec2021::outline},
    {"outline_variant", &ts::ColorSpec2021::outlineVariant},
    {"scrim", &ts::ColorSpec2021::scrim},
    {"shadow", &ts::ColorSpec2021::shadow},
    {"primary", &ts::ColorSpec2021::primary},
    {"on_primary", &ts::ColorSpec2021::onPrimary},
    {"primary_container", &ts::ColorSpec2021::primaryContainer},
    {"on_primary_container", &ts::ColorSpec2021::onPrimaryContainer},
    {"primary_fixed", &ts::ColorSpec2021::primaryFixed},
    {"primary_fixed_dim", &ts::ColorSpec2021::primaryFixedDim},
    {"on_primary_fixed", &ts::ColorSpec2021::onPrimaryFixed},
    {"on_primary_fixed_variant", &ts::ColorSpec2021::onPrimaryFixedVariant},
    {"secondary", &ts::ColorSpec2021::secondary},
    {"on_secondary", &ts::ColorSpec2021::onSecondary},
    {"secondary_container", &ts::ColorSpec2021::secondaryContainer},
    {"on_secondary_container", &ts::ColorSpec2021::onSecondaryContainer},
    {"secondary_fixed", &ts::ColorSpec2021::secondaryFixed},
    {"secondary_fixed_dim", &ts::ColorSpec2021::secondaryFixedDim},
    {"on_secondary_fixed", &ts::ColorSpec2021::onSecondaryFixed},
    {"on_secondary_fixed_variant", &ts::ColorSpec2021::onSecondaryFixedVariant},
    {"tertiary", &ts::ColorSpec2021::tertiary},
    {"on_tertiary", &ts::ColorSpec2021::onTertiary},
    {"tertiary_container", &ts::ColorSpec2021::tertiaryContainer},
    {"on_tertiary_container", &ts::ColorSpec2021::onTertiaryContainer},
    {"tertiary_fixed", &ts::ColorSpec2021::tertiaryFixed},
    {"tertiary_fixed_dim", &ts::ColorSpec2021::tertiaryFixedDim},
    {"on_tertiary_fixed", &ts::ColorSpec2021::onTertiaryFixed},
    {"on_tertiary_fixed_variant", &ts::ColorSpec2021::onTertiaryFixedVariant},
    {"error", &ts::ColorSpec2021::error},
    {"on_error", &ts::ColorSpec2021::onError},
    {"error_container", &ts::ColorSpec2021::errorContainer},
    {"on_error_container", &ts::ColorSpec2021::onErrorContainer},
};

ts::Variant variantForScheme(const QString &scheme)
{
    const QString canonical = ColorEngine::normalizeScheme(scheme);
    if (canonical == QStringLiteral("scheme-vibrant"))
        return ts::Variant::kVibrant;
    if (canonical == QStringLiteral("scheme-expressive"))
        return ts::Variant::kExpressive;
    if (canonical == QStringLiteral("scheme-content"))
        return ts::Variant::kContent;
    if (canonical == QStringLiteral("scheme-fidelity"))
        return ts::Variant::kFidelity;
    if (canonical == QStringLiteral("scheme-monochrome"))
        return ts::Variant::kMonochrome;
    if (canonical == QStringLiteral("scheme-neutral"))
        return ts::Variant::kNeutral;
    if (canonical == QStringLiteral("scheme-rainbow"))
        return ts::Variant::kRainbow;
    if (canonical == QStringLiteral("scheme-fruit-salad"))
        return ts::Variant::kFruitSalad;
    return ts::Variant::kTonalSpot;
}

QString hex6(uint32_t argb)
{
    return QStringLiteral("#%1").arg(argb & 0xffffff, 6, 16, QLatin1Char('0'));
}

int hexNibble(QChar c)
{
    const char ch = c.toLatin1();
    if (ch >= '0' && ch <= '9')
        return ch - '0';
    if (ch >= 'a' && ch <= 'f')
        return ch - 'a' + 10;
    if (ch >= 'A' && ch <= 'F')
        return ch - 'A' + 10;
    return -1;
}

} // namespace

McuColorEngine::McuColorEngine(QObject *parent) : ColorEngine(parent) {}
McuColorEngine::~McuColorEngine() = default;

McuColorEngine *createMcuColorEngine(QObject *parent)
{
    return new McuColorEngine(parent);
}

QVariantMap McuColorEngine::generateRoles(const QColor &seed, const QString &scheme, bool dark, int spec,
                                          double contrast) const
{
    if (!seed.isValid() || !std::isfinite(contrast) || ColorEngine::normalizeScheme(scheme).isEmpty()
        || (spec != 2021 && spec != 2025))
        return {};
    const uint32_t argb = seed.rgb();
    const ts::SpecVersion specVersion =
        ColorEngine::effectiveSpec(scheme, spec) == 2025 ? ts::SpecVersion::k2025 : ts::SpecVersion::k2021;
    ts::DynamicScheme dynamic(mcu::Hct(argb), variantForScheme(scheme), dark,
                              std::clamp(contrast, -1.0, 1.0), specVersion);
    const ts::ColorSpec2021 &specRef = ts::SpecFor(dynamic);

    QVariantMap roles;
    for (const RoleEntry &role : kRoles) {
        const auto &color = (specRef.*role.accessor)();
        roles.insert(QString::fromLatin1(role.key), hex6(color.GetArgb(dynamic)));
    }
    roles.insert(QStringLiteral("source_color"), seed.name(seed.alpha() == 255 ? QColor::HexRgb : QColor::HexArgb));
    return roles;
}

QColor McuColorEngine::seedFromImage(const QString &path) const
{
    QImageReader reader(path);
    reader.setAutoTransform(true);
    const QSize size = reader.size();
    if (size.width() > kDecodeEdge || size.height() > kDecodeEdge)
        reader.setScaledSize(size.scaled(kDecodeEdge, kDecodeEdge, Qt::KeepAspectRatio));
    QImage image = reader.read();
    if (image.isNull())
        return {};
    if (image.width() > kDecodeEdge || image.height() > kDecodeEdge)
        image = image.scaled(kDecodeEdge, kDecodeEdge, Qt::KeepAspectRatio, Qt::SmoothTransformation);
    image = image.convertToFormat(QImage::Format_ARGB32);

    std::vector<mcu::Argb> pixels;
    pixels.reserve(static_cast<std::size_t>(image.width()) * image.height());
    for (int y = 0; y < image.height(); ++y) {
        const auto *line = reinterpret_cast<const QRgb *>(image.constScanLine(y));
        for (int x = 0; x < image.width(); ++x)
            if (qAlpha(line[x]) == 255)
                pixels.push_back(line[x]);
    }

    const mcu::QuantizerResult quantized = mcu::QuantizeCelebi(pixels, kQuantizeColors);
    if (quantized.color_to_count.empty())
        return {};

    // Official MCU score: the same ranking Android's wallpaper picker uses.
    const std::vector<mcu::Argb> ranked = mcu::RankedSuggestions(quantized.color_to_count, {});
    return ranked.empty() ? QColor() : QColor::fromRgba(ranked.front());
}

QColor McuColorEngine::seedFromColorString(const QString &hex, bool *ok) const
{
    QString value = hex.trimmed();
    if (value.startsWith(QLatin1Char('#')))
        value.remove(0, 1);
    if (value.size() != 6 && value.size() != 8) {
        if (ok != nullptr) {
            *ok = false;
        }
        return {};
    }
    uint32_t parsed = 0;
    for (const QChar c : value) {
        const int nibble = hexNibble(c);
        if (nibble < 0) {
            if (ok != nullptr) {
                *ok = false;
            }
            return {};
        }
        parsed = (parsed << 4) | static_cast<uint32_t>(nibble);
    }
    if (ok != nullptr) {
        *ok = true;
    }
    return value.size() == 8 ? QColor::fromRgba(parsed) : QColor::fromRgb(parsed);
}

} // namespace md3e
