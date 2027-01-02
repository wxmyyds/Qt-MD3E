#pragma once

#include "../Button/ButtonReference.h"

#include "InkSurface.h"
#include "CardColors.h"
#include "CardElevation.h"
#include <QQmlListProperty>

namespace md3e {

class CardColumn;

class CardBase : public InkSurface {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(CardColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(CardElevation *elevation READ elevation WRITE setElevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(QColor _resolvedContentColor READ resolvedContentColor NOTIFY resolvedColorsChanged FINAL)
    Q_PROPERTY(QColor _resolvedContainerColor READ resolvedContainerColor NOTIFY resolvedColorsChanged FINAL)

  public:
    QQmlListProperty<QObject> content();
    QVariant shape() const { return m_shape.get(); }
    void setShape(const QVariant &value);
    CardColors *colors() const { return m_colors; }
    void setColors(CardColors *value);
    CardElevation *elevation() const { return m_elevation; }
    void setElevation(CardElevation *value);
    QColor resolvedContentColor() const { return m_contentColor; }
    QColor resolvedContainerColor() const { return m_containerColor; }

  signals:
    void shapeChanged();
    void colorsChanged();
    void elevationChanged();
    void resolvedColorsChanged();
    void borderChanged();

  protected:
    enum Variant { Filled, Elevated, Outlined };
    CardBase(Variant variant, QQuickItem *parent);
    void classBegin() override;
    void updateVisuals() override;
    QVariant border() const { return m_border.get(); }
    void setBorder(const QVariant &value);

  private:
    CardColors *createColors() const;
    const Variant m_variant;
    CardColumn *const m_column;
    button::Reference<CardColors> m_colors;
    button::Reference<CardElevation> m_elevation;
    button::Spec m_shape, m_border;
    QMetaObject::Connection m_shapeDestroyed, m_borderDestroyed;
    QColor m_contentColor, m_containerColor;
    bool m_explicitShape = false;
    bool m_explicitBorder = false;
};

} // namespace md3e
