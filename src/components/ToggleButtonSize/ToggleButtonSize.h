#pragma once

#include "../Style/Defaults.h"

namespace md3e {

class ToggleButtonSize : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal extraSmall READ extraSmall NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal small READ small NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal medium READ medium NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal large READ large NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLarge READ extraLarge NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static ToggleButtonSize *instance()
    {
        static ToggleButtonSize defaults;
        return &defaults;
    }
    qreal extraSmall() const { return Appearance::token("button.sizes.extraSmall.height").toReal(); }
    qreal small() const { return Appearance::token("button.sizes.small.height").toReal(); }
    qreal medium() const { return Appearance::token("button.sizes.medium.height").toReal(); }
    qreal large() const { return Appearance::token("button.sizes.large.height").toReal(); }
    qreal extraLarge() const { return Appearance::token("button.sizes.extraLarge.height").toReal(); }
};

} // namespace md3e
