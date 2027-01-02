#pragma once

#include "../Button/ButtonReference.h"
#include "../Style/StyleValues.h"

namespace md3e {

class ChipShapes : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QVariant selectedShape READ selectedShape WRITE setSelectedShape NOTIFY selectedShapeChanged FINAL)
    Q_PROPERTY(QVariant pressedShape READ pressedShape WRITE setPressedShape NOTIFY pressedShapeChanged FINAL)

  public:
    explicit ChipShapes(QObject *parent = nullptr);
    QVariant shape() const { return m_shape.get(); }
    void setShape(QVariant value);
    QVariant selectedShape() const { return m_selectedShape.get(); }
    void setSelectedShape(QVariant value);
    QVariant pressedShape() const { return m_pressedShape.get(); }
    void setPressedShape(QVariant value);
    Q_INVOKABLE QVariant resolve(bool selected, bool pressed) const;
    Q_INVOKABLE ChipShapes *copy(const QVariantMap &overrides = {}) const;

  signals:
    void shapeChanged();
    void selectedShapeChanged();
    void pressedShapeChanged();

  private:
    void refresh();
    button::SpecValue m_shape;
    button::SpecValue m_selectedShape;
    button::SpecValue m_pressedShape;
};

} // namespace md3e
