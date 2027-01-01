#pragma once

#include "../SplitButtonShapes/SplitButtonShapes.h"
#include "../Style/Defaults.h"

namespace md3e {

class SplitButtonDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal spacing READ spacing NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal leadingIconSize READ leadingIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal trailingIconSize READ trailingIconSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraSmallContainerHeight READ extraSmallContainerHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal smallContainerHeight READ smallContainerHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal mediumContainerHeight READ mediumContainerHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal largeContainerHeight READ largeContainerHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal extraLargeContainerHeight READ extraLargeContainerHeight NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static SplitButtonDefaults *instance();
    qreal spacing() const { return Appearance::token("splitButton.spacing").toReal(); }
    qreal leadingIconSize() const { return Appearance::token("button.sizes.small.icon").toReal(); }
    qreal trailingIconSize() const { return Appearance::token("splitButton.sizes.small.arrow").toReal(); }
    qreal extraSmallContainerHeight() const { return Appearance::token("button.sizes.extraSmall.height").toReal(); }
    static qreal smallContainerHeight() { return Appearance::token("button.sizes.small.height").toReal(); }
    qreal mediumContainerHeight() const { return Appearance::token("button.sizes.medium.height").toReal(); }
    qreal largeContainerHeight() const { return Appearance::token("button.sizes.large.height").toReal(); }
    qreal extraLargeContainerHeight() const { return Appearance::token("button.sizes.extraLarge.height").toReal(); }

    Q_INVOKABLE SplitButtonShapes *shapes(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE SplitButtonShapes *leadingButtonShapesFor(qreal height = smallContainerHeight()) const;
    Q_INVOKABLE SplitButtonShapes *trailingButtonShapesFor(qreal height = smallContainerHeight()) const;
    Q_INVOKABLE QVariantMap leadingButtonContentPaddingFor(qreal height = smallContainerHeight()) const;
    Q_INVOKABLE QVariantMap trailingButtonContentPaddingFor(qreal height = smallContainerHeight()) const;
    Q_INVOKABLE qreal leadingButtonIconSizeFor(qreal height = smallContainerHeight()) const;
    Q_INVOKABLE qreal trailingButtonIconSizeFor(qreal height = smallContainerHeight()) const;
    Q_INVOKABLE qreal trailingButtonWidthFor(qreal height = smallContainerHeight()) const;

  private:
    static QVariantMap splitSize(qreal height);
    static SplitButtonShapes *segmentShapes(qreal height, bool trailing);
};

} // namespace md3e
