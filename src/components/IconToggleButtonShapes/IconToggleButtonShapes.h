#pragma once

#include "../Button/ButtonReference.h"
#include "../Style/StyleValues.h"

namespace md3e {

class IconToggleButtonShapes : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QVariant pressedShape READ pressedShape WRITE setPressedShape NOTIFY pressedShapeChanged FINAL)
    Q_PROPERTY(QVariant checkedShape READ checkedShape WRITE setCheckedShape NOTIFY checkedShapeChanged FINAL)

  public:
    explicit IconToggleButtonShapes(QObject *parent = nullptr);
    QVariant shape() const { return m_shape.get(); }
    void setShape(QVariant value);
    QVariant pressedShape() const { return m_pressedShape.get(); }
    void setPressedShape(QVariant value);
    QVariant checkedShape() const { return m_checkedShape.get(); }
    void setCheckedShape(QVariant value);
    Q_INVOKABLE IconToggleButtonShapes *copy(const QVariantMap &overrides = {}) const;

  signals:
    void shapeChanged();
    void pressedShapeChanged();
    void checkedShapeChanged();

  private:
    void refresh();
    button::SpecValue m_shape;
    button::SpecValue m_pressedShape;
    button::SpecValue m_checkedShape;
};

} // namespace md3e
