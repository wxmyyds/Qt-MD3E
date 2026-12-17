#pragma once

#include <QColor>
#include <QObject>
#include <QString>
#include <QStringList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

namespace md3e {

// Unified colour engine interface. Any palette source (static Clavis palette,
// the optional Material Color Utilities module, or an application-provided
// implementation) is consumed through this class by MD3E.Theme.
class ColorEngine : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("ColorEngine is an abstract interface; subclass it in C++ or use StaticColorEngine")

  public:
    explicit ColorEngine(QObject *parent = nullptr);
    ~ColorEngine() override;

    // Returns the Material 3 role map (snake_case role -> #rrggbb) including
    // the "source_color" entry. Implementations must not look at any global
    // theme state.
    Q_INVOKABLE virtual QVariantMap generateRoles(const QColor &seed, const QString &scheme, bool dark,
                                                  int spec, double contrast) const = 0;

    Q_INVOKABLE virtual QString errorString() const;

    // The 49 M3 roles plus source_color, in their canonical snake_case form.
    static QStringList roleNames();

    // Maps a role name (snake_case, m3Property or ColProperty form) to the
    // m3<role> property name used by MD3E.Theme.m3colors. Returns an empty
    // string when the role is unknown.
    static QString roleToProperty(const QString &role);

    static QString propertyToRole(const QString &property);

    static QStringList supportedSchemes();

    // Accepts both "tonal-spot" and "scheme-tonal-spot" spellings and returns
    // the canonical "scheme-*" name, or an empty string when unknown.
    static QString normalizeScheme(const QString &scheme);

    // MD3 spec 2021 supports every scheme; spec 2025 is limited to the four
    // expressive schemes, matching Clavis/InstallerX behaviour.
    static bool schemeSupportsSpec(const QString &scheme, int spec);

    static int effectiveSpec(const QString &scheme, int spec);
};

} // namespace md3e
