#include "ColorEngine.h"
#include "ColorPalette.h"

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
    QStringList names = ColorPalette::roleNamesList();
    names.append(QStringLiteral("source_color"));
    return names;
}

QString ColorEngine::roleToProperty(const QString &role)
{
    return ColorPalette::roleToProperty(role);
}

QString ColorEngine::propertyToRole(const QString &property)
{
    return ColorPalette::propertyToRole(property);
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
