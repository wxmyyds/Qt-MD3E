#pragma once

#include "../Button/ButtonReference.h"
#include "../Style/StyleValues.h"

namespace md3e {

class MenuItemShapes : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL REQUIRED)
    Q_PROPERTY(QVariant selectedShape READ selectedShape WRITE setSelectedShape NOTIFY selectedShapeChanged FINAL REQUIRED)

  public:
    explicit MenuItemShapes(QObject *parent = nullptr);
    QVariant shape() const { return m_shape.get(); }
    void setShape(QVariant value);
    QVariant selectedShape() const { return m_selectedShape.get(); }
    void setSelectedShape(QVariant value);
    Q_INVOKABLE MenuItemShapes *copy(const QVariantMap &overrides = {}) const;

  signals:
    void shapeChanged();
    void selectedShapeChanged();

  private:
    button::SpecValue m_shape;
    button::SpecValue m_selectedShape;
};

} // namespace md3e
