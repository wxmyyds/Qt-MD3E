#pragma once

#include "../Button/ButtonReference.h"
#include "../Style/StyleValues.h"

namespace md3e {

class MenuGroupShapes : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL REQUIRED)
    Q_PROPERTY(QVariant inactiveShape READ inactiveShape WRITE setInactiveShape NOTIFY inactiveShapeChanged FINAL REQUIRED)

  public:
    explicit MenuGroupShapes(QObject *parent = nullptr);
    QVariant shape() const { return m_shape.get(); }
    void setShape(QVariant value);
    QVariant inactiveShape() const { return m_inactiveShape.get(); }
    void setInactiveShape(QVariant value);
    Q_INVOKABLE MenuGroupShapes *copy(const QVariantMap &overrides = {}) const;

  signals:
    void shapeChanged();
    void inactiveShapeChanged();

  private:
    button::SpecValue m_shape;
    button::SpecValue m_inactiveShape;
};

} // namespace md3e
