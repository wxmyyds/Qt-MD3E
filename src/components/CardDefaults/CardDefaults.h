#pragma once

#include "../CardColors/CardColors.h"
#include "../CardElevation/CardElevation.h"
#include "../Style/Defaults.h"

namespace md3e {

class CardDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal shape READ shape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal elevatedShape READ elevatedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal outlinedShape READ outlinedShape NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static CardDefaults *instance()
    {
        static CardDefaults defaults;
        return &defaults;
    }
    qreal shape() const { return Appearance::token("card.radius").toReal(); }
    qreal elevatedShape() const { return Appearance::token("card.radius").toReal(); }
    qreal outlinedShape() const { return Appearance::token("card.radius").toReal(); }
    Q_INVOKABLE CardColors * cardColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE CardElevation * cardElevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE CardColors * elevatedCardColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE CardElevation * elevatedCardElevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE CardColors * outlinedCardColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE CardElevation * outlinedCardElevation(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE QVariantMap outlinedCardBorder(bool enabled = true) const;
};

} // namespace md3e
