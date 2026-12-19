#include "ColorEngine.h"
#include "ColorRoles_p.h"

namespace md3e {
namespace {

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

} // namespace

ColorEngine::ColorEngine(QObject *parent) : QObject(parent) {}

ColorEngine::~ColorEngine() = default;

QString ColorEngine::errorString() const
{
    return {};
}

QStringList ColorEngine::roleNames()
{
    QStringList names;
    for (const auto &role : palette::roles)
        names.append(QString::fromLatin1(role.key));
    return names;
}

QString ColorEngine::roleToProperty(const QString &role)
{
    for (const auto &entry : palette::roles) {
        if (role == QLatin1String(entry.key))
            return QString::fromLatin1(entry.name);
    }
    return {};
}

QString ColorEngine::propertyToRole(const QString &property)
{
    for (const auto &entry : palette::roles) {
        if (property == QLatin1String(entry.name))
            return QString::fromLatin1(entry.key);
    }
    return {};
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
