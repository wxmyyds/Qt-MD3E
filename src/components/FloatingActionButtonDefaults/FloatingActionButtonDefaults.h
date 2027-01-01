#pragma once

#include "../FloatingActionButtonElevation/FloatingActionButtonElevation.h"
#include "../Style/Defaults.h"

namespace md3e {

class FloatingActionButtonDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal shape READ shape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal smallShape READ smallShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumShape READ mediumShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeShape READ largeShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extendedFabShape READ extendedFabShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal smallExtendedFabShape READ smallExtendedFabShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumExtendedFabShape READ mediumExtendedFabShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeExtendedFabShape READ largeExtendedFabShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumIconSize READ mediumIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeIconSize READ largeIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static FloatingActionButtonDefaults *instance();
    qreal shape() const { return Appearance::token("fab.sizes.fab.radius").toReal(); }
    qreal smallShape() const { return Appearance::token("fab.sizes.small.radius").toReal(); }
    qreal mediumShape() const { return Appearance::token("fab.sizes.medium.radius").toReal(); }
    qreal largeShape() const { return Appearance::token("fab.sizes.large.radius").toReal(); }
    qreal extendedFabShape() const { return Appearance::token("fab.extendedSizes.baseline.radius").toReal(); }
    qreal smallExtendedFabShape() const { return Appearance::token("fab.extendedSizes.small.radius").toReal(); }
    qreal mediumExtendedFabShape() const { return Appearance::token("fab.extendedSizes.medium.radius").toReal(); }
    qreal largeExtendedFabShape() const { return Appearance::token("fab.extendedSizes.large.radius").toReal(); }
    qreal mediumIconSize() const { return Appearance::token("fab.sizes.medium.icon").toReal(); }
    qreal largeIconSize() const { return Appearance::token("fab.sizes.large.icon").toReal(); }
    QColor containerColor() const { return ThemeController::instance()->colors()->primaryContainer(); }
    Q_INVOKABLE QColor contentColorFor(const QColor &background) const;
    Q_INVOKABLE FloatingActionButtonElevation *elevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE FloatingActionButtonElevation *loweredElevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE FloatingActionButtonElevation *bottomAppBarFabElevation(const QVariantMap &overrides = {}) const;
};

} // namespace md3e
