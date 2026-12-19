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
