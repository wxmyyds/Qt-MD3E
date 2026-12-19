#!/usr/bin/env python3
"""Regenerate src/color/ColorPalette.{h,cpp}.

Input: src/color/data/default-palette-dark.json and default-palette-light.json.
Each file stores the 49 M3 role values produced by the optional MCU engine for
the library's default seed (tonal-spot, spec 2021). The derived col* roles are
defined below from the MD3 state-layer model: a coloured layer plus 8% / 10%
content overlays for hover and pressed states.

The generator is deliberately small and data driven. Run it after editing the
JSON inputs; the generated sources are committed.
"""

import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "src", "color", "data")

ROLE_ORDER = [
    "background", "on_background", "surface", "on_surface",
    "surface_variant", "on_surface_variant", "surface_dim", "surface_bright",
    "surface_container_lowest", "surface_container_low", "surface_container",
    "surface_container_high", "surface_container_highest", "surface_tint",
    "inverse_surface", "inverse_on_surface", "inverse_primary", "outline",
    "outline_variant", "scrim", "shadow", "primary", "on_primary",
    "primary_container", "on_primary_container", "primary_fixed",
    "primary_fixed_dim", "on_primary_fixed", "on_primary_fixed_variant",
    "secondary", "on_secondary", "secondary_container",
    "on_secondary_container", "secondary_fixed", "secondary_fixed_dim",
    "on_secondary_fixed", "on_secondary_fixed_variant", "tertiary",
    "on_tertiary", "tertiary_container", "on_tertiary_container",
    "tertiary_fixed", "tertiary_fixed_dim", "on_tertiary_fixed",
    "on_tertiary_fixed_variant", "error", "on_error", "error_container",
    "on_error_container",
]

def state_colors(container, content):
    return [
        (container + "Hover", f"mix(D({content}), D({container}), hoverStateLayerOpacity())"),
        (container + "Active", f"mix(D({content}), D({container}), pressedStateLayerOpacity())"),
    ]


# Derived roles. `M3(role)` reads a raw role, `D(colRole)` reads another
# derived role, `mix(a, b, weight)` blends toward `a`, and `applyAlpha(color,
# alpha)` replaces the alpha channel.
DERIVED = [
    ("colSubtext", "M3(outline)"),
    ("colLayer0", "M3(surface)"),
    ("colLayer1", "M3(surface_container_low)"),
    ("colLayer2", "M3(surface_container)"),
    ("colLayer3", "M3(surface_container_high)"),
    ("colLayer4", "M3(surface_container_highest)"),
    ("colOnLayer0", "M3(on_surface)"),
    ("colOnLayer1", "M3(on_surface)"),
    ("colOnLayer2", "M3(on_surface)"),
    ("colOnLayer3", "M3(on_surface)"),
    ("colOnLayer4", "M3(on_surface)"),
    *state_colors("colLayer0", "colOnLayer0"),
    *state_colors("colLayer1", "colOnLayer1"),
    *state_colors("colLayer2", "colOnLayer2"),
    *state_colors("colLayer3", "colOnLayer3"),
    *state_colors("colLayer4", "colOnLayer4"),
    ("colPrimary", "M3(primary)"),
    ("colOnPrimary", "M3(on_primary)"),
    *state_colors("colPrimary", "colOnPrimary"),
    ("colPrimaryContainer", "M3(primary_container)"),
    ("colOnPrimaryContainer", "M3(on_primary_container)"),
    *state_colors("colPrimaryContainer", "colOnPrimaryContainer"),
    ("colPrimaryFixed", "M3(primary_fixed)"),
    ("colPrimaryFixedDim", "M3(primary_fixed_dim)"),
    ("colOnPrimaryFixed", "M3(on_primary_fixed)"),
    ("colOnPrimaryFixedVariant", "M3(on_primary_fixed_variant)"),
    ("colSecondary", "M3(secondary)"),
    ("colOnSecondary", "M3(on_secondary)"),
    *state_colors("colSecondary", "colOnSecondary"),
    ("colSecondaryContainer", "M3(secondary_container)"),
    ("colOnSecondaryContainer", "M3(on_secondary_container)"),
    *state_colors("colSecondaryContainer", "colOnSecondaryContainer"),
    ("colSecondaryFixed", "M3(secondary_fixed)"),
    ("colSecondaryFixedDim", "M3(secondary_fixed_dim)"),
    ("colOnSecondaryFixed", "M3(on_secondary_fixed)"),
    ("colOnSecondaryFixedVariant", "M3(on_secondary_fixed_variant)"),
    ("colTertiary", "M3(tertiary)"),
    ("colOnTertiary", "M3(on_tertiary)"),
    *state_colors("colTertiary", "colOnTertiary"),
    ("colTertiaryContainer", "M3(tertiary_container)"),
    ("colOnTertiaryContainer", "M3(on_tertiary_container)"),
    *state_colors("colTertiaryContainer", "colOnTertiaryContainer"),
    ("colTertiaryFixed", "M3(tertiary_fixed)"),
    ("colTertiaryFixedDim", "M3(tertiary_fixed_dim)"),
    ("colOnTertiaryFixed", "M3(on_tertiary_fixed)"),
    ("colOnTertiaryFixedVariant", "M3(on_tertiary_fixed_variant)"),
    ("colSurfaceContainerLow", "M3(surface_container_low)"),
    ("colSurfaceContainer", "M3(surface_container)"),
    ("colSurfaceContainerHigh", "M3(surface_container_high)"),
    ("colSurfaceContainerHighest", "M3(surface_container_highest)"),
    *state_colors("colSurfaceContainerHighest", "colOnSurface"),
    ("colOnSurface", "M3(on_surface)"),
    ("colOnSurfaceVariant", "M3(on_surface_variant)"),
    ("colInversePrimary", "M3(inverse_primary)"),
    ("colTooltip", "M3(inverse_surface)"),
    ("colOnTooltip", "M3(inverse_on_surface)"),
    ("colScrim", "applyAlpha(M3(scrim), 0.32)"),
    ("colShadow", "applyAlpha(M3(shadow), 0.30)"),
    ("colOutline", "M3(outline)"),
    ("colOutlineVariant", "M3(outline_variant)"),
    ("colError", "M3(error)"),
    ("colOnError", "M3(on_error)"),
    *state_colors("colError", "colOnError"),
    ("colErrorContainer", "M3(error_container)"),
    ("colOnErrorContainer", "M3(on_error_container)"),
    *state_colors("colErrorContainer", "colOnErrorContainer"),
]


def m3_property(role):
    head, *tail = role.split("_")
    return "m3" + head + "".join(part[:1].upper() + part[1:] for part in tail)


def translate(expr):
    expr = re.sub(r"M3\(([a-z_]+)\)", r'raw("\1")', expr)
    expr = re.sub(r"D\((col[A-Za-z0-9_]+)\)", r"\1()", expr)
    return expr


def load(mode):
    path = os.path.join(DATA, f"default-palette-{mode}.json")
    with open(path) as handle:
        payload = json.load(handle)
    roles = payload["roles"]
    missing = [role for role in ROLE_ORDER if role not in roles]
    if missing:
        raise SystemExit(f"{path}: missing roles {missing}")
    return payload["seed"], roles


def main():
    seed, dark = load("dark")
    light_seed, light = load("light")
    if seed != light_seed:
        raise SystemExit("dark and light palettes use different seeds")

    names = ROLE_ORDER
    properties = [m3_property(role) for role in names]
    derived_names = [name for name, _ in DERIVED]

    header = []
    header.append("#pragma once\n\n")
    header.append("#include <QColor>\n#include <QHash>\n#include <QObject>\n")
    header.append("#include <QString>\n#include <QStringList>\n#include <QVariantMap>\n#include <QVector>\n")
    header.append("#include <QtQml/qqmlregistration.h>\n\n")
    header.append("class QQmlEngine;\nclass QJSEngine;\n\nnamespace md3e {\n\n")
    header.append(
        "// Live Material 3 semantic palette exposed to QML as ColorScheme.\n"
        "// The 49 raw roles are replaced by any ColorEngine through MD3E.Theme;\n"
        "// the col* roles derive hover/active tints and layer aliases from them.\n"
        "// Raw and derived roles can both be overridden explicitly, and explicit\n"
        "// overrides always win over computed values.\n"
    )
    header.append("class ColorPalette : public QObject {\n")
    header.append("    Q_OBJECT\n    QML_SINGLETON\n    QML_NAMED_ELEMENT(ColorScheme)\n\n")
    header.append("    Q_PROPERTY(QStringList roleNames READ roleNames CONSTANT)\n")
    header.append("    Q_PROPERTY(qreal hoverStateLayerOpacity READ hoverStateLayerOpacity CONSTANT)\n")
    header.append("    Q_PROPERTY(qreal pressedStateLayerOpacity READ pressedStateLayerOpacity CONSTANT)\n")
    header.append("    Q_PROPERTY(QColor sourceColor READ sourceColor WRITE setSourceColor NOTIFY sourceColorChanged)\n")
    header.append("    Q_PROPERTY(bool dark READ dark WRITE setDark NOTIFY darkChanged)\n")
    header.append("    Q_PROPERTY(QObject *colors READ colors CONSTANT)\n")
    header.append("    Q_PROPERTY(QObject *m3colors READ colors CONSTANT)\n")
    for prop in properties:
        header.append(
            f"    Q_PROPERTY(QColor {prop} READ {prop} WRITE set_{prop} NOTIFY roleValueChanged)\n"
        )
    for name in derived_names:
        header.append(
            f"    Q_PROPERTY(QColor {name} READ {name} WRITE set_{name} NOTIFY roleValueChanged)\n"
        )
    header.append("\n  public:\n")
    header.append("    explicit ColorPalette(QObject *parent);\n")
    header.append("    static ColorPalette *instance();\n")
    header.append("    static ColorPalette *create(QQmlEngine *engine, QJSEngine *jsEngine);\n\n")
    header.append("    QStringList roleNames() const;\n")
    header.append("    qreal hoverStateLayerOpacity() const { return 0.08; }\n")
    header.append("    qreal pressedStateLayerOpacity() const { return 0.10; }\n")
    header.append("    QColor sourceColor() const;\n    void setSourceColor(const QColor &color);\n")
    header.append("    bool dark() const;\n    void setDark(bool dark);\n")
    header.append("    QObject *colors();\n\n")
    for prop in properties:
        header.append(f"    QColor {prop}() const;\n    void set_{prop}(const QColor &color);\n")
    for name in derived_names:
        header.append(f"    QColor {name}() const;\n    void set_{name}(const QColor &color);\n")
    header.append("\n")
    header.append(
        "    Q_INVOKABLE QColor color(const QString &role) const;\n"
        "    Q_INVOKABLE bool hasRole(const QString &role) const;\n"
        "    Q_INVOKABLE QColor defaultColor(const QString &role, bool dark) const;\n"
        "    Q_INVOKABLE bool setRole(const QString &role, const QColor &color);\n"
        "    Q_INVOKABLE void clearRole(const QString &role);\n"
        "    Q_INVOKABLE void clearOverrides();\n"
        "    Q_INVOKABLE bool applyOverrides(const QVariantMap &roles, bool *ok = nullptr);\n"
        "    Q_INVOKABLE QVariantMap roleOverrides() const;\n"
        "    void setBaseRoles(const QVariantMap &roles, bool dark);\n"
        "    Q_INVOKABLE void resetToDefaults(bool dark);\n"
        "    Q_INVOKABLE QVariantMap roles() const;\n\n"
        "    static QString roleToProperty(const QString &role);\n"
        "    static QString propertyToRole(const QString &property);\n"
        "    static QStringList roleNamesList();\n"
        "    static QStringList propertyNamesList();\n"
        "    static QString snakeToM3(const QString &role);\n"
        "    static const QVector<QColor> &defaultDark();\n"
        "    static const QVector<QColor> &defaultLight();\n\n"
        "    Q_INVOKABLE static QColor mix(const QColor &first, const QColor &second, qreal amount = 0.5);\n"
        "    Q_INVOKABLE static QColor applyAlpha(const QColor &color, qreal alpha);\n\n"
        "  signals:\n"
        "    void roleValueChanged();\n"
        "    void overridesChanged();\n"
        "    void roleChanged(const QString &role);\n"
        "    void sourceColorChanged();\n"
        "    void darkChanged();\n\n"
        "  private:\n"
        "    static QString canonicalRole(const QString &role);\n"
        "    QColor raw(const char *role) const;\n"
        "    QColor derived(const char *name) const;\n"
        "    QColor overrideFor(const char *name) const;\n\n"
        "    QVector<QColor> m_values;\n"
        "    QHash<QString, QColor> m_overrides;\n"
        "    QColor m_sourceColor;\n"
        "    bool m_dark = true;\n"
        "};\n\n} // namespace md3e\n"
    )
    with open(os.path.join(ROOT, "src", "color", "ColorPalette.h"), "w") as handle:
        handle.write("".join(header))

    cpp = []
    cpp.append('#include "ColorPalette.h"\n#include <QQmlEngine>\n\n#include <algorithm>\n\nnamespace md3e {\nnamespace {\n\n')
    cpp.append("const char *const kRoleNames[] = {\n")
    cpp.extend(f'    "{role}",\n' for role in names)
    cpp.append("};\n\nconst char *const kRoleValuesDark[] = {\n")
    cpp.extend(f'    "{dark[role]}",\n' for role in names)
    cpp.append("};\n\nconst char *const kRoleValuesLight[] = {\n")
    cpp.extend(f'    "{light[role]}",\n' for role in names)
    cpp.append("};\n\n")
    cpp.append("constexpr int kRoleCount = static_cast<int>(sizeof(kRoleNames) / sizeof(kRoleNames[0]));\n\n")
    cpp.append(
        "qreal clamp01(qreal value)\n{\n    return std::clamp(value, 0.0, 1.0);\n}\n\n"
        "QVector<QColor> colorsFrom(const char *const *hex)\n{\n"
        "    QVector<QColor> result;\n    result.reserve(kRoleCount);\n"
        "    for (int i = 0; i < kRoleCount; ++i)\n"
        "        result.append(QColor(QString::fromLatin1(hex[i])));\n"
        "    return result;\n}\n\n"
        "QString colorString(const QColor &color)\n{\n"
        "    return color.name(color.alpha() == 255 ? QColor::HexRgb : QColor::HexArgb);\n}\n\n"
        "QString camelToSnake(const QString &name)\n{\n"
        "    QString snake;\n    for (const QChar ch : name) {\n"
        "        if (ch.isUpper()) {\n            if (!snake.isEmpty())\n                snake += QLatin1Char('_');\n"
        "            snake += ch.toLower();\n        } else {\n            snake += ch;\n        }\n    }\n"
        "    return snake;\n}\n\n"
    )
    cpp.append("} // namespace\n\n")
    cpp.append(
        f"ColorPalette::ColorPalette(QObject *parent) : QObject(parent)\n{{\n"
        f"    m_values = defaultDark();\n    m_sourceColor = QColor(QStringLiteral(\"{seed}\"));\n}}\n\n"
        "ColorPalette *ColorPalette::instance()\n{\n    static ColorPalette palette(nullptr);\n    return &palette;\n}\n\n"
        "ColorPalette *ColorPalette::create(QQmlEngine *, QJSEngine *)\n{\n"
        "    QQmlEngine::setObjectOwnership(instance(), QQmlEngine::CppOwnership);\n"
        "    return instance();\n}\n\n"
        "QStringList ColorPalette::roleNames() const { return roleNamesList(); }\n\n"
        "QVector<QColor> const &ColorPalette::defaultDark()\n{\n"
        "    static const QVector<QColor> values = colorsFrom(kRoleValuesDark);\n    return values;\n}\n\n"
        "QVector<QColor> const &ColorPalette::defaultLight()\n{\n"
        "    static const QVector<QColor> values = colorsFrom(kRoleValuesLight);\n    return values;\n}\n\n"
        "QColor ColorPalette::sourceColor() const\n{\n"
        "    return m_overrides.value(QStringLiteral(\"source_color\"), m_sourceColor);\n}\n\n"
        "void ColorPalette::setSourceColor(const QColor &color)\n{\n"
        "    setRole(QStringLiteral(\"source_color\"), color);\n}\n\n"
        "bool ColorPalette::dark() const { return m_dark; }\n\n"
        "void ColorPalette::setDark(bool dark)\n{\n"
        "    if (m_dark == dark)\n        return;\n"
        "    m_dark = dark;\n    emit darkChanged();\n}\n\n"
        "QObject *ColorPalette::colors() { return this; }\n\n"
        "QColor ColorPalette::raw(const char *role) const\n{\n"
        "    const QColor ov = overrideFor(role);\n    if (ov.isValid())\n        return ov;\n"
        "    for (int i = 0; i < kRoleCount; ++i) {\n"
        "        if (qstrcmp(kRoleNames[i], role) == 0)\n            return m_values.at(i);\n"
        "    }\n    return {};\n}\n\n"
        "QColor ColorPalette::overrideFor(const char *name) const\n{\n"
        "    const auto it = m_overrides.constFind(QString::fromLatin1(name));\n"
        "    return it == m_overrides.constEnd() ? QColor() : it.value();\n}\n\n"
    )
    for index, (role, prop) in enumerate(zip(names, properties)):
        cpp.append(
            f"QColor ColorPalette::{prop}() const\n{{\n"
            f"    return m_overrides.value(QStringLiteral(\"{role}\"), m_values.at({index}));\n}}\n\n"
            f"void ColorPalette::set_{prop}(const QColor &color)\n{{\n"
            f"    setRole(QStringLiteral(\"{role}\"), color);\n}}\n\n"
        )
    cpp.append(
        "QColor ColorPalette::mix(const QColor &first, const QColor &second, qreal amount)\n{\n"
        "    const qreal a = clamp01(amount);\n"
        "    return QColor::fromRgbF(static_cast<float>(a * first.redF() + (1 - a) * second.redF()),\n"
        "                            static_cast<float>(a * first.greenF() + (1 - a) * second.greenF()),\n"
        "                            static_cast<float>(a * first.blueF() + (1 - a) * second.blueF()),\n"
        "                            static_cast<float>(a * first.alphaF() + (1 - a) * second.alphaF()));\n}\n\n"
        "QColor ColorPalette::applyAlpha(const QColor &color, qreal alpha)\n{\n"
        "    return QColor::fromRgbF(color.redF(), color.greenF(), color.blueF(), clamp01(alpha));\n}\n\n"
    )
    for name, expr in DERIVED:
        cpp.append(
            f"QColor ColorPalette::{name}() const\n{{\n"
            f"    const QColor ov = overrideFor(\"{name}\");\n    if (ov.isValid())\n        return ov;\n"
            f"    return {translate(expr)};\n}}\n\n"
            f"void ColorPalette::set_{name}(const QColor &color)\n{{\n"
            f"    setRole(QStringLiteral(\"{name}\"), color);\n}}\n\n"
        )
    cpp.append("QColor ColorPalette::derived(const char *name) const\n{\n")
    for index, (name, _) in enumerate(DERIVED):
        keyword = "if" if index == 0 else "else if"
        cpp.append(f'    {keyword} (qstrcmp(name, "{name}") == 0)\n        return {name}();\n')
    cpp.append("    return {};\n}\n\n")
    cpp.append(
        """QString ColorPalette::roleToProperty(const QString &role)
{
    QString name = role.trimmed();
    if (name == QStringLiteral("source_color") || name == QStringLiteral("sourceColor"))
        return QStringLiteral("sourceColor");
    if (name.startsWith(QStringLiteral("m3")))
        return propertyNamesList().contains(name) ? name : QString();
    if (name.startsWith(QStringLiteral("col"))) {
        if (name.size() <= 3 || !name.at(3).isUpper())
            return {};
        name = name.mid(3);
    }
    const QString snake = camelToSnake(name);
    return roleNamesList().contains(snake) ? snakeToM3(snake) : QString();
}

QString ColorPalette::propertyToRole(const QString &property)
{
    if (property == QStringLiteral("sourceColor"))
        return QStringLiteral("source_color");
    const auto index = propertyNamesList().indexOf(property);
    return index < 0 ? QString() : roleNamesList().at(index);
}

"""
        "QStringList ColorPalette::roleNamesList()\n{\n"
        "    static const QStringList names = [] {\n"
        "        QStringList list;\n        for (const char *name : kRoleNames)\n"
        "            list.append(QString::fromLatin1(name));\n        return list;\n    }();\n"
        "    return names;\n}\n\n"
        "QStringList ColorPalette::propertyNamesList()\n{\n"
        "    static const QStringList names = [] {\n"
        "        QStringList list;\n        for (const QString &role : roleNamesList())\n"
        "            list.append(snakeToM3(role));\n        return list;\n    }();\n"
        "    return names;\n}\n\n"
        "QString ColorPalette::snakeToM3(const QString &role)\n{\n"
        "    const QStringList parts = role.split(QLatin1Char('_'));\n"
        "    QString result = QStringLiteral(\"m3\") + parts.first();\n"
        "    for (int i = 1; i < parts.size(); ++i)\n"
        "        result += parts.at(i).left(1).toUpper() + parts.at(i).mid(1);\n"
        "    return result;\n}\n\n"
        "QString ColorPalette::canonicalRole(const QString &role)\n{\n"
        "    static const QStringList derivedNames = [] {\n"
        "        QStringList list;\n"
    )
    cpp.extend(f'        list.append(QStringLiteral("{name}"));\n' for name in derived_names)
    cpp.append(
        "        return list;\n    }();\n"
        """    const QString name = role.trimmed();
    if (name.startsWith(QStringLiteral("col")) && derivedNames.contains(name))
        return name;
    return propertyToRole(roleToProperty(name));
}

bool ColorPalette::hasRole(const QString &role) const
{
    return !canonicalRole(role).isEmpty();
}

QColor ColorPalette::color(const QString &role) const
{
    const QString name = canonicalRole(role);
    if (name.isEmpty())
        return {};
    if (name == QStringLiteral("source_color"))
        return sourceColor();
    if (name.startsWith(QStringLiteral("col")))
        return derived(name.toLatin1().constData());
    return raw(name.toLatin1().constData());
}

bool ColorPalette::setRole(const QString &role, const QColor &color)
{
    return applyOverrides({{role, color}});
}

void ColorPalette::clearRole(const QString &role)
{
    const QString name = canonicalRole(role);
    if (!m_overrides.remove(name))
        return;
    if (name == QStringLiteral("source_color"))
        emit sourceColorChanged();
    emit overridesChanged();
    emit roleValueChanged();
    emit roleChanged(name);
}

void ColorPalette::clearOverrides()
{
    if (m_overrides.isEmpty())
        return;
    const bool hasSource = m_overrides.contains(QStringLiteral("source_color"));
    m_overrides.clear();
    if (hasSource)
        emit sourceColorChanged();
    emit overridesChanged();
    emit roleValueChanged();
}

QVariantMap ColorPalette::roleOverrides() const
{
    QVariantMap result;
    for (auto it = m_overrides.constBegin(); it != m_overrides.constEnd(); ++it)
        result.insert(it.key(), colorString(it.value()));
    return result;
}

QColor ColorPalette::defaultColor(const QString &role, bool dark) const
{
    const QString property = roleToProperty(role);
    if (property == QStringLiteral("sourceColor"))
"""
        f'        return QColor(QStringLiteral("{seed}"));\n'
        """    const auto index = propertyNamesList().indexOf(property);
    if (index < 0)
        return {};
    return (dark ? defaultDark() : defaultLight()).at(index);
}

bool ColorPalette::applyOverrides(const QVariantMap &input, bool *ok)
{
    if (ok)
        *ok = false;
    QHash<QString, QColor> pending;
    for (auto it = input.constBegin(); it != input.constEnd(); ++it) {
        const QString name = canonicalRole(it.key());
        const QColor value = it.value().value<QColor>();
        if (name.isEmpty() || !value.isValid() || (pending.contains(name) && pending.value(name) != value))
            return false;
        pending.insert(name, value);
    }

    QStringList changed;
    for (auto it = pending.constBegin(); it != pending.constEnd(); ++it) {
        if (m_overrides.value(it.key()) != it.value()) {
            m_overrides.insert(it.key(), it.value());
            changed.append(it.key());
        }
    }
    if (ok)
        *ok = true;
    if (changed.isEmpty())
        return true;
    if (changed.contains(QStringLiteral("source_color")))
        emit sourceColorChanged();
    emit overridesChanged();
    emit roleValueChanged();
    for (const QString &name : changed)
        emit roleChanged(name);
    return true;
}

"""
        "void ColorPalette::setBaseRoles(const QVariantMap &input, bool dark)\n{\n"
        "    const QVector<QColor> &fallback = dark ? defaultDark() : defaultLight();\n"
        "    QVector<QColor> next = fallback;\n"
        "    for (auto it = input.constBegin(); it != input.constEnd(); ++it) {\n"
        "        if (it.key() == QStringLiteral(\"source_color\"))\n            continue;\n"
        "        const QString property = roleToProperty(it.key());\n"
        "        const int index = property.isEmpty() ? -1 : propertyNamesList().indexOf(property);\n"
        "        if (index < 0)\n            continue;\n"
        "        const QColor value = it.value().canConvert<QColor>() ? it.value().value<QColor>()\n"
        "                                                             : QColor(it.value().toString());\n"
        "        if (value.isValid())\n            next[index] = value;\n    }\n"
        "    if (m_dark != dark) {\n        m_dark = dark;\n        emit darkChanged();\n    }\n"
        "    m_values = next;\n"
        "    if (input.contains(QStringLiteral(\"source_color\"))) {\n"
        "        const QColor source = input.value(QStringLiteral(\"source_color\")).value<QColor>();\n"
        "        if (source.isValid() && source != m_sourceColor) {\n"
        "            m_sourceColor = source;\n"
        "            if (!m_overrides.contains(QStringLiteral(\"source_color\")))\n"
        "                emit sourceColorChanged();\n        }\n    }\n"
        "    emit roleValueChanged();\n}\n\n"
        "QVariantMap ColorPalette::roles() const\n{\n"
        "    QVariantMap result;\n    const QStringList &names = roleNamesList();\n"
        "    for (int i = 0; i < names.size(); ++i) {\n"
        "        const QString &name = names.at(i);\n"
        "        result.insert(name, colorString(m_overrides.value(name, m_values.at(i))));\n    }\n"
        "    result.insert(QStringLiteral(\"source_color\"), colorString(sourceColor()));\n"
        "    return result;\n}\n\n"
        "void ColorPalette::resetToDefaults(bool dark)\n{\n"
        "    clearOverrides();\n"
        f'    setBaseRoles({{{{QStringLiteral("source_color"), QStringLiteral("{seed}")}}}}, dark);\n}}\n\n'
        "} // namespace md3e\n"
    )
    with open(os.path.join(ROOT, "src", "color", "ColorPalette.cpp"), "w") as handle:
        handle.write("".join(cpp))
    print("generated ColorPalette.h/.cpp")


if __name__ == "__main__":
    main()
