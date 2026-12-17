import json, re
import os
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
dark=json.load(open(os.path.join(ROOT,'tests/data/clavis-palette-dark.json')))
light=json.load(open(os.path.join(ROOT,'tests/data/clavis-palette-light.json')))
order=['background','on_background','surface','on_surface','surface_variant','on_surface_variant','surface_dim','surface_bright','surface_container_lowest','surface_container_low','surface_container','surface_container_high','surface_container_highest','surface_tint','inverse_surface','inverse_on_surface','inverse_primary','outline','outline_variant','scrim','shadow','primary','on_primary','primary_container','on_primary_container','primary_fixed','primary_fixed_dim','on_primary_fixed','on_primary_fixed_variant','secondary','on_secondary','secondary_container','on_secondary_container','secondary_fixed','secondary_fixed_dim','on_secondary_fixed','on_secondary_fixed_variant','tertiary','on_tertiary','tertiary_container','on_tertiary_container','tertiary_fixed','tertiary_fixed_dim','on_tertiary_fixed','on_tertiary_fixed_variant','error','on_error','error_container','on_error_container']
def prop(r):
    p=r.split('_'); s='m3'+p[0]
    for x in p[1:]: s+=x[0].upper()+x[1:]
    return s
D = {
 'colSubtext':'M3(outline)',
 'colLayer0Base':'M3(surface_container)',
 'colLayer0':'transparentize(colLayer0Base, backgroundTransparency)',
 'colOnLayer0':'M3(on_background)',
 'colLayer0Hover':'transparentize(mix(colLayer0, colOnLayer0, 0.9), contentTransparency)',
 'colLayer0Active':'transparentize(mix(colLayer0, colOnLayer0, 0.8), contentTransparency)',
 'colLayer0Border':'mix(M3(outline_variant), colLayer0, 0.4)',
 'colLayer1Base':'M3(surface_container_low)',
 'colLayer1':'solveOverlayColor(colLayer0Base, colLayer1Base, 1 - contentTransparency)',
 'colOnLayer1':'M3(on_surface_variant)',
 'colOnLayer1Inactive':'mix(colOnLayer1, colLayer1, 0.45)',
 'colLayer1Hover':'transparentize(mix(colLayer1, colOnLayer1, 0.92), contentTransparency)',
 'colLayer1Active':'transparentize(mix(colLayer1, colOnLayer1, 0.85), contentTransparency)',
 'colLayer2Base':'M3(surface_container)',
 'colLayer2':'solveOverlayColor(colLayer1Base, colLayer2Base, 1 - contentTransparency)',
 'colLayer2Hover':'solveOverlayColor(colLayer1Base, mix(colLayer2Base, colOnLayer2, 0.90), 1 - contentTransparency)',
 'colLayer2Active':'solveOverlayColor(colLayer1Base, mix(colLayer2Base, colOnLayer2, 0.80), 1 - contentTransparency)',
 'colLayer2Disabled':'solveOverlayColor(colLayer1Base, mix(colLayer2Base, M3(background), 0.8), 1 - contentTransparency)',
 'colOnLayer2':'M3(on_surface)',
 'colOnLayer2Disabled':'mix(colOnLayer2, M3(background), 0.4)',
 'colLayer3Base':'M3(surface_bright)',
 'colLayer3':'colLayer3Base',
 'colLayer3Hover':'mix(colLayer3Base, colOnLayer3, 0.90)',
 'colLayer3Active':'mix(colLayer3Base, colOnLayer3, 0.80)',
 'colOnLayer3':'M3(on_surface)',
 'colLayer4Base':'M3(surface_container_highest)',
 'colLayer4':'solveOverlayColor(colLayer3Base, colLayer4Base, 1 - contentTransparency)',
 'colLayer4Hover':'solveOverlayColor(colLayer3Base, mix(colLayer4Base, colOnLayer4, 0.90), 1 - contentTransparency)',
 'colLayer4Active':'solveOverlayColor(colLayer3Base, mix(colLayer4Base, colOnLayer4, 0.80), 1 - contentTransparency)',
 'colOnLayer4':'M3(on_surface)',
 'colPrimary':'M3(primary)',
 'colOnPrimary':'M3(on_primary)',
 'colPrimaryHover':'mix(colPrimary, colLayer1Hover, 0.87)',
 'colPrimaryActive':'mix(colPrimary, colLayer1Active, 0.7)',
 'colPrimaryContainer':'M3(primary_container)',
 'colOnPrimaryContainer':'M3(on_primary_container)',
 'colPrimaryContainerHover':'mix(colPrimaryContainer, colOnPrimaryContainer, 0.9)',
 'colPrimaryContainerActive':'mix(colPrimaryContainer, colOnPrimaryContainer, 0.8)',
 'colPrimaryFixed':'M3(primary_fixed)',
 'colPrimaryFixedDim':'M3(primary_fixed_dim)',
 'colOnPrimaryFixed':'M3(on_primary_fixed)',
 'colOnPrimaryFixedVariant':'M3(on_primary_fixed_variant)',
 'colSecondary':'M3(secondary)',
 'colOnSecondary':'M3(on_secondary)',
 'colSecondaryHover':'mix(colSecondary, colLayer1Hover, 0.85)',
 'colSecondaryActive':'mix(colSecondary, colLayer1Active, 0.4)',
 'colSecondaryContainer':'M3(secondary_container)',
 'colOnSecondaryContainer':'M3(on_secondary_container)',
 'colSecondaryContainerHover':'mix(colSecondaryContainer, colOnSecondaryContainer, 0.90)',
 'colSecondaryContainerActive':'mix(colSecondaryContainer, colOnSecondaryContainer, 0.54)',
 'colSecondaryFixed':'M3(secondary_fixed)',
 'colSecondaryFixedDim':'M3(secondary_fixed_dim)',
 'colOnSecondaryFixed':'M3(on_secondary_fixed)',
 'colOnSecondaryFixedVariant':'M3(on_secondary_fixed_variant)',
 'colTertiary':'M3(tertiary)',
 'colOnTertiary':'M3(on_tertiary)',
 'colTertiaryHover':'mix(colTertiary, colLayer1Hover, 0.85)',
 'colTertiaryActive':'mix(colTertiary, colLayer1Active, 0.4)',
 'colTertiaryContainer':'M3(tertiary_container)',
 'colOnTertiaryContainer':'M3(on_tertiary_container)',
 'colTertiaryContainerHover':'mix(colTertiaryContainer, colOnTertiaryContainer, 0.90)',
 'colTertiaryContainerActive':'mix(colTertiaryContainer, colLayer1Active, 0.54)',
 'colTertiaryFixed':'M3(tertiary_fixed)',
 'colTertiaryFixedDim':'M3(tertiary_fixed_dim)',
 'colOnTertiaryFixed':'M3(on_tertiary_fixed)',
 'colOnTertiaryFixedVariant':'M3(on_tertiary_fixed_variant)',
 'colBackgroundSurfaceContainer':'transparentize(M3(surface_container), backgroundTransparency)',
 'colSurfaceContainerLow':'solveOverlayColor(M3(background), M3(surface_container_low), 1 - contentTransparency)',
 'colSurfaceContainer':'solveOverlayColor(M3(surface_container_low), M3(surface_container), 1 - contentTransparency)',
 'colSurfaceContainerHigh':'solveOverlayColor(M3(surface_container), M3(surface_container_high), 1 - contentTransparency)',
 'colSurfaceContainerHighest':'solveOverlayColor(M3(surface_container_high), M3(surface_container_highest), 1 - contentTransparency)',
 'colSurfaceContainerHighestHover':'mix(M3(surface_container_highest), M3(on_surface), 0.95)',
 'colSurfaceContainerHighestActive':'mix(M3(surface_container_highest), M3(on_surface), 0.85)',
 'colOnSurface':'M3(on_surface)',
 'colOnSurfaceVariant':'M3(on_surface_variant)',
 'colInversePrimary':'M3(inverse_primary)',
 'colOnImage':'QColor::fromRgbF(1.0, 1.0, 1.0, 0.96)',
 'colOnImageMuted':'applyAlpha(colOnImage, 0.82)',
 'colWeatherCardSurface':'M3(surface_container_lowest)',
 'colOnWeatherCardSurface':'M3(on_surface)',
 'colOnWeatherCardSurfaceVariant':'M3(on_surface_variant)',
 'colTooltip':'M3(inverse_surface)',
 'colOnTooltip':'M3(inverse_on_surface)',
 'colScrim':'transparentize(M3(scrim), 0.5)',
 'colShadow':'transparentize(M3(shadow), 0.7)',
 'colOutline':'M3(outline)',
 'colOutlineVariant':'M3(outline_variant)',
 'colError':'M3(error)',
 'colOnError':'M3(on_error)',
 'colErrorHover':'mix(colError, colLayer1Hover, 0.85)',
 'colErrorActive':'mix(colError, colLayer1Active, 0.7)',
 'colErrorContainer':'M3(error_container)',
 'colOnErrorContainer':'M3(on_error_container)',
 'colErrorContainerHover':'mix(colErrorContainer, colOnErrorContainer, 0.90)',
 'colErrorContainerActive':'mix(colErrorContainer, colOnErrorContainer, 0.70)',
}
dnames=list(D.keys())
# col* role -> underlying raw role (for theme role lookup)
# Actually col roles are independent; ColorPalette::color(name) supports col names as override keys.

# ---------------- header ----------------
h=[]
h.append('''#pragma once

#include <QColor>
#include <QHash>
#include <QObject>
#include <QString>
#include <QStringList>
#include <QVariantMap>
#include <QVector>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

namespace md3e {

// Live MD3 semantic palette for MD3E.Color. Raw m3 roles default to the
// Clavis project palette (spec 2021, seed #669cb1) per Light/Dark mode and can
// be replaced by any ColorEngine through MD3E.Theme. Derived col* roles mirror
// the source project Appearance.colors formulas. Every raw or derived role can
// also be overridden explicitly through setRole() or the property setter; the
// overrides always win over computed values.
class ColorPalette : public QObject {
    Q_OBJECT
    QML_SINGLETON
    QML_NAMED_ELEMENT(ColorScheme)

    Q_PROPERTY(QStringList roleNames READ roleNames CONSTANT)
    Q_PROPERTY(QColor sourceColor READ sourceColor WRITE setSourceColor NOTIFY sourceColorChanged)
    Q_PROPERTY(bool dark READ dark WRITE setDark NOTIFY darkChanged)
    Q_PROPERTY(qreal backgroundTransparency READ backgroundTransparency WRITE setBackgroundTransparency NOTIFY appearanceChanged)
    Q_PROPERTY(qreal contentTransparency READ contentTransparency WRITE setContentTransparency NOTIFY appearanceChanged)
    Q_PROPERTY(QObject *colors READ colors CONSTANT)
    Q_PROPERTY(QObject *m3colors READ colors CONSTANT)
''')
for r in order:
    p=prop(r)
    h.append(f'    Q_PROPERTY(QColor {p} READ {p} WRITE set_{p} NOTIFY roleValueChanged)\n')
for d in dnames:
    h.append(f'    Q_PROPERTY(QColor {d} READ {d} WRITE set_{d} NOTIFY roleValueChanged)\n')
h.append('''
  public:
    explicit ColorPalette(QObject *parent);
    static ColorPalette *instance();
    static ColorPalette *create(QQmlEngine *engine, QJSEngine *jsEngine);

    QStringList roleNames() const;
    QColor sourceColor() const;
    void setSourceColor(const QColor &color);
    bool dark() const;
    void setDark(bool dark);
    qreal backgroundTransparency() const;
    void setBackgroundTransparency(qreal value);
    qreal contentTransparency() const;
    void setContentTransparency(qreal value);
    QObject *colors();
''')
for r in order:
    p=prop(r)
    h.append(f'    QColor {p}() const;\n    void set_{p}(const QColor &color);\n')
for d in dnames:
    h.append(f'    QColor {d}() const;\n    void set_{d}(const QColor &color);\n')
h.append('''
    // Lookup by snake_case role, m3<Role> or col<Role> property name.
    Q_INVOKABLE QColor color(const QString &role) const;
    Q_INVOKABLE bool hasRole(const QString &role) const;
    Q_INVOKABLE QColor defaultColor(const QString &role, bool dark) const;

    // Sets an explicit override (raw m3 role or derived col role). Setting a
    // raw role also clears nothing else; derived roles recompute from it.
    Q_INVOKABLE bool setRole(const QString &role, const QColor &color);
    Q_INVOKABLE void clearRole(const QString &role);
    Q_INVOKABLE void clearOverrides();

    // Applies a snake_case/col role map as explicit overrides. Returns true if
    // every entry was recognised and valid; ok reports the same result.
    Q_INVOKABLE bool applyOverrides(const QVariantMap &roles, bool *ok = nullptr);
    Q_INVOKABLE QVariantMap roleOverrides() const;

    // Replaces the raw base roles from an engine result (snake_case map) and
    // resets roles absent from the map to the built-in default for the mode.
    // Explicit derived-role overrides are kept unless clearOverrides is called.
    void setBaseRoles(const QVariantMap &roles, bool dark);
    Q_INVOKABLE void resetToDefaults(bool dark);

    // The raw base palette as snake_case role -> #rrggbb, source_color included.
    Q_INVOKABLE QVariantMap roles() const;

    static QString roleToProperty(const QString &role);
    static QString propertyToRole(const QString &property);
    static QStringList roleNamesList();
    static QStringList propertyNamesList();
    static QString snakeToM3(const QString &role);
    static const QVector<QColor> &defaultDark();
    static const QVector<QColor> &defaultLight();

    Q_INVOKABLE static QColor mix(const QColor &first, const QColor &second, qreal amount = 0.5);
    Q_INVOKABLE static QColor transparentize(const QColor &color, qreal amount = 1.0);
    Q_INVOKABLE static QColor applyAlpha(const QColor &color, qreal alpha);
    Q_INVOKABLE static QColor solveOverlayColor(const QColor &base, const QColor &target, qreal opacity);

  signals:
    void roleValueChanged();
    void roleChanged(const QString &role);
    void sourceColorChanged();
    void darkChanged();
    void appearanceChanged();

  private:
    QColor raw(const char *role) const;
    QColor derived(const char *name) const;
    QColor overrideFor(const char *name) const;
    void setOverride(const QString &name, const QColor &color);

    QVector<QColor> m_values;
    QHash<QString, QColor> m_overrides;
    QColor m_sourceColor;
    bool m_dark = true;
    qreal m_backgroundTransparency = 0.0;
    qreal m_contentTransparency = 0.0;
};

} // namespace md3e
''')
open(os.path.join(ROOT,'src/color/ColorPalette.h'),'w').write(''.join(h))

# ---------------- cpp ----------------
c=[]
c.append('#include "ColorPalette.h"\n#include <QQmlEngine>\n\n#include <algorithm>\n\nnamespace md3e {\nnamespace {\n\n')
c.append('const char *const kRoleNames[] = {\n')
for r in order: c.append(f'    "{r}",\n')
c.append('};\n\n')
c.append('const char *const kRoleValuesDark[] = {\n')
for r in order: c.append(f'    "{dark[r]}",\n')
c.append('};\n\n')
c.append('const char *const kRoleValuesLight[] = {\n')
for r in order: c.append(f'    "{light[r]}",\n')
c.append('};\n\n')
c.append('constexpr int kRoleCount = static_cast<int>(sizeof(kRoleNames) / sizeof(kRoleNames[0]));\n\n')
c.append('qreal clamp01(qreal value)\n{\n    return std::clamp(value, 0.0, 1.0);\n}\n\n')
c.append('QVector<QColor> colorsFrom(const char *const *hex)\n{\n    QVector<QColor> result;\n    result.reserve(kRoleCount);\n    for (int i = 0; i < kRoleCount; ++i)\n        result.append(QColor(QString::fromLatin1(hex[i])));\n    return result;\n}\n\n')
c.append('QString camelToSnake(const QString &name)\n{\n    QString snake;\n    for (const QChar ch : name) {\n        if (ch.isUpper()) {\n            if (!snake.isEmpty())\n                snake += QLatin1Char(\'_\');\n            snake += ch.toLower();\n        } else {\n            snake += ch;\n        }\n    }\n    return snake;\n}\n\n')
c.append('} // namespace\n\n')
c.append('ColorPalette::ColorPalette(QObject *parent) : QObject(parent)\n{\n    m_values = defaultDark();\n    m_sourceColor = QColor(QStringLiteral("#669cb1"));\n}\n\n')
c.append('ColorPalette *ColorPalette::instance()\n{\n    static ColorPalette palette(nullptr);\n    return &palette;\n}\n\n')
c.append('ColorPalette *ColorPalette::create(QQmlEngine *, QJSEngine *)\n{\n    QQmlEngine::setObjectOwnership(instance(), QQmlEngine::CppOwnership);\n    return instance();\n}\n\n')
c.append('QStringList ColorPalette::roleNames() const { return roleNamesList(); }\n\n')
c.append('QVector<QColor> const &ColorPalette::defaultDark()\n{\n    static const QVector<QColor> values = colorsFrom(kRoleValuesDark);\n    return values;\n}\n\n')
c.append('QVector<QColor> const &ColorPalette::defaultLight()\n{\n    static const QVector<QColor> values = colorsFrom(kRoleValuesLight);\n    return values;\n}\n\n')
c.append('QColor ColorPalette::sourceColor() const { return m_sourceColor; }\n\n')
c.append('void ColorPalette::setSourceColor(const QColor &color)\n{\n    if (!color.isValid() || m_sourceColor == color)\n        return;\n    m_sourceColor = color;\n    emit sourceColorChanged();\n}\n\n')
c.append('bool ColorPalette::dark() const { return m_dark; }\n\n')
c.append('void ColorPalette::setDark(bool dark)\n{\n    if (m_dark == dark)\n        return;\n    m_dark = dark;\n    emit darkChanged();\n}\n\n')
c.append('qreal ColorPalette::backgroundTransparency() const { return m_backgroundTransparency; }\n\n')
c.append('void ColorPalette::setBackgroundTransparency(qreal value)\n{\n    const qreal clamped = clamp01(value);\n    if (qFuzzyCompare(m_backgroundTransparency + 1.0, clamped + 1.0))\n        return;\n    m_backgroundTransparency = clamped;\n    emit appearanceChanged();\n    emit roleValueChanged();\n}\n\n')
c.append('qreal ColorPalette::contentTransparency() const { return m_contentTransparency; }\n\n')
c.append('void ColorPalette::setContentTransparency(qreal value)\n{\n    const qreal clamped = clamp01(value);\n    if (qFuzzyCompare(m_contentTransparency + 1.0, clamped + 1.0))\n        return;\n    m_contentTransparency = clamped;\n    emit appearanceChanged();\n    emit roleValueChanged();\n}\n\n')
c.append('QObject *ColorPalette::colors() { return this; }\n\n')
c.append('QColor ColorPalette::raw(const char *role) const\n{\n    const QColor ov = overrideFor(role);\n    if (ov.isValid())\n        return ov;\n    for (int i = 0; i < kRoleCount; ++i) {\n        if (qstrcmp(kRoleNames[i], role) == 0)\n            return m_values.at(i);\n    }\n    return {};\n}\n\n')
c.append('QColor ColorPalette::overrideFor(const char *name) const\n{\n    const auto it = m_overrides.constFind(QString::fromLatin1(name));\n    return it == m_overrides.constEnd() ? QColor() : it.value();\n}\n\n')
c.append('void ColorPalette::setOverride(const QString &name, const QColor &color)\n{\n    if (color.isValid())\n        m_overrides.insert(name, color);\n    else\n        m_overrides.remove(name);\n}\n\n')
for i,r in enumerate(order):
    p=prop(r)
    c.append(f'QColor ColorPalette::{p}() const\n{{\n    return m_overrides.contains(QStringLiteral("{r}")) ? m_overrides.value(QStringLiteral("{r}")) : m_values.at({i});\n}}\n\n')
    c.append(f'void ColorPalette::set_{p}(const QColor &color)\n{{\n    if (m_overrides.contains(QStringLiteral("{r}")) && m_overrides.value(QStringLiteral("{r}")) == color)\n        return;\n    if (!m_overrides.contains(QStringLiteral("{r}")) && m_values.at({i}) == color)\n        return;\n    if (!color.isValid())\n        return;\n    m_overrides.insert(QStringLiteral("{r}"), color);\n    emit roleValueChanged();\n    emit roleChanged(QStringLiteral("{r}"));\n}}\n\n')
c.append('QColor ColorPalette::mix(const QColor &first, const QColor &second, qreal amount)\n{\n    const qreal a = amount;\n    return QColor::fromRgbF(static_cast<float>(clamp01(a * first.redF() + (1 - a) * second.redF())),\n                            static_cast<float>(clamp01(a * first.greenF() + (1 - a) * second.greenF())),\n                            static_cast<float>(clamp01(a * first.blueF() + (1 - a) * second.blueF())),\n                            static_cast<float>(clamp01(a * first.alphaF() + (1 - a) * second.alphaF())));\n}\n\n')
c.append('QColor ColorPalette::transparentize(const QColor &color, qreal amount)\n{\n    return QColor::fromRgbF(color.redF(), color.greenF(), color.blueF(), color.alphaF() * (1 - amount));\n}\n\n')
c.append('QColor ColorPalette::applyAlpha(const QColor &color, qreal alpha)\n{\n    return QColor::fromRgbF(color.redF(), color.greenF(), color.blueF(), clamp01(alpha));\n}\n\n')
c.append('QColor ColorPalette::solveOverlayColor(const QColor &base, const QColor &target, qreal opacity)\n{\n    const qreal o = clamp01(opacity);\n    if (o <= 0)\n        return transparentize(target, 1);\n    const qreal inv = 1 - o;\n    return QColor::fromRgbF(static_cast<float>(clamp01((target.redF() - base.redF() * inv) / o)),\n                            static_cast<float>(clamp01((target.greenF() - base.greenF() * inv) / o)),\n                            static_cast<float>(clamp01((target.blueF() - base.blueF() * inv) / o)),\n                            static_cast<float>(o));\n}\n\n')
c.append('#define M3(role) raw(#role)\n\n')
def callify(expr):
    expr = re.sub(r'\b(col[A-Z][A-Za-z0-9_]*)\b', r'\1()', expr)
    expr = re.sub(r'\b(backgroundTransparency|contentTransparency)\b', r'\1()', expr)
    return expr
for d,expr in D.items():
    callify_expr = callify(expr)
    c.append(f'QColor ColorPalette::{d}() const\n{{\n    const QColor ov = overrideFor("{d}");\n    if (ov.isValid())\n        return ov;\n    return {callify_expr};\n}}\n\n')
    c.append(f'void ColorPalette::set_{d}(const QColor &color)\n{{\n    if (!color.isValid() || m_overrides.value(QStringLiteral("{d}")) == color)\n        return;\n    m_overrides.insert(QStringLiteral("{d}"), color);\n    emit roleValueChanged();\n    emit roleChanged(QStringLiteral("{d}"));\n}}\n\n')
c.append('#undef M3\n\n')
c.append('QColor ColorPalette::derived(const char *name) const\n{\n')
c.append('    const QColor ov = overrideFor(name);\n    if (ov.isValid())\n        return ov;\n')
first=True
for d in dnames:
    kw='if' if first else 'else if'
    first=False
    c.append(f'    {kw} (qstrcmp(name, "{d}") == 0)\n        return {d}();\n')
c.append('    return {};\n}\n\n')
c.append('''QString ColorPalette::roleToProperty(const QString &role)
{
    QString name = role.trimmed();
    if (name.isEmpty())
        return {};
    if (name.startsWith(QStringLiteral("m3")) && name.size() > 2
        && (name.at(2).isLower() || name.at(2).isDigit())) {
        return roleNamesList().contains(camelToSnake(name.mid(2))) ? name : QString();
    }
    if (name.startsWith(QStringLiteral("col")) && name.size() > 3 && name.at(3).isUpper())
        name = name.mid(3);
    QString snake = camelToSnake(name);
    snake.remove(QLatin1Char('-'));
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
''')
for d in dnames:
    c.append(f'        list.append(QStringLiteral("{d}"));\n')
c.append('''        return list;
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
    if (m_overrides.contains(snake))
        return m_overrides.value(snake);
    return m_values.at(index);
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
    bool changedAny = false;
    for (auto it = input.begin(); it != input.end(); ++it) {
        const QString key = it.key();
        const QColor value = it.value().canConvert<QColor>() ? it.value().value<QColor>()
                                                             : QColor(it.value().toString());
        if (!value.isValid() || !hasRole(key)) {
            allValid = false;
            continue;
        }
        if (key == QStringLiteral("source_color")) {
            if (m_sourceColor != value) {
                m_sourceColor = value;
                emit sourceColorChanged();
            }
            continue;
        }
        QString canonical = key;
        if (!canonical.startsWith(QStringLiteral("col")))
            canonical = propertyToRole(roleToProperty(canonical));
        if (m_overrides.value(canonical) == value)
            continue;
        m_overrides.insert(canonical, value);
        changedAny = true;
        emit roleChanged(canonical);
    }
    if (changedAny)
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
        result.insert(name, (m_overrides.contains(name) ? m_overrides.value(name) : m_values.at(i))
                                 .name(QColor::HexRgb));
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
''')
open(os.path.join(ROOT,'src/color/ColorPalette.cpp'),'w').write(''.join(c))
print('ok')
