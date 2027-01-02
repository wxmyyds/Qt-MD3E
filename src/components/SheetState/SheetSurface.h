#pragma once

#include "../Button/ButtonDrawing.h"

#include <QElapsedTimer>
#include <QQuickPaintedItem>

namespace md3e {

class SheetHost;
class SheetScroll;
class SurfaceShadow;

class SheetSurface final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged)
    Q_PROPERTY(qreal topLeftRadius READ topLeftRadius NOTIFY cornersChanged)
    Q_PROPERTY(qreal topRightRadius READ topRightRadius NOTIFY cornersChanged)
    Q_PROPERTY(qreal bottomRightRadius READ bottomRightRadius NOTIFY cornersChanged)
    Q_PROPERTY(qreal bottomLeftRadius READ bottomLeftRadius NOTIFY cornersChanged)
    Q_PROPERTY(qreal extent READ extent NOTIFY extentChanged)
  public:
    explicit SheetSurface(SheetHost *owner);
    void setScroll(SheetScroll *scroll) { m_scroll = scroll; }
    void updateSurface(qreal extent, const button::Corners &corners);
    QColor color() const { return m_color; }
    qreal topLeftRadius() const { return m_corners[0]; }
    qreal topRightRadius() const { return m_corners[1]; }
    qreal bottomRightRadius() const { return m_corners[2]; }
    qreal bottomLeftRadius() const { return m_corners[3]; }
    qreal extent() const { return m_extent; }
    void paint(QPainter *painter) override;
    void focusFirst(Qt::FocusReason reason);
    void cancel();
  signals:
    void colorChanged();
    void cornersChanged();
    void extentChanged();
  protected:
    void wheelEvent(QWheelEvent *event) override;
    void mousePressEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;
    void touchEvent(QTouchEvent *event) override;
    void touchUngrabEvent() override;
    bool childMouseEventFilter(QQuickItem *item, QEvent *event) override;
  private:
    void press(const QPointF &scene);
    bool move(const QPointF &scene, qreal velocity);
    void release();
    SheetHost *const m_owner;
    SheetScroll *m_scroll = nullptr;
    SurfaceShadow *m_shadow = nullptr;
    button::Corners m_corners{};
    QColor m_color;
    qreal m_extent = 0;
    QPointF m_start, m_last;
    qreal m_origin = 0, m_initialY = 0, m_velocity = 0;
    QElapsedTimer m_elapsed;
    bool m_pressed = false, m_active = false, m_sheetDrag = false, m_fromHandle = false;
};

} // namespace md3e
