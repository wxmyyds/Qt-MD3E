#pragma once

#include <QQuickPaintedItem>
#include <QtQml/qqmlregistration.h>
#include <optional>

namespace md3e {

class BottomSheetDragHandle : public QQuickPaintedItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(qreal radius READ radius WRITE setRadius NOTIFY radiusChanged FINAL)
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)

  public:
    explicit BottomSheetDragHandle(QQuickItem *parent = nullptr);
    qreal shape() const { return m_shape.value_or(height() / 2); }
    qreal radius() const { return m_radius.value_or(shape()); }
    QColor color() const { return m_color; }
    void setShape(qreal shape);
    void setRadius(qreal radius);
    void setColor(const QColor &color);
    void paint(QPainter *painter) override;

  signals:
    void shapeChanged();
    void radiusChanged();
    void colorChanged();

  protected:
    void componentComplete() override;

  private:
    void refresh();
    std::optional<qreal> m_shape, m_radius;
    QColor m_color;
    bool m_explicitColor = false;
};

} // namespace md3e
