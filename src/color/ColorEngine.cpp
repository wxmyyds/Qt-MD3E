#include "ColorEngine.h"

namespace md3e {
namespace {

const QStringList &roleNameList()
{
    static const QStringList names = {
        QStringLiteral("background"),
        QStringLiteral("on_background"),
        QStringLiteral("surface"),
        QStringLiteral("on_surface"),
        QStringLiteral("surface_variant"),
        QStringLiteral("on_surface_variant"),
        QStringLiteral("surface_dim"),
        QStringLiteral("surface_bright"),
        QStringLiteral("surface_container_lowest"),
        QStringLiteral("surface_container_low"),
        QStringLiteral("surface_container"),
        QStringLiteral("surface_container_high"),
        QStringLiteral("surface_container_highest"),
        QStringLiteral("surface_tint"),
        QStringLiteral("inverse_surface"),
        QStringLiteral("inverse_on_surface"),
        QStringLiteral("inverse_primary"),
        QStringLiteral("outline"),
        QStringLiteral("outline_variant"),
        QStringLiteral("scrim"),
        QStringLiteral("shadow"),
        QStringLiteral("primary"),
        QStringLiteral("on_primary"),
        QStringLiteral("primary_container"),
        QStringLiteral("on_primary_container"),
        QStringLiteral("primary_fixed"),
        QStringLiteral("primary_fixed_dim"),
        QStringLiteral("on_primary_fixed"),
        QStringLiteral("on_primary_fixed_variant"),
        QStringLiteral("secondary"),
        QStringLiteral("on_secondary"),
        QStringLiteral("secondary_container"),
        QStringLiteral("on_secondary_container"),
        QStringLiteral("secondary_fixed"),
        QStringLiteral("secondary_fixed_dim"),
        QStringLiteral("on_secondary_fixed"),
        QStringLiteral("on_secondary_fixed_variant"),
        QStringLiteral("tertiary"),
        QStringLiteral("on_tertiary"),
        QStringLiteral("tertiary_container"),
        QStringLiteral("on_tertiary_container"),
        QStringLiteral("tertiary_fixed"),
        QStringLiteral("tertiary_fixed_dim"),
        QStringLiteral("on_tertiary_fixed"),
        QStringLiteral("on_tertiary_fixed_variant"),
        QStringLiteral("error"),
        QStringLiteral("on_error"),
        QStringLiteral("error_container"),
        QStringLiteral("on_error_container"),
        QStringLiteral("source_color"),
    };
    return names;
}

const QStringList &schemeList()
{
    static const QStringList schemes = {
        QStringLiteral("scheme-tonal-spot"), QStringLiteral("scheme-neutral"),
        QStringLiteral("scheme-vibrant"),    QStringLiteral("scheme-expressive"),
        QStringLiteral("scheme-rainbow"),    QStringLiteral("scheme-fruit-salad"),
        QStringLiteral("scheme-monochrome"), QStringLiteral("scheme-fidelity"),
        QStringLiteral("scheme-content"),
    };
    return schemes;
}

const QStringList &spec2025Schemes()
{
    static const QStringList schemes = {
        QStringLiteral("scheme-tonal-spot"),
        QStringLiteral("scheme-neutral"),
        QStringLiteral("scheme-vibrant"),
        QStringLiteral("scheme-expressive"),
    };
    return schemes;
}

QString snakeToM3(const QString &role)
{
    const QStringList parts = role.split(QLatin1Char('_'));
    QString result = QStringLiteral("m3") + parts.first();
    for (int i = 1; i < parts.size(); ++i)
        result += parts.at(i).left(1).toUpper() + parts.at(i).mid(1);
    return result;
}

QString camelToSnake(const QString &name)
{
    QString snake;
    for (const QChar ch : name) {
        if (ch.isUpper()) {
            if (!snake.isEmpty())
                snake += QLatin1Char('_');
            snake += ch.toLower();
        } else {
            snake += ch;
        }
    }
    return snake;
}

} // namespace

ColorEngine::ColorEngine(QObject *parent) : QObject(parent) {}

ColorEngine::~ColorEngine() = default;

QString ColorEngine::errorString() const
{
    return {};
}

QStringList ColorEngine::roleNames()
{
    return roleNameList();
}

QString ColorEngine::roleToProperty(const QString &role)
{
    QString name = role.trimmed();
    if (name.isEmpty())
        return {};

    // Accept colXxx names from MD3E.Theme.colors and map them back to the raw
    // M3 role where a direct counterpart exists.
    if (name.startsWith(QStringLiteral("m3")) && name.size() > 2
        && (name.at(2).isLower() || name.at(2).isDigit())) {
        if (roleNameList().contains(camelToSnake(name.mid(2))))
            return name;
        return {};
    }
    if (name.startsWith(QStringLiteral("col")) && name.size() > 3 && name.at(3).isUpper())
        name = name.mid(3);

    QString snake = camelToSnake(name);
    snake.remove(QLatin1Char('-'));
    if (snake == QStringLiteral("background") || snake == QStringLiteral("on_background"))
        return {};
    if (!roleNameList().contains(snake))
        return {};
    return snakeToM3(snake);
}

QString ColorEngine::propertyToRole(const QString &property)
{
    if (!property.startsWith(QStringLiteral("m3")) || property.size() <= 2)
        return {};
    return camelToSnake(property.mid(2));
}

QStringList ColorEngine::supportedSchemes()
{
    return schemeList();
}

QString ColorEngine::normalizeScheme(const QString &scheme)
{
    QString name = scheme.trimmed().toLower();
    if (name.isEmpty())
        return {};
    if (!name.startsWith(QStringLiteral("scheme-")))
        name.prepend(QStringLiteral("scheme-"));
    return schemeList().contains(name) ? name : QString();
}

bool ColorEngine::schemeSupportsSpec(const QString &scheme, int spec)
{
    return spec != 2025 || spec2025Schemes().contains(normalizeScheme(scheme));
}

int ColorEngine::effectiveSpec(const QString &scheme, int spec)
{
    return schemeSupportsSpec(scheme, spec) ? (spec == 2025 ? 2025 : 2021) : 2021;
}

} // namespace md3e
