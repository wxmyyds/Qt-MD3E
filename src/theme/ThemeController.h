#pragma once

#include <QColor>
#include <QObject>
#include <QPointer>
#include <QString>
#include <QStringList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

#include "ColorEngine.h"

class QQmlEngine;
class QJSEngine;

namespace md3e {

// ThemeController backs the MD3E.Theme QML singleton. It owns the theme state
// (Light/Dark mode, seed colour, dynamic scheme, colour spec, contrast level)
// and delegates palette generation to a ColorEngine. The live colours are
// published through MD3E.Color's ColorScheme, which every component reads.
class ThemeController : public QObject {
    Q_OBJECT
    QML_SINGLETON
    QML_NAMED_ELEMENT(ThemeController)

    Q_PROPERTY(QString systemFixedFontFamily READ systemFixedFontFamily CONSTANT)
    Q_PROPERTY(QString themeMode READ themeMode WRITE setThemeMode NOTIFY themeModeChanged)
    Q_PROPERTY(bool dark READ dark WRITE setDark NOTIFY themeModeChanged)
    Q_PROPERTY(QString themeScheme READ themeScheme WRITE setThemeScheme NOTIFY themeSchemeChanged)
    Q_PROPERTY(QColor seedColor READ seedColor WRITE setSeedColor NOTIFY seedColorChanged)
    Q_PROPERTY(int colorSpec READ colorSpec WRITE setColorSpec NOTIFY colorSpecChanged)
    Q_PROPERTY(qreal contrastLevel READ contrastLevel WRITE setContrastLevel NOTIFY contrastLevelChanged)
    Q_PROPERTY(bool dynamicColor READ dynamicColor WRITE setDynamicColor NOTIFY dynamicColorChanged)
    Q_PROPERTY(bool engineReady READ engineReady NOTIFY engineChanged)
    Q_PROPERTY(QString engineName READ engineName NOTIFY engineChanged)
    Q_PROPERTY(QStringList availableEngines READ availableEngines CONSTANT)
    Q_PROPERTY(QString errorString READ errorString NOTIFY errorStringChanged)
    Q_PROPERTY(QStringList schemeNames READ schemeNames CONSTANT)
    Q_PROPERTY(QVariantMap roleOverrides READ roleOverrides NOTIFY roleOverridesChanged)
    Q_PROPERTY(QColor primary READ primary NOTIFY colorsChanged)
    Q_PROPERTY(QColor onPrimary READ onPrimary NOTIFY colorsChanged)
    Q_PROPERTY(QColor primaryContainer READ primaryContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor onPrimaryContainer READ onPrimaryContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor secondary READ secondary NOTIFY colorsChanged)
    Q_PROPERTY(QColor tertiary READ tertiary NOTIFY colorsChanged)
    Q_PROPERTY(QColor surface READ surface NOTIFY colorsChanged)
    Q_PROPERTY(QColor onSurface READ onSurface NOTIFY colorsChanged)
    Q_PROPERTY(QColor onSurfaceVariant READ onSurfaceVariant NOTIFY colorsChanged)
    Q_PROPERTY(QColor outline READ outline NOTIFY colorsChanged)
    Q_PROPERTY(QColor error READ error NOTIFY colorsChanged)
    Q_PROPERTY(QColor background READ background NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceContainerLowest READ surfaceContainerLowest NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceContainerLow READ surfaceContainerLow NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceContainer READ surfaceContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceContainerHigh READ surfaceContainerHigh NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceContainerHighest READ surfaceContainerHighest NOTIFY colorsChanged)

  public:
    explicit ThemeController(QObject *parent);
    static ThemeController *instance();
    static ThemeController *create(QQmlEngine *engine, QJSEngine *jsEngine);

    QString systemFixedFontFamily() const;
    QString themeMode() const;
    void setThemeMode(const QString &mode);
    bool dark() const;
    void setDark(bool dark);

    QString themeScheme() const;
    void setThemeScheme(const QString &scheme);

    QColor seedColor() const;
    void setSeedColor(const QColor &color);

    int colorSpec() const;
    void setColorSpec(int spec);

    qreal contrastLevel() const;
    void setContrastLevel(qreal level);

    bool dynamicColor() const;
    void setDynamicColor(bool enabled);

    bool engineReady() const;
    QString engineName() const;
    QStringList availableEngines() const;
    QString errorString() const;
    QStringList schemeNames() const;

    QVariantMap roleOverrides() const;
    Q_INVOKABLE bool setRole(const QString &role, const QColor &color);
    Q_INVOKABLE bool setRoles(const QVariantMap &roles);
    Q_INVOKABLE void clearRole(const QString &role);
    Q_INVOKABLE void clearRoleOverrides();
    Q_INVOKABLE QColor color(const QString &role) const;

    Q_INVOKABLE bool setColorEngine(ColorEngine *engine);
    Q_INVOKABLE bool setColorEngineName(const QString &name);
    Q_INVOKABLE void refresh();
    Q_INVOKABLE void reset();

    Q_INVOKABLE int effectiveColorSpec() const;

    QColor primary() const;
    QColor onPrimary() const;
    QColor primaryContainer() const;
    QColor onPrimaryContainer() const;
    QColor secondary() const;
    QColor tertiary() const;
    QColor surface() const;
    QColor onSurface() const;
    QColor onSurfaceVariant() const;
    QColor outline() const;
    QColor error() const;
    QColor background() const;
    QColor surfaceContainerLowest() const;
    QColor surfaceContainerLow() const;
    QColor surfaceContainer() const;
    QColor surfaceContainerHigh() const;
    QColor surfaceContainerHighest() const;

  signals:
    void themeModeChanged();
    void themeSchemeChanged();
    void seedColorChanged();
    void colorSpecChanged();
    void contrastLevelChanged();
    void dynamicColorChanged();
    void engineChanged();
    void errorStringChanged();
    void roleOverridesChanged();
    void colorsChanged();

  private:
    struct Settings {
        QPointer<ColorEngine> engine;
        QString themeMode = QStringLiteral("dark");
        QString themeScheme = QStringLiteral("scheme-tonal-spot");
        QColor seedColor = QColor(QStringLiteral("#669cb1"));
        int colorSpec = 2021;
        qreal contrastLevel = 0.0;
        bool dynamicColor = false;
    };

    bool applyPalette(Settings next, bool resetOverrides = false);
    void setError(const QString &message);

    ColorEngine *m_staticEngine;
    ColorEngine *m_defaultEngine;
    QMetaObject::Connection m_engineDestroyed;
    Settings m_settings;
    QString m_error;
    bool m_applying = false;
};

} // namespace md3e
