#include "ThemeController.h"

#include "ColorPalette.h"
#include <QQmlEngine>

#ifdef MD3E_HAS_MCU
#include "McuFactory.h"
#endif

namespace md3e {
namespace {

// Static engine: returns the built-in Clavis default palette for the requested
// mode. It never invents a dynamic palette, so the theme still works fully
// when MCU is disabled or switched off.
class StaticColorEngine : public ColorEngine {
  public:
    explicit StaticColorEngine(QObject *parent = nullptr) : ColorEngine(parent) {}

    QVariantMap generateRoles(const QColor &, const QString &, bool dark, int, double) const override
    {
        const QVector<QColor> &values = dark ? ColorPalette::defaultDark() : ColorPalette::defaultLight();
        const QStringList &names = ColorPalette::roleNamesList();
        QVariantMap roles;
        for (int i = 0; i < names.size(); ++i)
            roles.insert(names.at(i), values.at(i).name(QColor::HexRgb));
        roles.insert(QStringLiteral("source_color"), QStringLiteral("#669cb1"));
        return roles;
    }
};

} // namespace

ThemeController::ThemeController(QObject *parent) : QObject(parent)
{
    m_seedColor = QColor(QStringLiteral("#669cb1"));
    installDefaultEngine();
    applyPalette();
}

ThemeController::~ThemeController()
{
    if (m_ownsEngine)
        delete m_engine;
}

ThemeController *ThemeController::instance()
{
    static ThemeController theme(nullptr);
    return &theme;
}

ThemeController *ThemeController::create(QQmlEngine *, QJSEngine *)
{
    QQmlEngine::setObjectOwnership(instance(), QQmlEngine::CppOwnership);
    return instance();
}

void ThemeController::installDefaultEngine()
{
#ifdef MD3E_HAS_MCU
    m_engine = createMcuColorEngine(this);
    m_ownsEngine = true;
    m_dynamicColor = true;
#else
    installStaticEngine();
#endif
}

void ThemeController::installStaticEngine()
{
    if (m_engine != nullptr && m_ownsEngine)
        delete m_engine;
    m_engine = new StaticColorEngine(this);
    m_ownsEngine = true;
    m_dynamicColor = false;
}

bool ThemeController::isStaticEngine() const
{
    return m_engine != nullptr && engineName().contains(QStringLiteral("StaticColorEngine"));
}

QString ThemeController::themeMode() const { return m_themeMode; }

void ThemeController::setThemeMode(const QString &mode)
{
    const QString normalized = mode.toLower() == QStringLiteral("light") ? QStringLiteral("light")
                                                                         : QStringLiteral("dark");
    if (m_themeMode == normalized)
        return;
    m_themeMode = normalized;
    emit themeModeChanged();
    applyPalette();
}

bool ThemeController::dark() const { return m_themeMode != QStringLiteral("light"); }

void ThemeController::setDark(bool dark)
{
    setThemeMode(dark ? QStringLiteral("dark") : QStringLiteral("light"));
}

QString ThemeController::themeScheme() const { return m_themeScheme; }

void ThemeController::setThemeScheme(const QString &scheme)
{
    if (!ColorEngine::supportedSchemes().contains(scheme)) {
        setError(QStringLiteral("unknown theme scheme: %1").arg(scheme));
        return;
    }
    if (m_themeScheme == scheme)
        return;
    m_themeScheme = scheme;
    emit themeSchemeChanged();
    applyPalette();
}

QColor ThemeController::seedColor() const { return m_seedColor; }

void ThemeController::setSeedColor(const QColor &color)
{
    if (!color.isValid() || m_seedColor == color)
        return;
    m_seedColor = color;
    emit seedColorChanged();
    applyPalette();
}

int ThemeController::colorSpec() const { return m_colorSpec; }

void ThemeController::setColorSpec(int spec)
{
    if (spec != 2021 && spec != 2025) {
        setError(QStringLiteral("unsupported color spec: %1").arg(spec));
        return;
    }
    if (m_colorSpec == spec)
        return;
    m_colorSpec = spec;
    emit colorSpecChanged();
    applyPalette();
}

qreal ThemeController::contrastLevel() const { return m_contrastLevel; }

void ThemeController::setContrastLevel(qreal level)
{
    const qreal clamped = level < -1.0 ? -1.0 : (level > 1.0 ? 1.0 : level);
    if (qFuzzyCompare(m_contrastLevel + 2.0, clamped + 2.0))
        return;
    m_contrastLevel = clamped;
    emit contrastLevelChanged();
    applyPalette();
}

bool ThemeController::dynamicColor() const { return m_dynamicColor; }

void ThemeController::setDynamicColor(bool enabled)
{
    if (enabled == m_dynamicColor || isStaticEngine())
        return;
    m_dynamicColor = enabled;
    emit dynamicColorChanged();
    applyPalette();
}

bool ThemeController::engineReady() const { return m_engine != nullptr; }

QString ThemeController::engineName() const
{
    return m_engine == nullptr ? QString() : QString::fromLatin1(m_engine->metaObject()->className());
}

QStringList ThemeController::availableEngines() const
{
    QStringList engines;
    engines << QStringLiteral("static");
#ifdef MD3E_HAS_MCU
    engines << QStringLiteral("mcu");
#endif
    return engines;
}

QString ThemeController::errorString() const { return m_error; }

QStringList ThemeController::schemeNames() const { return ColorEngine::supportedSchemes(); }

QVariantMap ThemeController::roleOverrides() const { return m_roleOverrides; }

QColor ThemeController::color(const QString &role) const
{
    return ColorPalette::instance()->color(role);
}

bool ThemeController::setRole(const QString &role, const QColor &color)
{
    if (!color.isValid() || !ColorPalette::instance()->hasRole(role))
        return false;
    const QString canonical = role.trimmed();
    m_roleOverrides.insert(canonical, color.name(QColor::HexRgb));
    emit roleOverridesChanged();
    ColorPalette::instance()->setRole(canonical, color);
    emit colorsChanged();
    return true;
}

bool ThemeController::setRoles(const QVariantMap &roles)
{
    bool ok = false;
    ColorPalette::instance()->applyOverrides(roles, &ok);
    if (!ok)
        return false;
    for (auto it = roles.constBegin(); it != roles.constEnd(); ++it) {
        const QColor value = it.value().canConvert<QColor>() ? it.value().value<QColor>()
                                                             : QColor(it.value().toString());
        if (value.isValid() && ColorPalette::instance()->hasRole(it.key()))
            m_roleOverrides.insert(it.key(), value.name(QColor::HexRgb));
    }
    emit roleOverridesChanged();
    emit colorsChanged();
    return true;
}

void ThemeController::clearRole(const QString &role)
{
    if (m_roleOverrides.remove(role) > 0)
        emit roleOverridesChanged();
    ColorPalette::instance()->clearRole(role);
    emit colorsChanged();
}

void ThemeController::clearRoleOverrides()
{
    if (m_roleOverrides.isEmpty())
        return;
    m_roleOverrides.clear();
    emit roleOverridesChanged();
    ColorPalette::instance()->clearOverrides();
    emit colorsChanged();
}

bool ThemeController::setColorEngine(ColorEngine *engine)
{
    if (engine == nullptr)
        return false;
    if (engine == m_engine)
        return true;
    if (m_ownsEngine)
        delete m_engine;
    m_engine = engine;
    m_ownsEngine = false;
    m_dynamicColor = !isStaticEngine();
    setError(QString());
    emit engineChanged();
    emit dynamicColorChanged();
    applyPalette();
    return true;
}

bool ThemeController::setColorEngineName(const QString &name)
{
    const QString key = name.trimmed().toLower();
    if (key == QStringLiteral("static") || key == QStringLiteral("clavis")) {
        installStaticEngine();
        setError(QString());
        emit engineChanged();
        emit dynamicColorChanged();
        applyPalette();
        return true;
    }
#ifdef MD3E_HAS_MCU
    if (key == QStringLiteral("mcu") || key == QStringLiteral("material-color-utilities")) {
        if (!isStaticEngine() && engineName().contains(QStringLiteral("McuColorEngine"))) {
            setDynamicColor(true);
            return true;
        }
        if (m_ownsEngine)
            delete m_engine;
        m_engine = createMcuColorEngine(this);
        m_ownsEngine = true;
        m_dynamicColor = true;
        setError(QString());
        emit engineChanged();
        emit dynamicColorChanged();
        applyPalette();
        return true;
    }
#endif
    setError(QStringLiteral("unknown color engine: %1").arg(name));
    return false;
}

int ThemeController::effectiveColorSpec() const
{
    return ColorEngine::effectiveSpec(m_themeScheme, m_colorSpec);
}

void ThemeController::setError(const QString &message)
{
    if (m_error == message)
        return;
    m_error = message;
    emit errorStringChanged();
}

void ThemeController::applyPalette()
{
    if (m_applying)
        return;
    if (m_engine == nullptr) {
        setError(QStringLiteral("no color engine is installed"));
        return;
    }
    m_applying = true;

    static StaticColorEngine staticEngine;
    ColorPalette *palette = ColorPalette::instance();
    QVariantMap roles;
    if (m_dynamicColor && !isStaticEngine()) {
        roles = m_engine->generateRoles(m_seedColor, m_themeScheme, dark(), effectiveColorSpec(),
                                        m_contrastLevel);
        const QString engineError = m_engine->errorString();
        if (!engineError.isEmpty())
            setError(engineError);
        else
            setError(QString());
    }
    if (roles.isEmpty()) {
        if (m_dynamicColor && !isStaticEngine())
            setError(QStringLiteral("the color engine produced no roles; using the static palette"));
        roles = staticEngine.generateRoles(m_seedColor, m_themeScheme, dark(), 2021, 0.0);
    }

    palette->setBaseRoles(roles, dark());
    if (m_dynamicColor && roles.contains(QStringLiteral("source_color")))
        palette->setSourceColor(QColor(roles.value(QStringLiteral("source_color")).toString()));
    else
        palette->setSourceColor(m_seedColor);

    if (!m_roleOverrides.isEmpty())
        palette->applyOverrides(m_roleOverrides);

    m_applying = false;
    emit colorsChanged();
}

void ThemeController::refresh()
{
    applyPalette();
}

void ThemeController::reset()
{
    m_themeMode = QStringLiteral("dark");
    m_themeScheme = QStringLiteral("scheme-tonal-spot");
    m_seedColor = QColor(QStringLiteral("#669cb1"));
    m_colorSpec = 2021;
    m_contrastLevel = 0.0;
    m_roleOverrides.clear();
    ColorPalette::instance()->clearOverrides();
    installDefaultEngine();
    setError(QString());
    emit themeModeChanged();
    emit themeSchemeChanged();
    emit seedColorChanged();
    emit colorSpecChanged();
    emit contrastLevelChanged();
    emit roleOverridesChanged();
    emit engineChanged();
    emit dynamicColorChanged();
    applyPalette();
}

QColor ThemeController::primary() const { return color(QStringLiteral("primary")); }
QColor ThemeController::onPrimary() const { return color(QStringLiteral("on_primary")); }
QColor ThemeController::primaryContainer() const { return color(QStringLiteral("primary_container")); }
QColor ThemeController::onPrimaryContainer() const { return color(QStringLiteral("on_primary_container")); }
QColor ThemeController::secondary() const { return color(QStringLiteral("secondary")); }
QColor ThemeController::tertiary() const { return color(QStringLiteral("tertiary")); }
QColor ThemeController::surface() const { return color(QStringLiteral("surface")); }
QColor ThemeController::onSurface() const { return color(QStringLiteral("on_surface")); }
QColor ThemeController::onSurfaceVariant() const { return color(QStringLiteral("on_surface_variant")); }
QColor ThemeController::outline() const { return color(QStringLiteral("outline")); }
QColor ThemeController::error() const { return color(QStringLiteral("error")); }
QColor ThemeController::background() const { return color(QStringLiteral("background")); }
QColor ThemeController::surfaceContainerLowest() const
{
    return color(QStringLiteral("surface_container_lowest"));
}
QColor ThemeController::surfaceContainerLow() const { return color(QStringLiteral("surface_container_low")); }
QColor ThemeController::surfaceContainer() const { return color(QStringLiteral("surface_container")); }
QColor ThemeController::surfaceContainerHigh() const
{
    return color(QStringLiteral("surface_container_high"));
}
QColor ThemeController::surfaceContainerHighest() const
{
    return color(QStringLiteral("surface_container_highest"));
}

} // namespace md3e
