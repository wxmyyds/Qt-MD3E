#pragma once

#include "../TopAppBarDefaults/AppBarScrollBehavior.h"

namespace md3e {

class BarItem : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS

  public:
    explicit BarItem(QQuickItem *parent = nullptr);
    ~BarItem() override;
    bool mirrored() const { return m_rtl; }
    AppBarScrollBehavior *behavior() const { return m_behavior; }

  signals:
    void scrollBehaviorChanged();
    void pointerPressed();

  protected:
    void setBehavior(AppBarScrollBehavior *value);
    void setDragAxis(bool horizontal, bool negativeEdge);
    virtual void layout() = 0;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &old) override;
    void updatePolish() override;
    bool childMouseEventFilter(QQuickItem *child, QEvent *event) override;
    void mousePressEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;
    void touchEvent(QTouchEvent *event) override;
    void touchUngrabEvent() override;

  protected slots:
    void relayout();

  private slots:
    void updateMirroring();

  private:
    void detachBehavior();
    void press(const QPointF &point);
    bool move(const QPointF &point, int touchId = -1);
    bool release(bool settle);
    bool handleTouch(QTouchEvent *event);
    button::Reference<AppBarScrollBehavior> m_behavior;
    QPointF m_press;
    qreal m_start = 0;
    bool m_horizontal = false;
    bool m_negativeEdge = true;
    bool m_tracking = false;
    bool m_dragging = false;
    bool m_rtl = false;
    bool m_busy = false;
};

} // namespace md3e
