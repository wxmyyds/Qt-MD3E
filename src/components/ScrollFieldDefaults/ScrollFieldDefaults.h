#pragma once

#include "../ScrollFieldColors/ScrollFieldColors.h"
#include "../Style/Defaults.h"

namespace md3e {

class ScrollFieldDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal scrollFieldHeight READ scrollFieldHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal shape READ shape NOTIFY tokensChanged FINAL)
  public:
    using style::Defaults::Defaults;
    qreal scrollFieldHeight() const { return Appearance::token("scrollField.containerHeight").toReal(); }
    qreal shape() const { return Appearance::token("scrollField.radius").toReal(); }
    Q_INVOKABLE ScrollFieldColors *colors(const QVariantMap &overrides = {}) const
    {
        return style::make<ScrollFieldColors>(overrides);
    }
};

} // namespace md3e
