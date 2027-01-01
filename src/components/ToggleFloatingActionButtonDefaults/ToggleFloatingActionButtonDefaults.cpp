#include "ToggleFloatingActionButtonDefaults.h"

#include "Appearance.h"
#include "ThemeController.h"

#include <QJSEngine>

namespace md3e {

// A factory result is a native function. Only the QML boundary needs a
// callable wrapper; binding its receiver also keeps this exact instance alive.
class FabInterpolation final : public QObject {
    Q_OBJECT
  public:
    explicit FabInterpolation(ToggleFloatingActionButtonDefaults::Interpolator f) : m_function(std::move(f)) {}
    Q_INVOKABLE QVariant at(qreal progress) const { return m_function(progress); }

  private:
    const ToggleFloatingActionButtonDefaults::Interpolator m_function;
};

ToggleFloatingActionButtonDefaults *ToggleFloatingActionButtonDefaults::instance()
{
    static ToggleFloatingActionButtonDefaults defaults;
    return &defaults;
}

QVariant ToggleFloatingActionButtonDefaults::callable(const QObject *host, Interpolator function)
{
    auto *engine = qjsEngine(host);
    if (!engine)
        return QVariant::fromValue(std::move(function));
    auto *interpolation = new FabInterpolation(std::move(function));
    QJSEngine::setObjectOwnership(interpolation, QJSEngine::JavaScriptOwnership);
    const auto object = engine->newQObject(interpolation);
    const auto method = object.property(QStringLiteral("at"));
    return QVariant::fromValue(method.property(QStringLiteral("bind")).callWithInstance(method, {object}));
}

QVariant ToggleFloatingActionButtonDefaults::containerColor(const QVariant &initialColor, const QVariant &finalColor) const
{
    return callable(this, [a = initialColor.value<QColor>(), b = finalColor.value<QColor>()](qreal p) {
        const auto *colors = ThemeController::instance()->colors();
        return ColorPalette::mix(b.isValid() ? b : colors->primary(), a.isValid() ? a : colors->primaryContainer(), p);
    });
}

QVariant ToggleFloatingActionButtonDefaults::iconColor(const QVariant &initialColor, const QVariant &finalColor) const
{
    return callable(this, [a = initialColor.value<QColor>(), b = finalColor.value<QColor>()](qreal p) {
        const auto *colors = ThemeController::instance()->colors();
        return ColorPalette::mix(b.isValid() ? b : colors->onPrimary(), a.isValid() ? a : colors->onPrimaryContainer(), p);
    });
}

QVariant ToggleFloatingActionButtonDefaults::dimension(const char *initialPath, const char *finalPath,
                                                       const QVariant &from, const QVariant &to, qreal factor) const
{
    return callable(this, [=](qreal p) {
        const qreal a = from.isValid() ? from.toReal() : Appearance::token(initialPath).toReal();
        const qreal b = to.isValid() ? to.toReal() : Appearance::token(finalPath).toReal() * factor;
        return a + (b - a) * p;
    });
}

QVariant ToggleFloatingActionButtonDefaults::containerSize(const QVariant &initialSize, const QVariant &finalSize) const
{
    return dimension("fab.sizes.fab.height", "fabMenu.closeSize", initialSize, finalSize);
}

QVariant ToggleFloatingActionButtonDefaults::containerSizeMedium() const
{
    return dimension("fab.sizes.medium.height", "fabMenu.closeSize");
}

QVariant ToggleFloatingActionButtonDefaults::containerSizeLarge() const
{
    return dimension("fab.sizes.large.height", "fabMenu.closeSize");
}

QVariant ToggleFloatingActionButtonDefaults::containerCornerRadius(const QVariant &initialRadius, const QVariant &finalRadius) const
{
    return dimension("fab.sizes.fab.radius", "fabMenu.closeSize", initialRadius, finalRadius, 0.5);
}

QVariant ToggleFloatingActionButtonDefaults::containerCornerRadiusMedium() const
{
    return dimension("fab.sizes.medium.radius", "fabMenu.closeSize", {}, {}, 0.5);
}

QVariant ToggleFloatingActionButtonDefaults::containerCornerRadiusLarge() const
{
    return dimension("fab.sizes.large.radius", "fabMenu.closeSize", {}, {}, 0.5);
}

QVariant ToggleFloatingActionButtonDefaults::iconSize(const QVariant &initialSize, const QVariant &finalSize) const
{
    return dimension("fab.sizes.fab.icon", "fabMenu.closeIcon", initialSize, finalSize);
}

QVariant ToggleFloatingActionButtonDefaults::iconSizeMedium() const
{
    return dimension("fab.sizes.medium.icon", "fabMenu.closeIcon");
}

QVariant ToggleFloatingActionButtonDefaults::iconSizeLarge() const
{
    return dimension("fab.sizes.large.icon", "fabMenu.closeIcon");
}

} // namespace md3e

#include "ToggleFloatingActionButtonDefaults.moc"
