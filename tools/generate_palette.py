#!/usr/bin/env python3
"""Regenerate src/color/ColorPalette.{h,cpp}.

Input: src/color/data/default-palette-dark.json and default-palette-light.json.
Each file stores the 49 M3 role values produced by the optional MCU engine for
the library's default seed (tonal-spot, spec 2021). The derived col* roles are
defined below from the MD3 state-layer model: a coloured layer plus 8% / 12%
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
    ("colLayer0Hover", "mix(D(colLayer0), D(colOnLayer0), 0.08)"),
    ("colLayer0Active", "mix(D(colLayer0), D(colOnLayer0), 0.12)"),
    ("colLayer1Hover", "mix(D(colLayer1), D(colOnLayer1), 0.08)"),
    ("colLayer1Active", "mix(D(colLayer1), D(colOnLayer1), 0.12)"),
    ("colLayer2Hover", "mix(D(colLayer2), D(colOnLayer2), 0.08)"),
    ("colLayer2Active", "mix(D(colLayer2), D(colOnLayer2), 0.12)"),
    ("colLayer3Hover", "mix(D(colLayer3), D(colOnLayer3), 0.08)"),
    ("colLayer3Active", "mix(D(colLayer3), D(colOnLayer3), 0.12)"),
    ("colLayer4Hover", "mix(D(colLayer4), D(colOnLayer4), 0.08)"),
    ("colLayer4Active", "mix(D(colLayer4), D(colOnLayer4), 0.12)"),
    ("colPrimary", "M3(primary)"),
    ("colOnPrimary", "M3(on_primary)"),
    ("colPrimaryHover", "mix(D(colPrimary), D(colOnPrimary), 0.08)"),
    ("colPrimaryActive", "mix(D(colPrimary), D(colOnPrimary), 0.12)"),
    ("colPrimaryContainer", "M3(primary_container)"),
    ("colOnPrimaryContainer", "M3(on_primary_container)"),
    ("colPrimaryContainerHover", "mix(D(colPrimaryContainer), D(colOnPrimaryContainer), 0.08)"),
    ("colPrimaryContainerActive", "mix(D(colPrimaryContainer), D(colOnPrimaryContainer), 0.12)"),
    ("colPrimaryFixed", "M3(primary_fixed)"),
    ("colPrimaryFixedDim", "M3(primary_fixed_dim)"),
    ("colOnPrimaryFixed", "M3(on_primary_fixed)"),
    ("colOnPrimaryFixedVariant", "M3(on_primary_fixed_variant)"),
    ("colSecondary", "M3(secondary)"),
    ("colOnSecondary", "M3(on_secondary)"),
    ("colSecondaryHover", "mix(D(colSecondary), D(colOnSecondary), 0.08)"),
    ("colSecondaryActive", "mix(D(colSecondary), D(colOnSecondary), 0.12)"),
    ("colSecondaryContainer", "M3(secondary_container)"),
    ("colOnSecondaryContainer", "M3(on_secondary_container)"),
    ("colSecondaryContainerHover", "mix(D(colSecondaryContainer), D(colOnSecondaryContainer), 0.08)"),
    ("colSecondaryContainerActive", "mix(D(colSecondaryContainer), D(colOnSecondaryContainer), 0.12)"),
    ("colSecondaryFixed", "M3(secondary_fixed)"),
    ("colSecondaryFixedDim", "M3(secondary_fixed_dim)"),
    ("colOnSecondaryFixed", "M3(on_secondary_fixed)"),
    ("colOnSecondaryFixedVariant", "M3(on_secondary_fixed_variant)"),
    ("colTertiary", "M3(tertiary)"),
    ("colOnTertiary", "M3(on_tertiary)"),
    ("colTertiaryHover", "mix(D(colTertiary), D(colOnTertiary), 0.08)"),
    ("colTertiaryActive", "mix(D(colTertiary), D(colOnTertiary), 0.12)"),
    ("colTertiaryContainer", "M3(tertiary_container)"),
    ("colOnTertiaryContainer", "M3(on_tertiary_container)"),
    ("colTertiaryContainerHover", "mix(D(colTertiaryContainer), D(colOnTertiaryContainer), 0.08)"),
    ("colTertiaryContainerActive", "mix(D(colTertiaryContainer), D(colOnTertiaryContainer), 0.12)"),
    ("colTertiaryFixed", "M3(tertiary_fixed)"),
    ("colTertiaryFixedDim", "M3(tertiary_fixed_dim)"),
    ("colOnTertiaryFixed", "M3(on_tertiary_fixed)"),
    ("colOnTertiaryFixedVariant", "M3(on_tertiary_fixed_variant)"),
    ("colSurfaceContainerLow", "M3(surface_container_low)"),
    ("colSurfaceContainer", "M3(surface_container)"),
    ("colSurfaceContainerHigh", "M3(surface_container_high)"),
    ("colSurfaceContainerHighest", "M3(surface_container_highest)"),
    ("colSurfaceContainerHighestHover", "mix(M3(surface_container_highest), M3(on_surface), 0.08)"),
    ("colSurfaceContainerHighestActive", "mix(M3(surface_container_highest), M3(on_surface), 0.12)"),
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
    ("colErrorHover", "mix(D(colError), D(colOnError), 0.08)"),
    ("colErrorActive", "mix(D(colError), D(colOnError), 0.12)"),
    ("colErrorContainer", "M3(error_container)"),
    ("colOnErrorContainer", "M3(on_error_container)"),
    ("colErrorContainerHover", "mix(D(colErrorContainer), D(colOnErrorContainer), 0.08)"),
    ("colErrorContainerActive", "mix(D(colErrorContainer), D(colOnErrorContainer), 0.12)"),
]


def m3_property(role):
    head, *tail = role.split("_")
    return "m3" + head + "".join(part[:1].upper() + part[1:] for part in tail)


def camel_to_snake(name):
    snake = ""
    for char in name:
        if char.isupper():
            if snake:
                snake += "_"
            snake += char.lower()
        else:
            snake += char
    return snake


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
    header.append("    explicit ColorPalette(QObject *parent = nullptr);\n")
    header.append("    static ColorPalette *instance();\n")
    header.append("    static ColorPalette *create(QQmlEngine *engine, QJSEngine *jsEngine);\n\n")
    header.append("    QStringList roleNames() const;\n")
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
        "    void roleChanged(const QString &role);\n"
        "    void sourceColorChanged();\n"
        "    void darkChanged();\n\n"
        "  private:\n"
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
        "QColor ColorPalette::sourceColor() const { return m_sourceColor; }\n\n"
        "void ColorPalette::setSourceColor(const QColor &color)\n{\n"
        "    if (!color.isValid() || m_sourceColor == color)\n        return;\n"
        "    m_sourceColor = color;\n    emit sourceColorChanged();\n}\n\n"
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
            f"    if (!color.isValid())\n        return;\n"
            f"    if (m_overrides.value(QStringLiteral(\"{role}\"), m_values.at({index})) == color)\n        return;\n"
            f"    m_overrides.insert(QStringLiteral(\"{role}\"), color);\n"
            f"    emit roleValueChanged();\n    emit roleChanged(QStringLiteral(\"{role}\"));\n}}\n\n"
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
            f"    if (!color.isValid())\n        return;\n"
            f"    if (m_overrides.value(QStringLiteral(\"{name}\")) == color)\n        return;\n"
            f"    m_overrides.insert(QStringLiteral(\"{name}\"), color);\n"
            f"    emit roleValueChanged();\n    emit roleChanged(QStringLiteral(\"{name}\"));\n}}\n\n"
        )
    cpp.append("QColor ColorPalette::derived(const char *name) const\n{\n")
    cpp.append("    const QColor ov = overrideFor(name);\n    if (ov.isValid())\n        return ov;\n")
    for index, (name, _) in enumerate(DERIVED):
        keyword = "if" if index == 0 else "else if"
        cpp.append(f'    {keyword} (qstrcmp(name, "{name}") == 0)\n        return {name}();\n')
    cpp.append("    return {};\n}\n\n")
    cpp.append(
        "QString ColorPalette::roleToProperty(const QString &role)\n{\n"
        "    QString name = role.trimmed();\n    if (name.isEmpty())\n        return {};\n"
        "    if (name.startsWith(QStringLiteral(\"m3\")) && name.size() > 2) {\n"
        "        return roleNamesList().contains(camelToSnake(name.mid(2))) ? name : QString();\n"
        "    }\n"
        "    if (name.startsWith(QStringLiteral(\"col\")) && name.size() > 3)\n"
        "        name = name.mid(3);\n"
        "    const QString snake = camelToSnake(name);\n"
        "    if (!roleNamesList().contains(snake))\n        return {};\n"
        "    return snakeToM3(snake);\n}\n\n"
        "QString ColorPalette::propertyToRole(const QString &property)\n{\n"
        "    if (!property.startsWith(QStringLiteral(\"m3\")) || property.size() <= 2)\n        return {};\n"
        "    return camelToSnake(property.mid(2));\n}\n\n"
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
        "bool ColorPalette::hasRole(const QString &role) const\n{\n"
        "    static const QStringList derivedNames = [] {\n"
        "        QStringList list;\n"
    )
    cpp.extend(f'        list.append(QStringLiteral("{name}"));\n' for name in derived_names)
    cpp.append(
        "        return list;\n    }();\n"
        "    const QString name = role.trimmed();\n"
        "    if (name.startsWith(QStringLiteral(\"col\")) && derivedNames.contains(name))\n        return true;\n"
        "    if (name == QStringLiteral(\"source_color\") || name == QStringLiteral(\"sourceColor\"))\n        return true;\n"
        "    return !roleToProperty(name).isEmpty();\n}\n\n"
        "QColor ColorPalette::color(const QString &role) const\n{\n"
        "    const QString name = role.trimmed();\n"
        "    if (name.startsWith(QStringLiteral(\"col\")) && name.size() > 3)\n"
        "        return derived(name.toLatin1().constData());\n"
        "    if (name == QStringLiteral(\"source_color\") || name == QStringLiteral(\"sourceColor\"))\n"
        "        return m_sourceColor;\n"
        "    const QString property = roleToProperty(name);\n"
        "    if (property.isEmpty())\n        return {};\n"
        "    const int index = propertyNamesList().indexOf(property);\n"
        "    if (index < 0)\n        return {};\n"
        "    const QString snake = roleNamesList().at(index);\n"
        "    return m_overrides.value(snake, m_values.at(index));\n}\n\n"
        "bool ColorPalette::setRole(const QString &role, const QColor &color)\n{\n"
        "    if (!color.isValid())\n        return false;\n"
        "    const QString name = role.trimmed();\n"
        "    if (name == QStringLiteral(\"source_color\") || name == QStringLiteral(\"sourceColor\")) {\n"
        "        setSourceColor(color);\n        return true;\n    }\n"
        "    if (name.startsWith(QStringLiteral(\"col\")) && name.size() > 3) {\n"
        "        if (!hasRole(name))\n            return false;\n"
        "        if (m_overrides.value(name) == color)\n            return true;\n"
        "        m_overrides.insert(name, color);\n        emit roleValueChanged();\n"
        "        emit roleChanged(name);\n        return true;\n    }\n"
        "    const QString property = roleToProperty(name);\n"
        "    if (property.isEmpty())\n        return false;\n"
        "    const int index = propertyNamesList().indexOf(property);\n"
        "    if (index < 0)\n        return false;\n"
        "    const QString snake = roleNamesList().at(index);\n"
        "    m_overrides.insert(snake, color);\n    emit roleValueChanged();\n"
        "    emit roleChanged(snake);\n    return true;\n}\n\n"
        "void ColorPalette::clearRole(const QString &role)\n{\n"
        "    const QString name = role.trimmed();\n"
        "    if (name.startsWith(QStringLiteral(\"col\"))) {\n"
        "        if (m_overrides.remove(name) > 0) {\n"
        "            emit roleValueChanged();\n            emit roleChanged(name);\n        }\n        return;\n    }\n"
        "    const QString property = roleToProperty(name);\n"
        "    const int index = property.isEmpty() ? -1 : propertyNamesList().indexOf(property);\n"
        "    if (index >= 0) {\n"
        "        const QString snake = roleNamesList().at(index);\n"
        "        if (m_overrides.remove(snake) > 0) {\n"
        "            emit roleValueChanged();\n            emit roleChanged(snake);\n        }\n    }\n}\n\n"
        "void ColorPalette::clearOverrides()\n{\n"
        "    if (m_overrides.isEmpty())\n        return;\n"
        "    m_overrides.clear();\n    emit roleValueChanged();\n}\n\n"
        "QVariantMap ColorPalette::roleOverrides() const\n{\n"
        "    QVariantMap result;\n"
        "    for (auto it = m_overrides.constBegin(); it != m_overrides.constEnd(); ++it)\n"
        "        result.insert(it.key(), it.value().name(QColor::HexRgb));\n    return result;\n}\n\n"
        f"QColor ColorPalette::defaultColor(const QString &role, bool dark) const\n{{\n"
        f"    if (role == QStringLiteral(\"source_color\"))\n        return QColor(QStringLiteral(\"{seed}\"));\n"
        "    const QString property = roleToProperty(role);\n"
        "    if (property.isEmpty())\n        return {};\n"
        "    const int index = propertyNamesList().indexOf(property);\n"
        "    if (index < 0)\n        return {};\n"
        "    return (dark ? defaultDark() : defaultLight()).at(index);\n}\n\n"
        "bool ColorPalette::applyOverrides(const QVariantMap &input, bool *ok)\n{\n"
        "    bool allValid = true;\n    bool changed = false;\n"
        "    for (auto it = input.begin(); it != input.end(); ++it) {\n"
        "        const QString key = it.key();\n"
        "        const QColor value = it.value().canConvert<QColor>() ? it.value().value<QColor>()\n"
        "                                                             : QColor(it.value().toString());\n"
        "        if (!value.isValid() || !hasRole(key)) {\n"
        "            allValid = false;\n            continue;\n        }\n"
        "        if (key == QStringLiteral(\"source_color\")) {\n"
        "            setSourceColor(value);\n            continue;\n        }\n"
        "        QString canonical = key;\n"
        "        if (!canonical.startsWith(QStringLiteral(\"col\")))\n"
        "            canonical = propertyToRole(roleToProperty(canonical));\n"
        "        if (m_overrides.value(canonical) == value)\n            continue;\n"
        "        m_overrides.insert(canonical, value);\n        changed = true;\n"
        "        emit roleChanged(canonical);\n    }\n"
        "    if (changed)\n        emit roleValueChanged();\n"
        "    if (ok != nullptr)\n        *ok = allValid;\n    return allValid;\n}\n\n"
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
        "        const QColor source = QColor(input.value(QStringLiteral(\"source_color\")).toString());\n"
        "        if (source.isValid() && source != m_sourceColor) {\n"
        "            m_sourceColor = source;\n            emit sourceColorChanged();\n        }\n    }\n"
        "    emit roleValueChanged();\n}\n\n"
        "QVariantMap ColorPalette::roles() const\n{\n"
        "    QVariantMap result;\n    const QStringList &names = roleNamesList();\n"
        "    for (int i = 0; i < names.size(); ++i) {\n"
        "        const QString &name = names.at(i);\n"
        "        result.insert(name, m_overrides.value(name, m_values.at(i)).name(QColor::HexRgb));\n    }\n"
        "    result.insert(QStringLiteral(\"source_color\"), m_sourceColor.name(QColor::HexRgb));\n"
        "    return result;\n}\n\n"
        "void ColorPalette::resetToDefaults(bool dark)\n{\n"
        "    m_overrides.clear();\n    setBaseRoles(QVariantMap(), dark);\n"
        f"    setSourceColor(QColor(QStringLiteral(\"{seed}\")));\n}}\n\n"
        "} // namespace md3e\n"
    )
    with open(os.path.join(ROOT, "src", "color", "ColorPalette.cpp"), "w") as handle:
        handle.write("".join(cpp))
    print("generated ColorPalette.h/.cpp")


if __name__ == "__main__":
    main()
