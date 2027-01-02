#pragma once

#include "../TooltipBox/MessageItems.h"
#include <QElapsedTimer>

namespace md3e::message {

// Vertical layout. Only item intrinsic widths travel towards the menu; the
// assigned width travels in the other direction, so a wrapped label can shrink.
class Column final : public QQuickItem {
    Q_OBJECT
  public:
    explicit Column(QQuickItem *parent);
    ~Column() override;
    void arrange(qreal width, qreal spacing = 0, bool rail = false);
  signals:
    void invalidated();
  private:
    void unwatch();
    void watch();
    QList<QPointer<QQuickItem>> m_children;
};

class ScrollThumb;
class Viewport final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT)
    Q_PROPERTY(qreal contentY READ contentY WRITE setContentY NOTIFY contentYChanged)
    Q_PROPERTY(qreal contentHeight READ contentHeight NOTIFY extentChanged)
    Q_PROPERTY(bool interactive READ interactive NOTIFY extentChanged)
    Q_PROPERTY(bool moving READ moving NOTIFY movingChanged)
  public:
    explicit Viewport(QQuickItem *parent, bool menu);
    QQuickItem *contentItem() const { return m_content; }
    qreal contentHeight() const { return m_content->height(); }
    qreal contentY() const { return -m_content->y(); }
    qreal range() const { return qMax<qreal>(0, contentHeight() - height()); }
    bool interactive() const { return range() > 0; }
    bool moving() const { return m_moving; }
    void setExtent(QSizeF size, qreal contentHeight, bool rtl);
    void setContentY(qreal value);
    void cancel();
  signals:
    void contentYChanged();
    void extentChanged();
    void movingChanged();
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
    void updateThumb();
    bool drag(QPointerEvent *event);
    void setMoving(bool moving);
    QQuickItem *const m_content;
    ScrollThumb *const m_thumb;
    QVariantAnimation m_flick;
    QElapsedTimer m_timer;
    qreal m_start = 0, m_last = 0, m_velocity = 0;
    bool m_dragging = false;
    bool m_moving = false;
    bool m_rtl = false;
};
} // namespace md3e::message
