#include "ThemeController.h"

#include "ColorPalette.h"
#include <QFontDatabase>
#include <QFontInfo>
#include <QQmlEngine>
#include <QScopedValueRollback>

#ifdef MD3E_HAS_MCU
#include "McuFactory.h"
#endif

namespace md3e {
namespace {

// Static engine backed by the compiled-in default palette. It never invents a
// dynamic palette, so the theme keeps working when MCU is disabled or off.
class StaticColorEngine : public ColorEngine {
  public:
    explicit StaticColorEngine(QObject *parent = nullptr) : ColorEngine(parent) {}

    QVariantMap generateRoles(const QColor &seed, const QString &, bool dark, int, double) const override
    {
        return ColorPalette::defaultRoles(dark, seed);
    }
};

} // namespace

ThemeController::ThemeController(QObject *parent) : QObject(parent)
{
    auto *palette = ColorPalette::instance();
    connect(palette, &ColorPalette::overridesChanged, this, &ThemeController::roleOverridesChanged);
    connect(palette, &ColorPalette::roleValueChanged, this, &ThemeController::colorsChanged);
    m_staticEngine = new StaticColorEngine(this);
#ifdef MD3E_HAS_MCU
    m_defaultEngine = createMcuColorEngine(this);
#else
    m_defaultEngine = m_staticEngine;
#endif
    Settings initial;
    initial.engine = m_defaultEngine;
    initial.dynamicColor = m_defaultEngine != m_staticEngine;
    applyPalette(initial);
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

QString ThemeController::systemFixedFontFamily() const
{
    return QFontInfo(QFontDatabase::systemFont(QFontDatabase::FixedFont)).family();
}

QString ThemeController::themeMode() const { return m_settings.themeMode; }

void ThemeController::setThemeMode(const QString &mode)
{
    const QString normalized = mode.toLower() == QStringLiteral("light") ? QStringLiteral("light")
                                                                         : QStringLiteral("dark");
    if (m_settings.themeMode == normalized)
        return;
    auto next = m_settings;
    next.themeMode = normalized;
    applyPalette(next);
}

bool ThemeController::dark() const { return m_settings.themeMode != QStringLiteral("light"); }

void ThemeController::setDark(bool dark)
{
    setThemeMode(dark ? QStringLiteral("dark") : QStringLiteral("light"));
}

QString ThemeController::themeScheme() const { return m_settings.themeScheme; }

void ThemeController::setThemeScheme(const QString &scheme)
{
    if (!ColorEngine::supportedSchemes().contains(scheme)) {
        setError(QStringLiteral("unknown theme scheme: %1").arg(scheme));
        return;
    }
    if (m_settings.themeScheme == scheme)
        return;
    auto next = m_settings;
    next.themeScheme = scheme;
    applyPalette(next);
}

QColor ThemeController::seedColor() const { return m_settings.seedColor; }

void ThemeController::setSeedColor(const QColor &color)
{
    if (!color.isValid() || m_settings.seedColor == color)
        return;
    auto next = m_settings;
    next.seedColor = color;
    applyPalette(next);
}

int ThemeController::colorSpec() const { return m_settings.colorSpec; }

void ThemeController::setColorSpec(int spec)
{
    if (spec != 2021 && spec != 2025) {
        setError(QStringLiteral("unsupported color spec: %1").arg(spec));
        return;
    }
    if (m_settings.colorSpec == spec)
        return;
    auto next = m_settings;
    next.colorSpec = spec;
    applyPalette(next);
}

qreal ThemeController::contrastLevel() const { return m_settings.contrastLevel; }

void ThemeController::setContrastLevel(qreal level)
{
    const qreal clamped = level < -1.0 ? -1.0 : (level > 1.0 ? 1.0 : level);
    if (qFuzzyCompare(m_settings.contrastLevel + 2.0, clamped + 2.0))
        return;
    auto next = m_settings;
    next.contrastLevel = clamped;
    applyPalette(next);
}

bool ThemeController::dynamicColor() const { return m_settings.dynamicColor; }

void ThemeController::setDynamicColor(bool enabled)
{
    if (enabled == m_settings.dynamicColor || !engineReady() || m_settings.engine == m_staticEngine)
        return;
    auto next = m_settings;
    next.dynamicColor = enabled;
    applyPalette(next);
}

bool ThemeController::engineReady() const { return !m_settings.engine.isNull(); }

QString ThemeController::engineName() const
{
    if (m_settings.engine == m_staticEngine)
        return QStringLiteral("static");
    return engineReady() ? QString::fromLatin1(m_settings.engine->metaObject()->className()) : QString();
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

QVariantMap ThemeController::roleOverrides() const
{
    return ColorPalette::instance()->roleOverrides();
}

QColor ThemeController::color(const QString &role) const
{
    return ColorPalette::instance()->color(role);
}

bool ThemeController::setRole(const QString &role, const QColor &color)
{
    return ColorPalette::instance()->setRole(role, color);
}

bool ThemeController::setRoles(const QVariantMap &roles)
{
    return ColorPalette::instance()->applyOverrides(roles);
}

void ThemeController::clearRole(const QString &role)
{
    ColorPalette::instance()->clearRole(role);
}

void ThemeController::clearRoleOverrides()
{
    ColorPalette::instance()->clearOverrides();
}

bool ThemeController::setColorEngine(ColorEngine *engine)
{
    auto next = m_settings;
    next.engine = engine;
    next.dynamicColor = engine != m_staticEngine;
    return applyPalette(next);
}

bool ThemeController::setColorEngineName(const QString &name)
{
    const QString key = name.trimmed().toLower();
    if (key == QStringLiteral("static"))
        return setColorEngine(m_staticEngine);
#ifdef MD3E_HAS_MCU
    if (key == QStringLiteral("mcu") || key == QStringLiteral("material-color-utilities"))
        return setColorEngine(m_defaultEngine);
#endif
    setError(QStringLiteral("unknown color engine: %1").arg(name));
    return false;
}

int ThemeController::effectiveColorSpec() const
{
    return ColorEngine::effectiveSpec(themeScheme(), colorSpec());
}

void ThemeController::setError(const QString &message)
{
    if (m_error == message)
        return;
    m_error = message;
    emit errorStringChanged();
}

bool ThemeController::applyPalette(Settings next, bool resetOverrides)
{
    if (m_applying)
        return false;
    QScopedValueRollback<bool> applying(m_applying, true);
    if (!next.engine) {
        setError(QStringLiteral("no color engine is installed"));
        return false;
    }
    ColorEngine *generator = next.dynamicColor ? next.engine.data() : m_staticEngine;
    const bool darkMode = next.themeMode == QStringLiteral("dark");
    const int spec = ColorEngine::effectiveSpec(next.themeScheme, next.colorSpec);
    const auto roles = generator->generateRoles(next.seedColor, next.themeScheme, darkMode, spec,
                                                next.contrastLevel);
    const QString error = generator->errorString();
    if (!error.isEmpty()) {
        setError(error);
        return false;
    }

    const Settings previous = m_settings;
    m_settings = next;
    auto *palette = ColorPalette::instance();
    if (!palette->setBaseRoles(roles, darkMode, resetOverrides, this)) {
        m_settings = previous;
        setError(QStringLiteral("color engine returned an incomplete or invalid palette"));
        return false;
    }
    setError(QString());
    if (previous.engine != next.engine) {
        disconnect(m_engineDestroyed);
        if (next.engine != m_staticEngine && next.engine != m_defaultEngine) {
            m_engineDestroyed = connect(next.engine.data(), &QObject::destroyed, this, [this] {
                const bool wasDynamic = m_settings.dynamicColor;
                m_settings.dynamicColor = false;
                setError(QStringLiteral("the installed color engine was destroyed"));
                emit engineChanged();
                if (wasDynamic)
                    emit dynamicColorChanged();
            });
        }
        emit engineChanged();
    }
    if (previous.dynamicColor != next.dynamicColor)
        emit dynamicColorChanged();
    if (previous.themeMode != next.themeMode)
        emit themeModeChanged();
    if (previous.themeScheme != next.themeScheme)
        emit themeSchemeChanged();
    if (previous.seedColor != next.seedColor)
        emit seedColorChanged();
    if (previous.colorSpec != next.colorSpec)
        emit colorSpecChanged();
    if (previous.contrastLevel != next.contrastLevel)
        emit contrastLevelChanged();
    return true;
}

void ThemeController::refresh()
{
    applyPalette(m_settings);
}

void ThemeController::reset()
{
    Settings defaults;
    defaults.engine = m_defaultEngine;
    defaults.dynamicColor = m_defaultEngine != m_staticEngine;
    applyPalette(defaults, true);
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
