#pragma once

#include "../Style/Defaults.h"
#include "../ModalWideNavigationRailProperties/ModalWideNavigationRailProperties.h"
#include "../WideNavigationRailColors/WideNavigationRailColors.h"

namespace md3e {

class WideNavigationRailDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QVariant containerShape READ containerShape CONSTANT FINAL)
    Q_PROPERTY(QVariantMap modalContainerShape READ modalContainerShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap contentPadding READ contentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(int arrangement READ arrangement CONSTANT FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets CONSTANT FINAL)
    Q_PROPERTY(md3e::ModalWideNavigationRailProperties *modalExpandedNavigationRailProperties READ modalExpandedNavigationRailProperties CONSTANT FINAL)
  public:
    using style::Defaults::Defaults;
    QVariant containerShape() const { return 0; }
    QVariantMap modalContainerShape() const
    {
        const auto radius = Appearance::token("shapes.large");
        return {{"topStart", 0}, {"topEnd", radius}, {"bottomStart", 0}, {"bottomEnd", radius}};
    }
    QVariantMap contentPadding() const { return padding(0, Appearance::token("navigationRail.topSpace").toReal(), 0, 0); }
    int arrangement() const { return Qt::AlignTop; }
    QRectF windowInsets() const { return {}; }
    ModalWideNavigationRailProperties *modalExpandedNavigationRailProperties() { return &m_properties; }
    Q_INVOKABLE WideNavigationRailColors *colors(const QVariantMap &overrides = {}) const
    {
        return style::make<WideNavigationRailColors>(overrides);
    }
  private:
    ModalWideNavigationRailProperties m_properties{this};
};

} // namespace md3e
