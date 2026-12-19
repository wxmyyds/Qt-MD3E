#include "ThemeController.h"

#include "ColorPalette.h"
#include <QFontDatabase>
#include <QFontInfo>
#include <QQmlEngine>
#include <QScopedValueRollback>

#include <cmath>
#include <utility>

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

ThemeController::ThemeController()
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
}

ThemeController *ThemeController::instance()
{
    static ThemeController theme;
    if (!theme.m_initialized) {
        theme.m_initialized = true;
        Settings initial;
        initial.engine = theme.m_defaultEngine;
        initial.dynamicColor = initial.engine != theme.m_staticEngine;
        theme.applyPalette(initial);
    }
    return &theme;
}

ThemeController *ThemeController::create(QQmlEngine *engine, QJSEngine *)
{
    engine->singletonInstance<ColorPalette *>("MD3E.Color", "ColorScheme");
    auto *theme = instance();
    QQmlEngine::setObjectOwnership(theme, QQmlEngine::CppOwnership);
    return theme;
}

ColorPalette *ThemeController::colors() const { return ColorPalette::instance(); }

QString ThemeController::systemFixedFontFamily() const
{
    return QFontInfo(QFontDatabase::systemFont(QFontDatabase::FixedFont)).family();
}

QString ThemeController::themeMode() const { return m_settings.themeMode; }

void ThemeController::setThemeMode(const QString &mode)
{
    const QString normalized = mode.toLower();
    if (normalized != QStringLiteral("light") && normalized != QStringLiteral("dark")) {
        setError(QStringLiteral("unknown theme mode: %1").arg(mode));
        return;
    }
    auto next = requestedSettings();
    if (next.themeMode == normalized)
        return;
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
    auto next = requestedSettings();
    if (next.themeScheme == scheme)
        return;
    next.themeScheme = scheme;
    applyPalette(next);
}

QColor ThemeController::seedColor() const { return m_settings.seedColor; }

void ThemeController::setSeedColor(const QColor &color)
{
    if (!color.isValid()) {
        setError(QStringLiteral("invalid seed color"));
        return;
    }
    auto next = requestedSettings();
    if (next.seedColor == color)
        return;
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
    auto next = requestedSettings();
    if (next.colorSpec == spec)
        return;
    next.colorSpec = spec;
    applyPalette(next);
}

qreal ThemeController::contrastLevel() const { return m_settings.contrastLevel; }

void ThemeController::setContrastLevel(qreal level)
{
    if (!std::isfinite(level)) {
        setError(QStringLiteral("contrast level must be finite"));
        return;
    }
    const qreal clamped = level < -1.0 ? -1.0 : (level > 1.0 ? 1.0 : level);
    auto next = requestedSettings();
    if (qFuzzyCompare(next.contrastLevel + 2.0, clamped + 2.0))
        return;
    next.contrastLevel = clamped;
    applyPalette(next);
}

bool ThemeController::dynamicColor() const { return m_settings.dynamicColor; }

void ThemeController::setDynamicColor(bool enabled)
{
    auto next = requestedSettings();
    if (enabled == next.dynamicColor || !next.engine || next.engine == m_staticEngine)
        return;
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
    auto next = requestedSettings();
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
    return m_settings.effectiveSpec;
}

void ThemeController::setError(const QString &message)
{
    if (m_error == message)
        return;
    m_error = message;
    emit errorStringChanged();
}

ThemeController::Settings ThemeController::requestedSettings() const
{
    return m_pending.isEmpty() ? m_settings : m_pending.constLast().settings;
}

bool ThemeController::applyPalette(Settings next, bool resetOverrides)
{
    if (m_generating) {
        setError(QStringLiteral("cannot change theme during palette generation"));
        return false;
    }
    if (!next.engine) {
        setError(QStringLiteral("no color engine is installed"));
        return false;
    }
    const bool darkMode = next.themeMode == QStringLiteral("dark");
    next.effectiveSpec = next.dynamicColor
        ? ColorEngine::effectiveSpec(next.themeScheme, next.colorSpec) : 2021;
    QVariantMap roles;
    QString error;
    {
        QScopedValueRollback<bool> generating(m_generating, true);
        ColorEngine *generator = next.dynamicColor ? next.engine.data() : m_staticEngine;
        roles = generator->generateRoles(next.seedColor, next.themeScheme, darkMode,
                                         next.effectiveSpec, next.contrastLevel);
        if (next.engine)
            error = generator->errorString();
    }
    if (!next.engine || !error.isEmpty()) {
        setError(next.engine ? error : QStringLiteral("color engine destroyed during generation"));
        return false;
    }

    ColorPalette::Base base;
    if (!colors()->prepareBase(roles, this, base)) {
        setError(QStringLiteral("color engine returned an incomplete or invalid palette"));
        return false;
    }
    m_pending.enqueue(Publication{next, std::move(base), resetOverrides});
    if (m_publishing)
        return true;
    QScopedValueRollback<bool> publishing(m_publishing, true);
    while (!m_pending.isEmpty())
        publish(m_pending.dequeue());
    return true;
}

void ThemeController::publish(Publication update)
{
    const auto &next = update.settings;
    if (!next.engine) {
        setError(QStringLiteral("color engine destroyed before publication"));
        return;
    }
    const Settings previous = m_settings;
    const bool engineSwitched = previous.engine != next.engine;
    const bool clearedError = !m_error.isEmpty();
    m_settings = next;
    m_error.clear();
    if (engineSwitched) {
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
    }

    colors()->publishBase(std::move(update.base), dark(), update.resetOverrides, this);
    if (clearedError)
        emit errorStringChanged();
    if (engineSwitched)
        emit engineChanged();
    if (previous.dynamicColor != next.dynamicColor)
        emit dynamicColorChanged();
    if (previous.themeMode != next.themeMode) {
        emit themeModeChanged();
        emit darkChanged();
    }
    if (previous.effectiveSpec != next.effectiveSpec)
        emit effectiveColorSpecChanged();
    if (previous.themeScheme != next.themeScheme)
        emit themeSchemeChanged();
    if (previous.seedColor != next.seedColor)
        emit seedColorChanged();
    if (previous.colorSpec != next.colorSpec)
        emit colorSpecChanged();
    if (previous.contrastLevel != next.contrastLevel)
        emit contrastLevelChanged();
    if (update.resetOverrides)
        emit themeReset();
}

void ThemeController::refresh()
{
    applyPalette(requestedSettings());
}

void ThemeController::reset()
{
    Settings defaults;
    defaults.engine = m_defaultEngine;
    defaults.dynamicColor = m_defaultEngine != m_staticEngine;
    applyPalette(defaults, true);
}

} // namespace md3e
