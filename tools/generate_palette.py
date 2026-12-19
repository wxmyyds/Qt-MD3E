#!/usr/bin/env python3
"""Generate the ColorPalette properties and the private Material role table."""

import json
from pathlib import Path
import re

COLOR = Path(__file__).resolve().parents[1] / "src" / "color"
ROLES = []
for accent in ("primary", "secondary", "tertiary"):
    ROLES.extend((accent, f"on_{accent}", f"{accent}_container", f"on_{accent}_container",
                  f"{accent}_fixed", f"{accent}_fixed_dim", f"on_{accent}_fixed", f"on_{accent}_fixed_variant"))
ROLES.extend((
    "error", "on_error", "error_container", "on_error_container",
    "surface", "on_surface", "on_surface_variant", "surface_dim", "surface_bright",
    "surface_container_lowest", "surface_container_low", "surface_container",
    "surface_container_high", "surface_container_highest",
    "outline", "outline_variant", "inverse_surface", "inverse_on_surface", "inverse_primary",
    "shadow", "scrim", "surface_tint",
))


def load(mode):
    path = COLOR / "data" / f"default-palette-{mode}.json"
    data = json.loads(path.read_text())
    roles = data["roles"]
    if data["dark"] != (mode == "dark") or set(roles) != set(ROLES):
        raise SystemExit(f"{path}: invalid mode or role set: {set(roles) ^ set(ROLES)}")
    for value in [data["seed"], *roles.values()]:
        if not re.fullmatch(r"#[0-9a-fA-F]{6}", value):
            raise SystemExit(f"{path}: invalid color {value}")
    return data["seed"], roles


def main():
    seed, dark = load("dark")
    light_seed, light = load("light")
    if seed != light_seed:
        raise SystemExit("dark and light palettes use different seeds")

    properties, accessors, rows = [], [], []
    for index, key in enumerate(ROLES):
        first, *parts = key.split("_")
        name = first + "".join(part.capitalize() for part in parts)
        setter = "set" + name[0].upper() + name[1:]
        properties.append(f"    Q_PROPERTY(QColor {name} READ {name} WRITE {setter} NOTIFY roleValueChanged)")
        accessors.append(f"    QColor {name}() const {{ return valueAt({index}); }}\n"
                         f'    void {setter}(const QColor &value) {{ setRole(QStringLiteral("{name}"), value); }}')
        rows.append(f'    {{"{key}", "{name}", "{dark[key]}", "{light[key]}"}},')

    (COLOR / "ColorRoles_p.h").write_text('''#pragma once

namespace md3e::palette {

inline constexpr char seed[] = "''' + seed + '''";

struct Role {
    const char *key;
    const char *name;
    const char *dark;
    const char *light;
};

inline constexpr Role roles[] = {
''' + "\n".join(rows) + '''
};

}
''')
    (COLOR / "ColorPalette.h").write_text('''#pragma once

#include <QColor>
#include <QHash>
#include <QObject>
#include <QPointer>
#include <QStringList>
#include <QVariantMap>
#include <QVector>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

namespace md3e {

class ColorPalette : public QObject {
    Q_OBJECT
    QML_SINGLETON
    QML_NAMED_ELEMENT(ColorScheme)

    Q_PROPERTY(QStringList roleNames READ roleNames CONSTANT)
    Q_PROPERTY(QColor sourceColor READ sourceColor NOTIFY sourceColorChanged)
    Q_PROPERTY(bool dark READ dark NOTIFY darkChanged)
''' + "\n".join(properties) + '''

  public:
    explicit ColorPalette(QObject *parent);
    static ColorPalette *instance();
    static ColorPalette *create(QQmlEngine *engine, QJSEngine *jsEngine);

    QStringList roleNames() const;
    QColor sourceColor() const { return m_sourceColor; }
    bool dark() const { return m_dark; }
''' + "\n".join(accessors) + '''

    Q_INVOKABLE QColor color(const QString &role) const;
    Q_INVOKABLE bool hasRole(const QString &role) const;
    Q_INVOKABLE QColor defaultColor(const QString &role, bool dark) const;
    Q_INVOKABLE bool setRole(const QString &role, const QColor &color);
    Q_INVOKABLE void clearRole(const QString &role);
    Q_INVOKABLE void clearOverrides();
    Q_INVOKABLE bool applyOverrides(const QVariantMap &roles, bool *ok = nullptr);
    Q_INVOKABLE QVariantMap roleOverrides() const;
    Q_INVOKABLE QVariantMap roles() const;
    Q_INVOKABLE bool resetToDefaults(bool dark);
    bool setBaseRoles(const QVariantMap &roles, bool dark, bool resetOverrides = false,
                      QObject *owner = nullptr);
    static QVariantMap defaultRoles(bool dark, const QColor &seed);
    static QStringList roleNamesList();
    Q_INVOKABLE static QColor mix(const QColor &first, const QColor &second, qreal amount = 0.5);
    Q_INVOKABLE static QColor applyAlpha(const QColor &color, qreal alpha);

  signals:
    void roleValueChanged();
    void overridesChanged();
    void roleChanged(const QString &role);
    void sourceColorChanged();
    void darkChanged();

  private:
    friend class ThemeController;
    struct BaseChanges {
        bool mode;
        bool source;
        bool overrides;
    };
    bool commitBase(const QVariantMap &roles, bool dark, bool resetOverrides, QObject *owner,
                    BaseChanges &changes);
    void publishBase(const BaseChanges &changes);
    QColor valueAt(int index) const;
    QPointer<QObject> m_baseOwner;
    QVector<QColor> m_values;
    QHash<QString, QColor> m_overrides;
    QColor m_sourceColor;
    bool m_dark = true;
};

}
''')


if __name__ == "__main__":
    main()
