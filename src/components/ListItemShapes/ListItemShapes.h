#pragma once

#include "../Button/ButtonReference.h"
#include "../Style/StyleValues.h"

namespace md3e {

class ListItemShapes : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QVariant selectedShape READ selectedShape WRITE setSelectedShape NOTIFY selectedShapeChanged FINAL)
    Q_PROPERTY(QVariant pressedShape READ pressedShape WRITE setPressedShape NOTIFY pressedShapeChanged FINAL)
    Q_PROPERTY(QVariant focusedShape READ focusedShape WRITE setFocusedShape NOTIFY focusedShapeChanged FINAL)
    Q_PROPERTY(QVariant hoveredShape READ hoveredShape WRITE setHoveredShape NOTIFY hoveredShapeChanged FINAL)
    Q_PROPERTY(QVariant draggedShape READ draggedShape WRITE setDraggedShape NOTIFY draggedShapeChanged FINAL)

  public:
    explicit ListItemShapes(QObject *parent = nullptr);
    QVariant shape() const { return m_shape.get(); }
    void setShape(QVariant value);
    QVariant selectedShape() const { return m_selectedShape.get(); }
    void setSelectedShape(QVariant value);
    QVariant pressedShape() const { return m_pressedShape.get(); }
    void setPressedShape(QVariant value);
    QVariant focusedShape() const { return m_focusedShape.get(); }
    void setFocusedShape(QVariant value);
    QVariant hoveredShape() const { return m_hoveredShape.get(); }
    void setHoveredShape(QVariant value);
    QVariant draggedShape() const { return m_draggedShape.get(); }
    void setDraggedShape(QVariant value);
    Q_INVOKABLE QVariant resolve(bool interactive, bool enabled, bool selected, bool hovered, bool focused, bool pressed, bool dragged) const;
    Q_INVOKABLE ListItemShapes *copy(const QVariantMap &overrides = {}) const;

  signals:
    void shapeChanged();
    void selectedShapeChanged();
    void pressedShapeChanged();
    void focusedShapeChanged();
    void hoveredShapeChanged();
    void draggedShapeChanged();

  private:
    void refresh();
    button::SpecValue m_shape;
    button::SpecValue m_selectedShape;
    button::SpecValue m_pressedShape;
    button::SpecValue m_focusedShape;
    button::SpecValue m_hoveredShape;
    button::SpecValue m_draggedShape;
};

} // namespace md3e
