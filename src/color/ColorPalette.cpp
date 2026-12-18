#include "ColorPalette.h"
#include <QQmlEngine>

#include <algorithm>

namespace md3e {
namespace {

const char *const kRoleNames[] = {
    "background",
    "on_background",
    "surface",
    "on_surface",
    "surface_variant",
    "on_surface_variant",
    "surface_dim",
    "surface_bright",
    "surface_container_lowest",
    "surface_container_low",
    "surface_container",
    "surface_container_high",
    "surface_container_highest",
    "surface_tint",
    "inverse_surface",
    "inverse_on_surface",
    "inverse_primary",
    "outline",
    "outline_variant",
    "scrim",
    "shadow",
    "primary",
    "on_primary",
    "primary_container",
    "on_primary_container",
    "primary_fixed",
    "primary_fixed_dim",
    "on_primary_fixed",
    "on_primary_fixed_variant",
    "secondary",
    "on_secondary",
    "secondary_container",
    "on_secondary_container",
    "secondary_fixed",
    "secondary_fixed_dim",
    "on_secondary_fixed",
    "on_secondary_fixed_variant",
    "tertiary",
    "on_tertiary",
    "tertiary_container",
    "on_tertiary_container",
    "tertiary_fixed",
    "tertiary_fixed_dim",
    "on_tertiary_fixed",
    "on_tertiary_fixed_variant",
    "error",
    "on_error",
    "error_container",
    "on_error_container",
};

const char *const kRoleValuesDark[] = {
    "#0f1416",
    "#dee3e6",
    "#0f1416",
    "#dee3e6",
    "#40484c",
    "#bfc8cc",
    "#0f1416",
    "#353a3d",
    "#0a0f11",
    "#171c1f",
    "#1b2023",
    "#252b2d",
    "#303638",
    "#88d0ec",
    "#dee3e6",
    "#2c3134",
    "#09677f",
    "#8a9296",
    "#40484c",
    "#000000",
    "#000000",
    "#88d0ec",
    "#003544",
    "#004d61",
    "#b8eaff",
    "#b8eaff",
    "#88d0ec",
    "#001f28",
    "#004d61",
    "#b3cad5",
    "#1e333c",
    "#354a53",
    "#cfe6f1",
    "#cfe6f1",
    "#b3cad5",
    "#071e26",
    "#354a53",
    "#c3c3eb",
    "#2c2d4d",
    "#434465",
    "#e1e0ff",
    "#e1e0ff",
    "#c3c3eb",
    "#171837",
    "#434465",
    "#ffb4ab",
    "#690005",
    "#93000a",
    "#ffdad6",
};

const char *const kRoleValuesLight[] = {
    "#f5fafd",
    "#171c1f",
    "#f5fafd",
    "#171c1f",
    "#dce4e8",
    "#40484c",
    "#d6dbde",
    "#f5fafd",
    "#ffffff",
    "#f0f4f7",
    "#eaeef2",
    "#e4e9ec",
    "#dee3e6",
    "#09677f",
    "#2c3134",
    "#edf1f4",
    "#88d0ec",
    "#70787c",
    "#bfc8cc",
    "#000000",
    "#000000",
    "#09677f",
    "#ffffff",
    "#b8eaff",
    "#004d61",
    "#b8eaff",
    "#88d0ec",
    "#001f28",
    "#004d61",
    "#4c626b",
    "#ffffff",
    "#cfe6f1",
    "#354a53",
    "#cfe6f1",
    "#b3cad5",
    "#071e26",
    "#354a53",
    "#5b5b7e",
    "#ffffff",
    "#e1e0ff",
    "#434465",
    "#e1e0ff",
    "#c3c3eb",
    "#171837",
    "#434465",
    "#ba1a1a",
    "#ffffff",
    "#ffdad6",
    "#93000a",
};

constexpr int kRoleCount = static_cast<int>(sizeof(kRoleNames) / sizeof(kRoleNames[0]));

qreal clamp01(qreal value)
{
    return std::clamp(value, 0.0, 1.0);
}

QVector<QColor> colorsFrom(const char *const *hex)
{
    QVector<QColor> result;
    result.reserve(kRoleCount);
    for (int i = 0; i < kRoleCount; ++i)
        result.append(QColor(QString::fromLatin1(hex[i])));
    return result;
}

QString camelToSnake(const QString &name)
{
    QString snake;
    for (const QChar ch : name) {
        if (ch.isUpper()) {
            if (!snake.isEmpty())
                snake += QLatin1Char('_');
            snake += ch.toLower();
        } else {
            snake += ch;
        }
    }
    return snake;
}

} // namespace

ColorPalette::ColorPalette(QObject *parent) : QObject(parent)
{
    m_values = defaultDark();
    m_sourceColor = QColor(QStringLiteral("#669cb1"));
}

ColorPalette *ColorPalette::instance()
{
    static ColorPalette palette(nullptr);
    return &palette;
}

ColorPalette *ColorPalette::create(QQmlEngine *, QJSEngine *)
{
    QQmlEngine::setObjectOwnership(instance(), QQmlEngine::CppOwnership);
    return instance();
}

QStringList ColorPalette::roleNames() const { return roleNamesList(); }

QVector<QColor> const &ColorPalette::defaultDark()
{
    static const QVector<QColor> values = colorsFrom(kRoleValuesDark);
    return values;
}

QVector<QColor> const &ColorPalette::defaultLight()
{
    static const QVector<QColor> values = colorsFrom(kRoleValuesLight);
    return values;
}

QColor ColorPalette::sourceColor() const { return m_sourceColor; }

void ColorPalette::setSourceColor(const QColor &color)
{
    if (!color.isValid() || m_sourceColor == color)
        return;
    m_sourceColor = color;
    emit sourceColorChanged();
}

bool ColorPalette::dark() const { return m_dark; }

void ColorPalette::setDark(bool dark)
{
    if (m_dark == dark)
        return;
    m_dark = dark;
    emit darkChanged();
}

QObject *ColorPalette::colors() { return this; }

QColor ColorPalette::raw(const char *role) const
{
    const QColor ov = overrideFor(role);
    if (ov.isValid())
        return ov;
    for (int i = 0; i < kRoleCount; ++i) {
        if (qstrcmp(kRoleNames[i], role) == 0)
            return m_values.at(i);
    }
    return {};
}

QColor ColorPalette::overrideFor(const char *name) const
{
    const auto it = m_overrides.constFind(QString::fromLatin1(name));
    return it == m_overrides.constEnd() ? QColor() : it.value();
}

QColor ColorPalette::m3background() const
{
    return m_overrides.value(QStringLiteral("background"), m_values.at(0));
}

void ColorPalette::set_m3background(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("background"), m_values.at(0)) == color)
        return;
    m_overrides.insert(QStringLiteral("background"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("background"));
}

QColor ColorPalette::m3onBackground() const
{
    return m_overrides.value(QStringLiteral("on_background"), m_values.at(1));
}

void ColorPalette::set_m3onBackground(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_background"), m_values.at(1)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_background"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_background"));
}

QColor ColorPalette::m3surface() const
{
    return m_overrides.value(QStringLiteral("surface"), m_values.at(2));
}

void ColorPalette::set_m3surface(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("surface"), m_values.at(2)) == color)
        return;
    m_overrides.insert(QStringLiteral("surface"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("surface"));
}

QColor ColorPalette::m3onSurface() const
{
    return m_overrides.value(QStringLiteral("on_surface"), m_values.at(3));
}

void ColorPalette::set_m3onSurface(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_surface"), m_values.at(3)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_surface"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_surface"));
}

QColor ColorPalette::m3surfaceVariant() const
{
    return m_overrides.value(QStringLiteral("surface_variant"), m_values.at(4));
}

void ColorPalette::set_m3surfaceVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("surface_variant"), m_values.at(4)) == color)
        return;
    m_overrides.insert(QStringLiteral("surface_variant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("surface_variant"));
}

QColor ColorPalette::m3onSurfaceVariant() const
{
    return m_overrides.value(QStringLiteral("on_surface_variant"), m_values.at(5));
}

void ColorPalette::set_m3onSurfaceVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_surface_variant"), m_values.at(5)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_surface_variant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_surface_variant"));
}

QColor ColorPalette::m3surfaceDim() const
{
    return m_overrides.value(QStringLiteral("surface_dim"), m_values.at(6));
}

void ColorPalette::set_m3surfaceDim(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("surface_dim"), m_values.at(6)) == color)
        return;
    m_overrides.insert(QStringLiteral("surface_dim"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("surface_dim"));
}

QColor ColorPalette::m3surfaceBright() const
{
    return m_overrides.value(QStringLiteral("surface_bright"), m_values.at(7));
}

void ColorPalette::set_m3surfaceBright(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("surface_bright"), m_values.at(7)) == color)
        return;
    m_overrides.insert(QStringLiteral("surface_bright"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("surface_bright"));
}

QColor ColorPalette::m3surfaceContainerLowest() const
{
    return m_overrides.value(QStringLiteral("surface_container_lowest"), m_values.at(8));
}

void ColorPalette::set_m3surfaceContainerLowest(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("surface_container_lowest"), m_values.at(8)) == color)
        return;
    m_overrides.insert(QStringLiteral("surface_container_lowest"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("surface_container_lowest"));
}

QColor ColorPalette::m3surfaceContainerLow() const
{
    return m_overrides.value(QStringLiteral("surface_container_low"), m_values.at(9));
}

void ColorPalette::set_m3surfaceContainerLow(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("surface_container_low"), m_values.at(9)) == color)
        return;
    m_overrides.insert(QStringLiteral("surface_container_low"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("surface_container_low"));
}

QColor ColorPalette::m3surfaceContainer() const
{
    return m_overrides.value(QStringLiteral("surface_container"), m_values.at(10));
}

void ColorPalette::set_m3surfaceContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("surface_container"), m_values.at(10)) == color)
        return;
    m_overrides.insert(QStringLiteral("surface_container"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("surface_container"));
}

QColor ColorPalette::m3surfaceContainerHigh() const
{
    return m_overrides.value(QStringLiteral("surface_container_high"), m_values.at(11));
}

void ColorPalette::set_m3surfaceContainerHigh(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("surface_container_high"), m_values.at(11)) == color)
        return;
    m_overrides.insert(QStringLiteral("surface_container_high"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("surface_container_high"));
}

QColor ColorPalette::m3surfaceContainerHighest() const
{
    return m_overrides.value(QStringLiteral("surface_container_highest"), m_values.at(12));
}

void ColorPalette::set_m3surfaceContainerHighest(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("surface_container_highest"), m_values.at(12)) == color)
        return;
    m_overrides.insert(QStringLiteral("surface_container_highest"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("surface_container_highest"));
}

QColor ColorPalette::m3surfaceTint() const
{
    return m_overrides.value(QStringLiteral("surface_tint"), m_values.at(13));
}

void ColorPalette::set_m3surfaceTint(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("surface_tint"), m_values.at(13)) == color)
        return;
    m_overrides.insert(QStringLiteral("surface_tint"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("surface_tint"));
}

QColor ColorPalette::m3inverseSurface() const
{
    return m_overrides.value(QStringLiteral("inverse_surface"), m_values.at(14));
}

void ColorPalette::set_m3inverseSurface(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("inverse_surface"), m_values.at(14)) == color)
        return;
    m_overrides.insert(QStringLiteral("inverse_surface"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("inverse_surface"));
}

QColor ColorPalette::m3inverseOnSurface() const
{
    return m_overrides.value(QStringLiteral("inverse_on_surface"), m_values.at(15));
}

void ColorPalette::set_m3inverseOnSurface(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("inverse_on_surface"), m_values.at(15)) == color)
        return;
    m_overrides.insert(QStringLiteral("inverse_on_surface"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("inverse_on_surface"));
}

QColor ColorPalette::m3inversePrimary() const
{
    return m_overrides.value(QStringLiteral("inverse_primary"), m_values.at(16));
}

void ColorPalette::set_m3inversePrimary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("inverse_primary"), m_values.at(16)) == color)
        return;
    m_overrides.insert(QStringLiteral("inverse_primary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("inverse_primary"));
}

QColor ColorPalette::m3outline() const
{
    return m_overrides.value(QStringLiteral("outline"), m_values.at(17));
}

void ColorPalette::set_m3outline(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("outline"), m_values.at(17)) == color)
        return;
    m_overrides.insert(QStringLiteral("outline"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("outline"));
}

QColor ColorPalette::m3outlineVariant() const
{
    return m_overrides.value(QStringLiteral("outline_variant"), m_values.at(18));
}

void ColorPalette::set_m3outlineVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("outline_variant"), m_values.at(18)) == color)
        return;
    m_overrides.insert(QStringLiteral("outline_variant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("outline_variant"));
}

QColor ColorPalette::m3scrim() const
{
    return m_overrides.value(QStringLiteral("scrim"), m_values.at(19));
}

void ColorPalette::set_m3scrim(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("scrim"), m_values.at(19)) == color)
        return;
    m_overrides.insert(QStringLiteral("scrim"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("scrim"));
}

QColor ColorPalette::m3shadow() const
{
    return m_overrides.value(QStringLiteral("shadow"), m_values.at(20));
}

void ColorPalette::set_m3shadow(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("shadow"), m_values.at(20)) == color)
        return;
    m_overrides.insert(QStringLiteral("shadow"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("shadow"));
}

QColor ColorPalette::m3primary() const
{
    return m_overrides.value(QStringLiteral("primary"), m_values.at(21));
}

void ColorPalette::set_m3primary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("primary"), m_values.at(21)) == color)
        return;
    m_overrides.insert(QStringLiteral("primary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("primary"));
}

QColor ColorPalette::m3onPrimary() const
{
    return m_overrides.value(QStringLiteral("on_primary"), m_values.at(22));
}

void ColorPalette::set_m3onPrimary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_primary"), m_values.at(22)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_primary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_primary"));
}

QColor ColorPalette::m3primaryContainer() const
{
    return m_overrides.value(QStringLiteral("primary_container"), m_values.at(23));
}

void ColorPalette::set_m3primaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("primary_container"), m_values.at(23)) == color)
        return;
    m_overrides.insert(QStringLiteral("primary_container"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("primary_container"));
}

QColor ColorPalette::m3onPrimaryContainer() const
{
    return m_overrides.value(QStringLiteral("on_primary_container"), m_values.at(24));
}

void ColorPalette::set_m3onPrimaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_primary_container"), m_values.at(24)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_primary_container"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_primary_container"));
}

QColor ColorPalette::m3primaryFixed() const
{
    return m_overrides.value(QStringLiteral("primary_fixed"), m_values.at(25));
}

void ColorPalette::set_m3primaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("primary_fixed"), m_values.at(25)) == color)
        return;
    m_overrides.insert(QStringLiteral("primary_fixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("primary_fixed"));
}

QColor ColorPalette::m3primaryFixedDim() const
{
    return m_overrides.value(QStringLiteral("primary_fixed_dim"), m_values.at(26));
}

void ColorPalette::set_m3primaryFixedDim(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("primary_fixed_dim"), m_values.at(26)) == color)
        return;
    m_overrides.insert(QStringLiteral("primary_fixed_dim"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("primary_fixed_dim"));
}

QColor ColorPalette::m3onPrimaryFixed() const
{
    return m_overrides.value(QStringLiteral("on_primary_fixed"), m_values.at(27));
}

void ColorPalette::set_m3onPrimaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_primary_fixed"), m_values.at(27)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_primary_fixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_primary_fixed"));
}

QColor ColorPalette::m3onPrimaryFixedVariant() const
{
    return m_overrides.value(QStringLiteral("on_primary_fixed_variant"), m_values.at(28));
}

void ColorPalette::set_m3onPrimaryFixedVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_primary_fixed_variant"), m_values.at(28)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_primary_fixed_variant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_primary_fixed_variant"));
}

QColor ColorPalette::m3secondary() const
{
    return m_overrides.value(QStringLiteral("secondary"), m_values.at(29));
}

void ColorPalette::set_m3secondary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("secondary"), m_values.at(29)) == color)
        return;
    m_overrides.insert(QStringLiteral("secondary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("secondary"));
}

QColor ColorPalette::m3onSecondary() const
{
    return m_overrides.value(QStringLiteral("on_secondary"), m_values.at(30));
}

void ColorPalette::set_m3onSecondary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_secondary"), m_values.at(30)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_secondary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_secondary"));
}

QColor ColorPalette::m3secondaryContainer() const
{
    return m_overrides.value(QStringLiteral("secondary_container"), m_values.at(31));
}

void ColorPalette::set_m3secondaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("secondary_container"), m_values.at(31)) == color)
        return;
    m_overrides.insert(QStringLiteral("secondary_container"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("secondary_container"));
}

QColor ColorPalette::m3onSecondaryContainer() const
{
    return m_overrides.value(QStringLiteral("on_secondary_container"), m_values.at(32));
}

void ColorPalette::set_m3onSecondaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_secondary_container"), m_values.at(32)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_secondary_container"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_secondary_container"));
}

QColor ColorPalette::m3secondaryFixed() const
{
    return m_overrides.value(QStringLiteral("secondary_fixed"), m_values.at(33));
}

void ColorPalette::set_m3secondaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("secondary_fixed"), m_values.at(33)) == color)
        return;
    m_overrides.insert(QStringLiteral("secondary_fixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("secondary_fixed"));
}

QColor ColorPalette::m3secondaryFixedDim() const
{
    return m_overrides.value(QStringLiteral("secondary_fixed_dim"), m_values.at(34));
}

void ColorPalette::set_m3secondaryFixedDim(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("secondary_fixed_dim"), m_values.at(34)) == color)
        return;
    m_overrides.insert(QStringLiteral("secondary_fixed_dim"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("secondary_fixed_dim"));
}

QColor ColorPalette::m3onSecondaryFixed() const
{
    return m_overrides.value(QStringLiteral("on_secondary_fixed"), m_values.at(35));
}

void ColorPalette::set_m3onSecondaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_secondary_fixed"), m_values.at(35)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_secondary_fixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_secondary_fixed"));
}

QColor ColorPalette::m3onSecondaryFixedVariant() const
{
    return m_overrides.value(QStringLiteral("on_secondary_fixed_variant"), m_values.at(36));
}

void ColorPalette::set_m3onSecondaryFixedVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_secondary_fixed_variant"), m_values.at(36)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_secondary_fixed_variant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_secondary_fixed_variant"));
}

QColor ColorPalette::m3tertiary() const
{
    return m_overrides.value(QStringLiteral("tertiary"), m_values.at(37));
}

void ColorPalette::set_m3tertiary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("tertiary"), m_values.at(37)) == color)
        return;
    m_overrides.insert(QStringLiteral("tertiary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("tertiary"));
}

QColor ColorPalette::m3onTertiary() const
{
    return m_overrides.value(QStringLiteral("on_tertiary"), m_values.at(38));
}

void ColorPalette::set_m3onTertiary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_tertiary"), m_values.at(38)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_tertiary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_tertiary"));
}

QColor ColorPalette::m3tertiaryContainer() const
{
    return m_overrides.value(QStringLiteral("tertiary_container"), m_values.at(39));
}

void ColorPalette::set_m3tertiaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("tertiary_container"), m_values.at(39)) == color)
        return;
    m_overrides.insert(QStringLiteral("tertiary_container"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("tertiary_container"));
}

QColor ColorPalette::m3onTertiaryContainer() const
{
    return m_overrides.value(QStringLiteral("on_tertiary_container"), m_values.at(40));
}

void ColorPalette::set_m3onTertiaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_tertiary_container"), m_values.at(40)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_tertiary_container"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_tertiary_container"));
}

QColor ColorPalette::m3tertiaryFixed() const
{
    return m_overrides.value(QStringLiteral("tertiary_fixed"), m_values.at(41));
}

void ColorPalette::set_m3tertiaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("tertiary_fixed"), m_values.at(41)) == color)
        return;
    m_overrides.insert(QStringLiteral("tertiary_fixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("tertiary_fixed"));
}

QColor ColorPalette::m3tertiaryFixedDim() const
{
    return m_overrides.value(QStringLiteral("tertiary_fixed_dim"), m_values.at(42));
}

void ColorPalette::set_m3tertiaryFixedDim(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("tertiary_fixed_dim"), m_values.at(42)) == color)
        return;
    m_overrides.insert(QStringLiteral("tertiary_fixed_dim"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("tertiary_fixed_dim"));
}

QColor ColorPalette::m3onTertiaryFixed() const
{
    return m_overrides.value(QStringLiteral("on_tertiary_fixed"), m_values.at(43));
}

void ColorPalette::set_m3onTertiaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_tertiary_fixed"), m_values.at(43)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_tertiary_fixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_tertiary_fixed"));
}

QColor ColorPalette::m3onTertiaryFixedVariant() const
{
    return m_overrides.value(QStringLiteral("on_tertiary_fixed_variant"), m_values.at(44));
}

void ColorPalette::set_m3onTertiaryFixedVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_tertiary_fixed_variant"), m_values.at(44)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_tertiary_fixed_variant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_tertiary_fixed_variant"));
}

QColor ColorPalette::m3error() const
{
    return m_overrides.value(QStringLiteral("error"), m_values.at(45));
}

void ColorPalette::set_m3error(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("error"), m_values.at(45)) == color)
        return;
    m_overrides.insert(QStringLiteral("error"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("error"));
}

QColor ColorPalette::m3onError() const
{
    return m_overrides.value(QStringLiteral("on_error"), m_values.at(46));
}

void ColorPalette::set_m3onError(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_error"), m_values.at(46)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_error"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_error"));
}

QColor ColorPalette::m3errorContainer() const
{
    return m_overrides.value(QStringLiteral("error_container"), m_values.at(47));
}

void ColorPalette::set_m3errorContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("error_container"), m_values.at(47)) == color)
        return;
    m_overrides.insert(QStringLiteral("error_container"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("error_container"));
}

QColor ColorPalette::m3onErrorContainer() const
{
    return m_overrides.value(QStringLiteral("on_error_container"), m_values.at(48));
}

void ColorPalette::set_m3onErrorContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("on_error_container"), m_values.at(48)) == color)
        return;
    m_overrides.insert(QStringLiteral("on_error_container"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("on_error_container"));
}

QColor ColorPalette::mix(const QColor &first, const QColor &second, qreal amount)
{
    const qreal a = clamp01(amount);
    return QColor::fromRgbF(static_cast<float>(a * first.redF() + (1 - a) * second.redF()),
                            static_cast<float>(a * first.greenF() + (1 - a) * second.greenF()),
                            static_cast<float>(a * first.blueF() + (1 - a) * second.blueF()),
                            static_cast<float>(a * first.alphaF() + (1 - a) * second.alphaF()));
}

QColor ColorPalette::applyAlpha(const QColor &color, qreal alpha)
{
    return QColor::fromRgbF(color.redF(), color.greenF(), color.blueF(), clamp01(alpha));
}

QColor ColorPalette::colSubtext() const
{
    const QColor ov = overrideFor("colSubtext");
    if (ov.isValid())
        return ov;
    return raw("outline");
}

void ColorPalette::set_colSubtext(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSubtext")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSubtext"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSubtext"));
}

QColor ColorPalette::colLayer0() const
{
    const QColor ov = overrideFor("colLayer0");
    if (ov.isValid())
        return ov;
    return raw("surface");
}

void ColorPalette::set_colLayer0(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer0")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer0"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer0"));
}

QColor ColorPalette::colLayer1() const
{
    const QColor ov = overrideFor("colLayer1");
    if (ov.isValid())
        return ov;
    return raw("surface_container_low");
}

void ColorPalette::set_colLayer1(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer1")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer1"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer1"));
}

QColor ColorPalette::colLayer2() const
{
    const QColor ov = overrideFor("colLayer2");
    if (ov.isValid())
        return ov;
    return raw("surface_container");
}

void ColorPalette::set_colLayer2(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer2")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer2"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer2"));
}

QColor ColorPalette::colLayer3() const
{
    const QColor ov = overrideFor("colLayer3");
    if (ov.isValid())
        return ov;
    return raw("surface_container_high");
}

void ColorPalette::set_colLayer3(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer3")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer3"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer3"));
}

QColor ColorPalette::colLayer4() const
{
    const QColor ov = overrideFor("colLayer4");
    if (ov.isValid())
        return ov;
    return raw("surface_container_highest");
}

void ColorPalette::set_colLayer4(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer4")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer4"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer4"));
}

QColor ColorPalette::colOnLayer0() const
{
    const QColor ov = overrideFor("colOnLayer0");
    if (ov.isValid())
        return ov;
    return raw("on_surface");
}

void ColorPalette::set_colOnLayer0(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnLayer0")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnLayer0"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnLayer0"));
}

QColor ColorPalette::colOnLayer1() const
{
    const QColor ov = overrideFor("colOnLayer1");
    if (ov.isValid())
        return ov;
    return raw("on_surface");
}

void ColorPalette::set_colOnLayer1(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnLayer1")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnLayer1"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnLayer1"));
}

QColor ColorPalette::colOnLayer2() const
{
    const QColor ov = overrideFor("colOnLayer2");
    if (ov.isValid())
        return ov;
    return raw("on_surface");
}

void ColorPalette::set_colOnLayer2(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnLayer2")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnLayer2"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnLayer2"));
}

QColor ColorPalette::colOnLayer3() const
{
    const QColor ov = overrideFor("colOnLayer3");
    if (ov.isValid())
        return ov;
    return raw("on_surface");
}

void ColorPalette::set_colOnLayer3(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnLayer3")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnLayer3"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnLayer3"));
}

QColor ColorPalette::colOnLayer4() const
{
    const QColor ov = overrideFor("colOnLayer4");
    if (ov.isValid())
        return ov;
    return raw("on_surface");
}

void ColorPalette::set_colOnLayer4(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnLayer4")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnLayer4"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnLayer4"));
}

QColor ColorPalette::colLayer0Hover() const
{
    const QColor ov = overrideFor("colLayer0Hover");
    if (ov.isValid())
        return ov;
    return mix(colLayer0(), colOnLayer0(), 0.08);
}

void ColorPalette::set_colLayer0Hover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer0Hover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer0Hover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer0Hover"));
}

QColor ColorPalette::colLayer0Active() const
{
    const QColor ov = overrideFor("colLayer0Active");
    if (ov.isValid())
        return ov;
    return mix(colLayer0(), colOnLayer0(), 0.12);
}

void ColorPalette::set_colLayer0Active(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer0Active")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer0Active"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer0Active"));
}

QColor ColorPalette::colLayer1Hover() const
{
    const QColor ov = overrideFor("colLayer1Hover");
    if (ov.isValid())
        return ov;
    return mix(colLayer1(), colOnLayer1(), 0.08);
}

void ColorPalette::set_colLayer1Hover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer1Hover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer1Hover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer1Hover"));
}

QColor ColorPalette::colLayer1Active() const
{
    const QColor ov = overrideFor("colLayer1Active");
    if (ov.isValid())
        return ov;
    return mix(colLayer1(), colOnLayer1(), 0.12);
}

void ColorPalette::set_colLayer1Active(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer1Active")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer1Active"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer1Active"));
}

QColor ColorPalette::colLayer2Hover() const
{
    const QColor ov = overrideFor("colLayer2Hover");
    if (ov.isValid())
        return ov;
    return mix(colLayer2(), colOnLayer2(), 0.08);
}

void ColorPalette::set_colLayer2Hover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer2Hover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer2Hover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer2Hover"));
}

QColor ColorPalette::colLayer2Active() const
{
    const QColor ov = overrideFor("colLayer2Active");
    if (ov.isValid())
        return ov;
    return mix(colLayer2(), colOnLayer2(), 0.12);
}

void ColorPalette::set_colLayer2Active(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer2Active")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer2Active"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer2Active"));
}

QColor ColorPalette::colLayer3Hover() const
{
    const QColor ov = overrideFor("colLayer3Hover");
    if (ov.isValid())
        return ov;
    return mix(colLayer3(), colOnLayer3(), 0.08);
}

void ColorPalette::set_colLayer3Hover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer3Hover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer3Hover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer3Hover"));
}

QColor ColorPalette::colLayer3Active() const
{
    const QColor ov = overrideFor("colLayer3Active");
    if (ov.isValid())
        return ov;
    return mix(colLayer3(), colOnLayer3(), 0.12);
}

void ColorPalette::set_colLayer3Active(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer3Active")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer3Active"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer3Active"));
}

QColor ColorPalette::colLayer4Hover() const
{
    const QColor ov = overrideFor("colLayer4Hover");
    if (ov.isValid())
        return ov;
    return mix(colLayer4(), colOnLayer4(), 0.08);
}

void ColorPalette::set_colLayer4Hover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer4Hover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer4Hover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer4Hover"));
}

QColor ColorPalette::colLayer4Active() const
{
    const QColor ov = overrideFor("colLayer4Active");
    if (ov.isValid())
        return ov;
    return mix(colLayer4(), colOnLayer4(), 0.12);
}

void ColorPalette::set_colLayer4Active(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colLayer4Active")) == color)
        return;
    m_overrides.insert(QStringLiteral("colLayer4Active"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colLayer4Active"));
}

QColor ColorPalette::colPrimary() const
{
    const QColor ov = overrideFor("colPrimary");
    if (ov.isValid())
        return ov;
    return raw("primary");
}

void ColorPalette::set_colPrimary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colPrimary")) == color)
        return;
    m_overrides.insert(QStringLiteral("colPrimary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colPrimary"));
}

QColor ColorPalette::colOnPrimary() const
{
    const QColor ov = overrideFor("colOnPrimary");
    if (ov.isValid())
        return ov;
    return raw("on_primary");
}

void ColorPalette::set_colOnPrimary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnPrimary")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnPrimary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnPrimary"));
}

QColor ColorPalette::colPrimaryHover() const
{
    const QColor ov = overrideFor("colPrimaryHover");
    if (ov.isValid())
        return ov;
    return mix(colPrimary(), colOnPrimary(), 0.08);
}

void ColorPalette::set_colPrimaryHover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colPrimaryHover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colPrimaryHover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colPrimaryHover"));
}

QColor ColorPalette::colPrimaryActive() const
{
    const QColor ov = overrideFor("colPrimaryActive");
    if (ov.isValid())
        return ov;
    return mix(colPrimary(), colOnPrimary(), 0.12);
}

void ColorPalette::set_colPrimaryActive(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colPrimaryActive")) == color)
        return;
    m_overrides.insert(QStringLiteral("colPrimaryActive"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colPrimaryActive"));
}

QColor ColorPalette::colPrimaryContainer() const
{
    const QColor ov = overrideFor("colPrimaryContainer");
    if (ov.isValid())
        return ov;
    return raw("primary_container");
}

void ColorPalette::set_colPrimaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colPrimaryContainer")) == color)
        return;
    m_overrides.insert(QStringLiteral("colPrimaryContainer"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colPrimaryContainer"));
}

QColor ColorPalette::colOnPrimaryContainer() const
{
    const QColor ov = overrideFor("colOnPrimaryContainer");
    if (ov.isValid())
        return ov;
    return raw("on_primary_container");
}

void ColorPalette::set_colOnPrimaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnPrimaryContainer")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnPrimaryContainer"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnPrimaryContainer"));
}

QColor ColorPalette::colPrimaryContainerHover() const
{
    const QColor ov = overrideFor("colPrimaryContainerHover");
    if (ov.isValid())
        return ov;
    return mix(colPrimaryContainer(), colOnPrimaryContainer(), 0.08);
}

void ColorPalette::set_colPrimaryContainerHover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colPrimaryContainerHover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colPrimaryContainerHover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colPrimaryContainerHover"));
}

QColor ColorPalette::colPrimaryContainerActive() const
{
    const QColor ov = overrideFor("colPrimaryContainerActive");
    if (ov.isValid())
        return ov;
    return mix(colPrimaryContainer(), colOnPrimaryContainer(), 0.12);
}

void ColorPalette::set_colPrimaryContainerActive(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colPrimaryContainerActive")) == color)
        return;
    m_overrides.insert(QStringLiteral("colPrimaryContainerActive"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colPrimaryContainerActive"));
}

QColor ColorPalette::colPrimaryFixed() const
{
    const QColor ov = overrideFor("colPrimaryFixed");
    if (ov.isValid())
        return ov;
    return raw("primary_fixed");
}

void ColorPalette::set_colPrimaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colPrimaryFixed")) == color)
        return;
    m_overrides.insert(QStringLiteral("colPrimaryFixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colPrimaryFixed"));
}

QColor ColorPalette::colPrimaryFixedDim() const
{
    const QColor ov = overrideFor("colPrimaryFixedDim");
    if (ov.isValid())
        return ov;
    return raw("primary_fixed_dim");
}

void ColorPalette::set_colPrimaryFixedDim(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colPrimaryFixedDim")) == color)
        return;
    m_overrides.insert(QStringLiteral("colPrimaryFixedDim"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colPrimaryFixedDim"));
}

QColor ColorPalette::colOnPrimaryFixed() const
{
    const QColor ov = overrideFor("colOnPrimaryFixed");
    if (ov.isValid())
        return ov;
    return raw("on_primary_fixed");
}

void ColorPalette::set_colOnPrimaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnPrimaryFixed")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnPrimaryFixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnPrimaryFixed"));
}

QColor ColorPalette::colOnPrimaryFixedVariant() const
{
    const QColor ov = overrideFor("colOnPrimaryFixedVariant");
    if (ov.isValid())
        return ov;
    return raw("on_primary_fixed_variant");
}

void ColorPalette::set_colOnPrimaryFixedVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnPrimaryFixedVariant")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnPrimaryFixedVariant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnPrimaryFixedVariant"));
}

QColor ColorPalette::colSecondary() const
{
    const QColor ov = overrideFor("colSecondary");
    if (ov.isValid())
        return ov;
    return raw("secondary");
}

void ColorPalette::set_colSecondary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSecondary")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSecondary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSecondary"));
}

QColor ColorPalette::colOnSecondary() const
{
    const QColor ov = overrideFor("colOnSecondary");
    if (ov.isValid())
        return ov;
    return raw("on_secondary");
}

void ColorPalette::set_colOnSecondary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnSecondary")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnSecondary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnSecondary"));
}

QColor ColorPalette::colSecondaryHover() const
{
    const QColor ov = overrideFor("colSecondaryHover");
    if (ov.isValid())
        return ov;
    return mix(colSecondary(), colOnSecondary(), 0.08);
}

void ColorPalette::set_colSecondaryHover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSecondaryHover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSecondaryHover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSecondaryHover"));
}

QColor ColorPalette::colSecondaryActive() const
{
    const QColor ov = overrideFor("colSecondaryActive");
    if (ov.isValid())
        return ov;
    return mix(colSecondary(), colOnSecondary(), 0.12);
}

void ColorPalette::set_colSecondaryActive(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSecondaryActive")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSecondaryActive"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSecondaryActive"));
}

QColor ColorPalette::colSecondaryContainer() const
{
    const QColor ov = overrideFor("colSecondaryContainer");
    if (ov.isValid())
        return ov;
    return raw("secondary_container");
}

void ColorPalette::set_colSecondaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSecondaryContainer")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSecondaryContainer"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSecondaryContainer"));
}

QColor ColorPalette::colOnSecondaryContainer() const
{
    const QColor ov = overrideFor("colOnSecondaryContainer");
    if (ov.isValid())
        return ov;
    return raw("on_secondary_container");
}

void ColorPalette::set_colOnSecondaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnSecondaryContainer")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnSecondaryContainer"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnSecondaryContainer"));
}

QColor ColorPalette::colSecondaryContainerHover() const
{
    const QColor ov = overrideFor("colSecondaryContainerHover");
    if (ov.isValid())
        return ov;
    return mix(colSecondaryContainer(), colOnSecondaryContainer(), 0.08);
}

void ColorPalette::set_colSecondaryContainerHover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSecondaryContainerHover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSecondaryContainerHover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSecondaryContainerHover"));
}

QColor ColorPalette::colSecondaryContainerActive() const
{
    const QColor ov = overrideFor("colSecondaryContainerActive");
    if (ov.isValid())
        return ov;
    return mix(colSecondaryContainer(), colOnSecondaryContainer(), 0.12);
}

void ColorPalette::set_colSecondaryContainerActive(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSecondaryContainerActive")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSecondaryContainerActive"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSecondaryContainerActive"));
}

QColor ColorPalette::colSecondaryFixed() const
{
    const QColor ov = overrideFor("colSecondaryFixed");
    if (ov.isValid())
        return ov;
    return raw("secondary_fixed");
}

void ColorPalette::set_colSecondaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSecondaryFixed")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSecondaryFixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSecondaryFixed"));
}

QColor ColorPalette::colSecondaryFixedDim() const
{
    const QColor ov = overrideFor("colSecondaryFixedDim");
    if (ov.isValid())
        return ov;
    return raw("secondary_fixed_dim");
}

void ColorPalette::set_colSecondaryFixedDim(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSecondaryFixedDim")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSecondaryFixedDim"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSecondaryFixedDim"));
}

QColor ColorPalette::colOnSecondaryFixed() const
{
    const QColor ov = overrideFor("colOnSecondaryFixed");
    if (ov.isValid())
        return ov;
    return raw("on_secondary_fixed");
}

void ColorPalette::set_colOnSecondaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnSecondaryFixed")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnSecondaryFixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnSecondaryFixed"));
}

QColor ColorPalette::colOnSecondaryFixedVariant() const
{
    const QColor ov = overrideFor("colOnSecondaryFixedVariant");
    if (ov.isValid())
        return ov;
    return raw("on_secondary_fixed_variant");
}

void ColorPalette::set_colOnSecondaryFixedVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnSecondaryFixedVariant")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnSecondaryFixedVariant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnSecondaryFixedVariant"));
}

QColor ColorPalette::colTertiary() const
{
    const QColor ov = overrideFor("colTertiary");
    if (ov.isValid())
        return ov;
    return raw("tertiary");
}

void ColorPalette::set_colTertiary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colTertiary")) == color)
        return;
    m_overrides.insert(QStringLiteral("colTertiary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colTertiary"));
}

QColor ColorPalette::colOnTertiary() const
{
    const QColor ov = overrideFor("colOnTertiary");
    if (ov.isValid())
        return ov;
    return raw("on_tertiary");
}

void ColorPalette::set_colOnTertiary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnTertiary")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnTertiary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnTertiary"));
}

QColor ColorPalette::colTertiaryHover() const
{
    const QColor ov = overrideFor("colTertiaryHover");
    if (ov.isValid())
        return ov;
    return mix(colTertiary(), colOnTertiary(), 0.08);
}

void ColorPalette::set_colTertiaryHover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colTertiaryHover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colTertiaryHover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colTertiaryHover"));
}

QColor ColorPalette::colTertiaryActive() const
{
    const QColor ov = overrideFor("colTertiaryActive");
    if (ov.isValid())
        return ov;
    return mix(colTertiary(), colOnTertiary(), 0.12);
}

void ColorPalette::set_colTertiaryActive(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colTertiaryActive")) == color)
        return;
    m_overrides.insert(QStringLiteral("colTertiaryActive"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colTertiaryActive"));
}

QColor ColorPalette::colTertiaryContainer() const
{
    const QColor ov = overrideFor("colTertiaryContainer");
    if (ov.isValid())
        return ov;
    return raw("tertiary_container");
}

void ColorPalette::set_colTertiaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colTertiaryContainer")) == color)
        return;
    m_overrides.insert(QStringLiteral("colTertiaryContainer"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colTertiaryContainer"));
}

QColor ColorPalette::colOnTertiaryContainer() const
{
    const QColor ov = overrideFor("colOnTertiaryContainer");
    if (ov.isValid())
        return ov;
    return raw("on_tertiary_container");
}

void ColorPalette::set_colOnTertiaryContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnTertiaryContainer")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnTertiaryContainer"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnTertiaryContainer"));
}

QColor ColorPalette::colTertiaryContainerHover() const
{
    const QColor ov = overrideFor("colTertiaryContainerHover");
    if (ov.isValid())
        return ov;
    return mix(colTertiaryContainer(), colOnTertiaryContainer(), 0.08);
}

void ColorPalette::set_colTertiaryContainerHover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colTertiaryContainerHover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colTertiaryContainerHover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colTertiaryContainerHover"));
}

QColor ColorPalette::colTertiaryContainerActive() const
{
    const QColor ov = overrideFor("colTertiaryContainerActive");
    if (ov.isValid())
        return ov;
    return mix(colTertiaryContainer(), colOnTertiaryContainer(), 0.12);
}

void ColorPalette::set_colTertiaryContainerActive(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colTertiaryContainerActive")) == color)
        return;
    m_overrides.insert(QStringLiteral("colTertiaryContainerActive"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colTertiaryContainerActive"));
}

QColor ColorPalette::colTertiaryFixed() const
{
    const QColor ov = overrideFor("colTertiaryFixed");
    if (ov.isValid())
        return ov;
    return raw("tertiary_fixed");
}

void ColorPalette::set_colTertiaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colTertiaryFixed")) == color)
        return;
    m_overrides.insert(QStringLiteral("colTertiaryFixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colTertiaryFixed"));
}

QColor ColorPalette::colTertiaryFixedDim() const
{
    const QColor ov = overrideFor("colTertiaryFixedDim");
    if (ov.isValid())
        return ov;
    return raw("tertiary_fixed_dim");
}

void ColorPalette::set_colTertiaryFixedDim(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colTertiaryFixedDim")) == color)
        return;
    m_overrides.insert(QStringLiteral("colTertiaryFixedDim"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colTertiaryFixedDim"));
}

QColor ColorPalette::colOnTertiaryFixed() const
{
    const QColor ov = overrideFor("colOnTertiaryFixed");
    if (ov.isValid())
        return ov;
    return raw("on_tertiary_fixed");
}

void ColorPalette::set_colOnTertiaryFixed(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnTertiaryFixed")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnTertiaryFixed"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnTertiaryFixed"));
}

QColor ColorPalette::colOnTertiaryFixedVariant() const
{
    const QColor ov = overrideFor("colOnTertiaryFixedVariant");
    if (ov.isValid())
        return ov;
    return raw("on_tertiary_fixed_variant");
}

void ColorPalette::set_colOnTertiaryFixedVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnTertiaryFixedVariant")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnTertiaryFixedVariant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnTertiaryFixedVariant"));
}

QColor ColorPalette::colSurfaceContainerLow() const
{
    const QColor ov = overrideFor("colSurfaceContainerLow");
    if (ov.isValid())
        return ov;
    return raw("surface_container_low");
}

void ColorPalette::set_colSurfaceContainerLow(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSurfaceContainerLow")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSurfaceContainerLow"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSurfaceContainerLow"));
}

QColor ColorPalette::colSurfaceContainer() const
{
    const QColor ov = overrideFor("colSurfaceContainer");
    if (ov.isValid())
        return ov;
    return raw("surface_container");
}

void ColorPalette::set_colSurfaceContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSurfaceContainer")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSurfaceContainer"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSurfaceContainer"));
}

QColor ColorPalette::colSurfaceContainerHigh() const
{
    const QColor ov = overrideFor("colSurfaceContainerHigh");
    if (ov.isValid())
        return ov;
    return raw("surface_container_high");
}

void ColorPalette::set_colSurfaceContainerHigh(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSurfaceContainerHigh")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSurfaceContainerHigh"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSurfaceContainerHigh"));
}

QColor ColorPalette::colSurfaceContainerHighest() const
{
    const QColor ov = overrideFor("colSurfaceContainerHighest");
    if (ov.isValid())
        return ov;
    return raw("surface_container_highest");
}

void ColorPalette::set_colSurfaceContainerHighest(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSurfaceContainerHighest")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSurfaceContainerHighest"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSurfaceContainerHighest"));
}

QColor ColorPalette::colSurfaceContainerHighestHover() const
{
    const QColor ov = overrideFor("colSurfaceContainerHighestHover");
    if (ov.isValid())
        return ov;
    return mix(raw("surface_container_highest"), raw("on_surface"), 0.08);
}

void ColorPalette::set_colSurfaceContainerHighestHover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSurfaceContainerHighestHover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSurfaceContainerHighestHover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSurfaceContainerHighestHover"));
}

QColor ColorPalette::colSurfaceContainerHighestActive() const
{
    const QColor ov = overrideFor("colSurfaceContainerHighestActive");
    if (ov.isValid())
        return ov;
    return mix(raw("surface_container_highest"), raw("on_surface"), 0.12);
}

void ColorPalette::set_colSurfaceContainerHighestActive(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colSurfaceContainerHighestActive")) == color)
        return;
    m_overrides.insert(QStringLiteral("colSurfaceContainerHighestActive"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colSurfaceContainerHighestActive"));
}

QColor ColorPalette::colOnSurface() const
{
    const QColor ov = overrideFor("colOnSurface");
    if (ov.isValid())
        return ov;
    return raw("on_surface");
}

void ColorPalette::set_colOnSurface(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnSurface")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnSurface"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnSurface"));
}

QColor ColorPalette::colOnSurfaceVariant() const
{
    const QColor ov = overrideFor("colOnSurfaceVariant");
    if (ov.isValid())
        return ov;
    return raw("on_surface_variant");
}

void ColorPalette::set_colOnSurfaceVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnSurfaceVariant")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnSurfaceVariant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnSurfaceVariant"));
}

QColor ColorPalette::colInversePrimary() const
{
    const QColor ov = overrideFor("colInversePrimary");
    if (ov.isValid())
        return ov;
    return raw("inverse_primary");
}

void ColorPalette::set_colInversePrimary(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colInversePrimary")) == color)
        return;
    m_overrides.insert(QStringLiteral("colInversePrimary"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colInversePrimary"));
}

QColor ColorPalette::colTooltip() const
{
    const QColor ov = overrideFor("colTooltip");
    if (ov.isValid())
        return ov;
    return raw("inverse_surface");
}

void ColorPalette::set_colTooltip(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colTooltip")) == color)
        return;
    m_overrides.insert(QStringLiteral("colTooltip"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colTooltip"));
}

QColor ColorPalette::colOnTooltip() const
{
    const QColor ov = overrideFor("colOnTooltip");
    if (ov.isValid())
        return ov;
    return raw("inverse_on_surface");
}

void ColorPalette::set_colOnTooltip(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnTooltip")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnTooltip"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnTooltip"));
}

QColor ColorPalette::colScrim() const
{
    const QColor ov = overrideFor("colScrim");
    if (ov.isValid())
        return ov;
    return applyAlpha(raw("scrim"), 0.32);
}

void ColorPalette::set_colScrim(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colScrim")) == color)
        return;
    m_overrides.insert(QStringLiteral("colScrim"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colScrim"));
}

QColor ColorPalette::colShadow() const
{
    const QColor ov = overrideFor("colShadow");
    if (ov.isValid())
        return ov;
    return applyAlpha(raw("shadow"), 0.30);
}

void ColorPalette::set_colShadow(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colShadow")) == color)
        return;
    m_overrides.insert(QStringLiteral("colShadow"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colShadow"));
}

QColor ColorPalette::colOutline() const
{
    const QColor ov = overrideFor("colOutline");
    if (ov.isValid())
        return ov;
    return raw("outline");
}

void ColorPalette::set_colOutline(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOutline")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOutline"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOutline"));
}

QColor ColorPalette::colOutlineVariant() const
{
    const QColor ov = overrideFor("colOutlineVariant");
    if (ov.isValid())
        return ov;
    return raw("outline_variant");
}

void ColorPalette::set_colOutlineVariant(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOutlineVariant")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOutlineVariant"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOutlineVariant"));
}

QColor ColorPalette::colError() const
{
    const QColor ov = overrideFor("colError");
    if (ov.isValid())
        return ov;
    return raw("error");
}

void ColorPalette::set_colError(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colError")) == color)
        return;
    m_overrides.insert(QStringLiteral("colError"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colError"));
}

QColor ColorPalette::colOnError() const
{
    const QColor ov = overrideFor("colOnError");
    if (ov.isValid())
        return ov;
    return raw("on_error");
}

void ColorPalette::set_colOnError(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnError")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnError"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnError"));
}

QColor ColorPalette::colErrorHover() const
{
    const QColor ov = overrideFor("colErrorHover");
    if (ov.isValid())
        return ov;
    return mix(colError(), colOnError(), 0.08);
}

void ColorPalette::set_colErrorHover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colErrorHover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colErrorHover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colErrorHover"));
}

QColor ColorPalette::colErrorActive() const
{
    const QColor ov = overrideFor("colErrorActive");
    if (ov.isValid())
        return ov;
    return mix(colError(), colOnError(), 0.12);
}

void ColorPalette::set_colErrorActive(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colErrorActive")) == color)
        return;
    m_overrides.insert(QStringLiteral("colErrorActive"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colErrorActive"));
}

QColor ColorPalette::colErrorContainer() const
{
    const QColor ov = overrideFor("colErrorContainer");
    if (ov.isValid())
        return ov;
    return raw("error_container");
}

void ColorPalette::set_colErrorContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colErrorContainer")) == color)
        return;
    m_overrides.insert(QStringLiteral("colErrorContainer"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colErrorContainer"));
}

QColor ColorPalette::colOnErrorContainer() const
{
    const QColor ov = overrideFor("colOnErrorContainer");
    if (ov.isValid())
        return ov;
    return raw("on_error_container");
}

void ColorPalette::set_colOnErrorContainer(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colOnErrorContainer")) == color)
        return;
    m_overrides.insert(QStringLiteral("colOnErrorContainer"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colOnErrorContainer"));
}

QColor ColorPalette::colErrorContainerHover() const
{
    const QColor ov = overrideFor("colErrorContainerHover");
    if (ov.isValid())
        return ov;
    return mix(colErrorContainer(), colOnErrorContainer(), 0.08);
}

void ColorPalette::set_colErrorContainerHover(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colErrorContainerHover")) == color)
        return;
    m_overrides.insert(QStringLiteral("colErrorContainerHover"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colErrorContainerHover"));
}

QColor ColorPalette::colErrorContainerActive() const
{
    const QColor ov = overrideFor("colErrorContainerActive");
    if (ov.isValid())
        return ov;
    return mix(colErrorContainer(), colOnErrorContainer(), 0.12);
}

void ColorPalette::set_colErrorContainerActive(const QColor &color)
{
    if (!color.isValid())
        return;
    if (m_overrides.value(QStringLiteral("colErrorContainerActive")) == color)
        return;
    m_overrides.insert(QStringLiteral("colErrorContainerActive"), color);
    emit roleValueChanged();
    emit roleChanged(QStringLiteral("colErrorContainerActive"));
}

QColor ColorPalette::derived(const char *name) const
{
    const QColor ov = overrideFor(name);
    if (ov.isValid())
        return ov;
    if (qstrcmp(name, "colSubtext") == 0)
        return colSubtext();
    else if (qstrcmp(name, "colLayer0") == 0)
        return colLayer0();
    else if (qstrcmp(name, "colLayer1") == 0)
        return colLayer1();
    else if (qstrcmp(name, "colLayer2") == 0)
        return colLayer2();
    else if (qstrcmp(name, "colLayer3") == 0)
        return colLayer3();
    else if (qstrcmp(name, "colLayer4") == 0)
        return colLayer4();
    else if (qstrcmp(name, "colOnLayer0") == 0)
        return colOnLayer0();
    else if (qstrcmp(name, "colOnLayer1") == 0)
        return colOnLayer1();
    else if (qstrcmp(name, "colOnLayer2") == 0)
        return colOnLayer2();
    else if (qstrcmp(name, "colOnLayer3") == 0)
        return colOnLayer3();
    else if (qstrcmp(name, "colOnLayer4") == 0)
        return colOnLayer4();
    else if (qstrcmp(name, "colLayer0Hover") == 0)
        return colLayer0Hover();
    else if (qstrcmp(name, "colLayer0Active") == 0)
        return colLayer0Active();
    else if (qstrcmp(name, "colLayer1Hover") == 0)
        return colLayer1Hover();
    else if (qstrcmp(name, "colLayer1Active") == 0)
        return colLayer1Active();
    else if (qstrcmp(name, "colLayer2Hover") == 0)
        return colLayer2Hover();
    else if (qstrcmp(name, "colLayer2Active") == 0)
        return colLayer2Active();
    else if (qstrcmp(name, "colLayer3Hover") == 0)
        return colLayer3Hover();
    else if (qstrcmp(name, "colLayer3Active") == 0)
        return colLayer3Active();
    else if (qstrcmp(name, "colLayer4Hover") == 0)
        return colLayer4Hover();
    else if (qstrcmp(name, "colLayer4Active") == 0)
        return colLayer4Active();
    else if (qstrcmp(name, "colPrimary") == 0)
        return colPrimary();
    else if (qstrcmp(name, "colOnPrimary") == 0)
        return colOnPrimary();
    else if (qstrcmp(name, "colPrimaryHover") == 0)
        return colPrimaryHover();
    else if (qstrcmp(name, "colPrimaryActive") == 0)
        return colPrimaryActive();
    else if (qstrcmp(name, "colPrimaryContainer") == 0)
        return colPrimaryContainer();
    else if (qstrcmp(name, "colOnPrimaryContainer") == 0)
        return colOnPrimaryContainer();
    else if (qstrcmp(name, "colPrimaryContainerHover") == 0)
        return colPrimaryContainerHover();
    else if (qstrcmp(name, "colPrimaryContainerActive") == 0)
        return colPrimaryContainerActive();
    else if (qstrcmp(name, "colPrimaryFixed") == 0)
        return colPrimaryFixed();
    else if (qstrcmp(name, "colPrimaryFixedDim") == 0)
        return colPrimaryFixedDim();
    else if (qstrcmp(name, "colOnPrimaryFixed") == 0)
        return colOnPrimaryFixed();
    else if (qstrcmp(name, "colOnPrimaryFixedVariant") == 0)
        return colOnPrimaryFixedVariant();
    else if (qstrcmp(name, "colSecondary") == 0)
        return colSecondary();
    else if (qstrcmp(name, "colOnSecondary") == 0)
        return colOnSecondary();
    else if (qstrcmp(name, "colSecondaryHover") == 0)
        return colSecondaryHover();
    else if (qstrcmp(name, "colSecondaryActive") == 0)
        return colSecondaryActive();
    else if (qstrcmp(name, "colSecondaryContainer") == 0)
        return colSecondaryContainer();
    else if (qstrcmp(name, "colOnSecondaryContainer") == 0)
        return colOnSecondaryContainer();
    else if (qstrcmp(name, "colSecondaryContainerHover") == 0)
        return colSecondaryContainerHover();
    else if (qstrcmp(name, "colSecondaryContainerActive") == 0)
        return colSecondaryContainerActive();
    else if (qstrcmp(name, "colSecondaryFixed") == 0)
        return colSecondaryFixed();
    else if (qstrcmp(name, "colSecondaryFixedDim") == 0)
        return colSecondaryFixedDim();
    else if (qstrcmp(name, "colOnSecondaryFixed") == 0)
        return colOnSecondaryFixed();
    else if (qstrcmp(name, "colOnSecondaryFixedVariant") == 0)
        return colOnSecondaryFixedVariant();
    else if (qstrcmp(name, "colTertiary") == 0)
        return colTertiary();
    else if (qstrcmp(name, "colOnTertiary") == 0)
        return colOnTertiary();
    else if (qstrcmp(name, "colTertiaryHover") == 0)
        return colTertiaryHover();
    else if (qstrcmp(name, "colTertiaryActive") == 0)
        return colTertiaryActive();
    else if (qstrcmp(name, "colTertiaryContainer") == 0)
        return colTertiaryContainer();
    else if (qstrcmp(name, "colOnTertiaryContainer") == 0)
        return colOnTertiaryContainer();
    else if (qstrcmp(name, "colTertiaryContainerHover") == 0)
        return colTertiaryContainerHover();
    else if (qstrcmp(name, "colTertiaryContainerActive") == 0)
        return colTertiaryContainerActive();
    else if (qstrcmp(name, "colTertiaryFixed") == 0)
        return colTertiaryFixed();
    else if (qstrcmp(name, "colTertiaryFixedDim") == 0)
        return colTertiaryFixedDim();
    else if (qstrcmp(name, "colOnTertiaryFixed") == 0)
        return colOnTertiaryFixed();
    else if (qstrcmp(name, "colOnTertiaryFixedVariant") == 0)
        return colOnTertiaryFixedVariant();
    else if (qstrcmp(name, "colSurfaceContainerLow") == 0)
        return colSurfaceContainerLow();
    else if (qstrcmp(name, "colSurfaceContainer") == 0)
        return colSurfaceContainer();
    else if (qstrcmp(name, "colSurfaceContainerHigh") == 0)
        return colSurfaceContainerHigh();
    else if (qstrcmp(name, "colSurfaceContainerHighest") == 0)
        return colSurfaceContainerHighest();
    else if (qstrcmp(name, "colSurfaceContainerHighestHover") == 0)
        return colSurfaceContainerHighestHover();
    else if (qstrcmp(name, "colSurfaceContainerHighestActive") == 0)
        return colSurfaceContainerHighestActive();
    else if (qstrcmp(name, "colOnSurface") == 0)
        return colOnSurface();
    else if (qstrcmp(name, "colOnSurfaceVariant") == 0)
        return colOnSurfaceVariant();
    else if (qstrcmp(name, "colInversePrimary") == 0)
        return colInversePrimary();
    else if (qstrcmp(name, "colTooltip") == 0)
        return colTooltip();
    else if (qstrcmp(name, "colOnTooltip") == 0)
        return colOnTooltip();
    else if (qstrcmp(name, "colScrim") == 0)
        return colScrim();
    else if (qstrcmp(name, "colShadow") == 0)
        return colShadow();
    else if (qstrcmp(name, "colOutline") == 0)
        return colOutline();
    else if (qstrcmp(name, "colOutlineVariant") == 0)
        return colOutlineVariant();
    else if (qstrcmp(name, "colError") == 0)
        return colError();
    else if (qstrcmp(name, "colOnError") == 0)
        return colOnError();
    else if (qstrcmp(name, "colErrorHover") == 0)
        return colErrorHover();
    else if (qstrcmp(name, "colErrorActive") == 0)
        return colErrorActive();
    else if (qstrcmp(name, "colErrorContainer") == 0)
        return colErrorContainer();
    else if (qstrcmp(name, "colOnErrorContainer") == 0)
        return colOnErrorContainer();
    else if (qstrcmp(name, "colErrorContainerHover") == 0)
        return colErrorContainerHover();
    else if (qstrcmp(name, "colErrorContainerActive") == 0)
        return colErrorContainerActive();
    return {};
}

QString ColorPalette::roleToProperty(const QString &role)
{
    QString name = role.trimmed();
    if (name.isEmpty())
        return {};
    if (name.startsWith(QStringLiteral("m3")) && name.size() > 2) {
        return roleNamesList().contains(camelToSnake(name.mid(2))) ? name : QString();
    }
    if (name.startsWith(QStringLiteral("col")) && name.size() > 3)
        name = name.mid(3);
    const QString snake = camelToSnake(name);
    if (!roleNamesList().contains(snake))
        return {};
    return snakeToM3(snake);
}

QString ColorPalette::propertyToRole(const QString &property)
{
    if (!property.startsWith(QStringLiteral("m3")) || property.size() <= 2)
        return {};
    return camelToSnake(property.mid(2));
}

QStringList ColorPalette::roleNamesList()
{
    static const QStringList names = [] {
        QStringList list;
        for (const char *name : kRoleNames)
            list.append(QString::fromLatin1(name));
        return list;
    }();
    return names;
}

QStringList ColorPalette::propertyNamesList()
{
    static const QStringList names = [] {
        QStringList list;
        for (const QString &role : roleNamesList())
            list.append(snakeToM3(role));
        return list;
    }();
    return names;
}

QString ColorPalette::snakeToM3(const QString &role)
{
    const QStringList parts = role.split(QLatin1Char('_'));
    QString result = QStringLiteral("m3") + parts.first();
    for (int i = 1; i < parts.size(); ++i)
        result += parts.at(i).left(1).toUpper() + parts.at(i).mid(1);
    return result;
}

bool ColorPalette::hasRole(const QString &role) const
{
    static const QStringList derivedNames = [] {
        QStringList list;
        list.append(QStringLiteral("colSubtext"));
        list.append(QStringLiteral("colLayer0"));
        list.append(QStringLiteral("colLayer1"));
        list.append(QStringLiteral("colLayer2"));
        list.append(QStringLiteral("colLayer3"));
        list.append(QStringLiteral("colLayer4"));
        list.append(QStringLiteral("colOnLayer0"));
        list.append(QStringLiteral("colOnLayer1"));
        list.append(QStringLiteral("colOnLayer2"));
        list.append(QStringLiteral("colOnLayer3"));
        list.append(QStringLiteral("colOnLayer4"));
        list.append(QStringLiteral("colLayer0Hover"));
        list.append(QStringLiteral("colLayer0Active"));
        list.append(QStringLiteral("colLayer1Hover"));
        list.append(QStringLiteral("colLayer1Active"));
        list.append(QStringLiteral("colLayer2Hover"));
        list.append(QStringLiteral("colLayer2Active"));
        list.append(QStringLiteral("colLayer3Hover"));
        list.append(QStringLiteral("colLayer3Active"));
        list.append(QStringLiteral("colLayer4Hover"));
        list.append(QStringLiteral("colLayer4Active"));
        list.append(QStringLiteral("colPrimary"));
        list.append(QStringLiteral("colOnPrimary"));
        list.append(QStringLiteral("colPrimaryHover"));
        list.append(QStringLiteral("colPrimaryActive"));
        list.append(QStringLiteral("colPrimaryContainer"));
        list.append(QStringLiteral("colOnPrimaryContainer"));
        list.append(QStringLiteral("colPrimaryContainerHover"));
        list.append(QStringLiteral("colPrimaryContainerActive"));
        list.append(QStringLiteral("colPrimaryFixed"));
        list.append(QStringLiteral("colPrimaryFixedDim"));
        list.append(QStringLiteral("colOnPrimaryFixed"));
        list.append(QStringLiteral("colOnPrimaryFixedVariant"));
        list.append(QStringLiteral("colSecondary"));
        list.append(QStringLiteral("colOnSecondary"));
        list.append(QStringLiteral("colSecondaryHover"));
        list.append(QStringLiteral("colSecondaryActive"));
        list.append(QStringLiteral("colSecondaryContainer"));
        list.append(QStringLiteral("colOnSecondaryContainer"));
        list.append(QStringLiteral("colSecondaryContainerHover"));
        list.append(QStringLiteral("colSecondaryContainerActive"));
        list.append(QStringLiteral("colSecondaryFixed"));
        list.append(QStringLiteral("colSecondaryFixedDim"));
        list.append(QStringLiteral("colOnSecondaryFixed"));
        list.append(QStringLiteral("colOnSecondaryFixedVariant"));
        list.append(QStringLiteral("colTertiary"));
        list.append(QStringLiteral("colOnTertiary"));
        list.append(QStringLiteral("colTertiaryHover"));
        list.append(QStringLiteral("colTertiaryActive"));
        list.append(QStringLiteral("colTertiaryContainer"));
        list.append(QStringLiteral("colOnTertiaryContainer"));
        list.append(QStringLiteral("colTertiaryContainerHover"));
        list.append(QStringLiteral("colTertiaryContainerActive"));
        list.append(QStringLiteral("colTertiaryFixed"));
        list.append(QStringLiteral("colTertiaryFixedDim"));
        list.append(QStringLiteral("colOnTertiaryFixed"));
        list.append(QStringLiteral("colOnTertiaryFixedVariant"));
        list.append(QStringLiteral("colSurfaceContainerLow"));
        list.append(QStringLiteral("colSurfaceContainer"));
        list.append(QStringLiteral("colSurfaceContainerHigh"));
        list.append(QStringLiteral("colSurfaceContainerHighest"));
        list.append(QStringLiteral("colSurfaceContainerHighestHover"));
        list.append(QStringLiteral("colSurfaceContainerHighestActive"));
        list.append(QStringLiteral("colOnSurface"));
        list.append(QStringLiteral("colOnSurfaceVariant"));
        list.append(QStringLiteral("colInversePrimary"));
        list.append(QStringLiteral("colTooltip"));
        list.append(QStringLiteral("colOnTooltip"));
        list.append(QStringLiteral("colScrim"));
        list.append(QStringLiteral("colShadow"));
        list.append(QStringLiteral("colOutline"));
        list.append(QStringLiteral("colOutlineVariant"));
        list.append(QStringLiteral("colError"));
        list.append(QStringLiteral("colOnError"));
        list.append(QStringLiteral("colErrorHover"));
        list.append(QStringLiteral("colErrorActive"));
        list.append(QStringLiteral("colErrorContainer"));
        list.append(QStringLiteral("colOnErrorContainer"));
        list.append(QStringLiteral("colErrorContainerHover"));
        list.append(QStringLiteral("colErrorContainerActive"));
        return list;
    }();
    const QString name = role.trimmed();
    if (name.startsWith(QStringLiteral("col")) && derivedNames.contains(name))
        return true;
    if (name == QStringLiteral("source_color") || name == QStringLiteral("sourceColor"))
        return true;
    return !roleToProperty(name).isEmpty();
}

QColor ColorPalette::color(const QString &role) const
{
    const QString name = role.trimmed();
    if (name.startsWith(QStringLiteral("col")) && name.size() > 3)
        return derived(name.toLatin1().constData());
    if (name == QStringLiteral("source_color") || name == QStringLiteral("sourceColor"))
        return m_sourceColor;
    const QString property = roleToProperty(name);
    if (property.isEmpty())
        return {};
    const int index = propertyNamesList().indexOf(property);
    if (index < 0)
        return {};
    const QString snake = roleNamesList().at(index);
    return m_overrides.value(snake, m_values.at(index));
}

bool ColorPalette::setRole(const QString &role, const QColor &color)
{
    if (!color.isValid())
        return false;
    const QString name = role.trimmed();
    if (name == QStringLiteral("source_color") || name == QStringLiteral("sourceColor")) {
        setSourceColor(color);
        return true;
    }
    if (name.startsWith(QStringLiteral("col")) && name.size() > 3) {
        if (!hasRole(name))
            return false;
        if (m_overrides.value(name) == color)
            return true;
        m_overrides.insert(name, color);
        emit roleValueChanged();
        emit roleChanged(name);
        return true;
    }
    const QString property = roleToProperty(name);
    if (property.isEmpty())
        return false;
    const int index = propertyNamesList().indexOf(property);
    if (index < 0)
        return false;
    const QString snake = roleNamesList().at(index);
    m_overrides.insert(snake, color);
    emit roleValueChanged();
    emit roleChanged(snake);
    return true;
}

void ColorPalette::clearRole(const QString &role)
{
    const QString name = role.trimmed();
    if (name.startsWith(QStringLiteral("col"))) {
        if (m_overrides.remove(name) > 0) {
            emit roleValueChanged();
            emit roleChanged(name);
        }
        return;
    }
    const QString property = roleToProperty(name);
    const int index = property.isEmpty() ? -1 : propertyNamesList().indexOf(property);
    if (index >= 0) {
        const QString snake = roleNamesList().at(index);
        if (m_overrides.remove(snake) > 0) {
            emit roleValueChanged();
            emit roleChanged(snake);
        }
    }
}

void ColorPalette::clearOverrides()
{
    if (m_overrides.isEmpty())
        return;
    m_overrides.clear();
    emit roleValueChanged();
}

QVariantMap ColorPalette::roleOverrides() const
{
    QVariantMap result;
    for (auto it = m_overrides.constBegin(); it != m_overrides.constEnd(); ++it)
        result.insert(it.key(), it.value().name(QColor::HexRgb));
    return result;
}

QColor ColorPalette::defaultColor(const QString &role, bool dark) const
{
    if (role == QStringLiteral("source_color"))
        return QColor(QStringLiteral("#669cb1"));
    const QString property = roleToProperty(role);
    if (property.isEmpty())
        return {};
    const int index = propertyNamesList().indexOf(property);
    if (index < 0)
        return {};
    return (dark ? defaultDark() : defaultLight()).at(index);
}

bool ColorPalette::applyOverrides(const QVariantMap &input, bool *ok)
{
    bool allValid = true;
    bool changed = false;
    for (auto it = input.begin(); it != input.end(); ++it) {
        const QString key = it.key();
        const QColor value = it.value().canConvert<QColor>() ? it.value().value<QColor>()
                                                             : QColor(it.value().toString());
        if (!value.isValid() || !hasRole(key)) {
            allValid = false;
            continue;
        }
        if (key == QStringLiteral("source_color")) {
            setSourceColor(value);
            continue;
        }
        QString canonical = key;
        if (!canonical.startsWith(QStringLiteral("col")))
            canonical = propertyToRole(roleToProperty(canonical));
        if (m_overrides.value(canonical) == value)
            continue;
        m_overrides.insert(canonical, value);
        changed = true;
        emit roleChanged(canonical);
    }
    if (changed)
        emit roleValueChanged();
    if (ok != nullptr)
        *ok = allValid;
    return allValid;
}

void ColorPalette::setBaseRoles(const QVariantMap &input, bool dark)
{
    const QVector<QColor> &fallback = dark ? defaultDark() : defaultLight();
    QVector<QColor> next = fallback;
    for (auto it = input.constBegin(); it != input.constEnd(); ++it) {
        if (it.key() == QStringLiteral("source_color"))
            continue;
        const QString property = roleToProperty(it.key());
        const int index = property.isEmpty() ? -1 : propertyNamesList().indexOf(property);
        if (index < 0)
            continue;
        const QColor value = it.value().canConvert<QColor>() ? it.value().value<QColor>()
                                                             : QColor(it.value().toString());
        if (value.isValid())
            next[index] = value;
    }
    if (m_dark != dark) {
        m_dark = dark;
        emit darkChanged();
    }
    m_values = next;
    if (input.contains(QStringLiteral("source_color"))) {
        const QColor source = QColor(input.value(QStringLiteral("source_color")).toString());
        if (source.isValid() && source != m_sourceColor) {
            m_sourceColor = source;
            emit sourceColorChanged();
        }
    }
    emit roleValueChanged();
}

QVariantMap ColorPalette::roles() const
{
    QVariantMap result;
    const QStringList &names = roleNamesList();
    for (int i = 0; i < names.size(); ++i) {
        const QString &name = names.at(i);
        result.insert(name, m_overrides.value(name, m_values.at(i)).name(QColor::HexRgb));
    }
    result.insert(QStringLiteral("source_color"), m_sourceColor.name(QColor::HexRgb));
    return result;
}

void ColorPalette::resetToDefaults(bool dark)
{
    m_overrides.clear();
    setBaseRoles(QVariantMap(), dark);
    setSourceColor(QColor(QStringLiteral("#669cb1")));
}

} // namespace md3e
