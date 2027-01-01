#pragma once

#include <QElapsedTimer>
#include <QQuickItem>
#include <QVariantAnimation>

namespace md3e {

class TabScrollState final : public QObject {
    Q_OBJECT
    Q_PROPERTY(qreal value READ value WRITE setValue NOTIFY valueChanged)
    Q_PROPERTY(qreal maxValue READ maximum NOTIFY maximumChanged)
    Q_PROPERTY(bool isScrollInProgress READ moving NOTIFY movingChanged)
  public:
    using QObject::QObject;
    qreal value() const { return m_value; }
    qreal maximum() const { return m_maximum; }
    bool moving() const { return m_moving; }
    void setValue(qreal value);
    void update(qreal maximum, bool moving);
  signals:
    void valueChanged();
    void maximumChanged();
    void movingChanged();
  private:
    qreal m_value = 0, m_maximum = 0;
    bool m_moving = false;
};

class TabViewport final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(qreal contentX READ offset NOTIFY changed)
    Q_PROPERTY(qreal contentWidth READ extent NOTIFY changed)
    Q_PROPERTY(bool moving READ moving NOTIFY changed)
  public:
    explicit TabViewport(QQuickItem *parent);
    QQuickItem *content() const { return m_content; }
    qreal extent() const { return m_content->width(); }
    qreal range() const { return qMax(0., extent() - width()); }
    qreal offset() const { return -m_content->x(); }
    bool moving() const { return m_dragging || m_motion.state() == QAbstractAnimation::Running; }
    void resize(QSizeF view, qreal extent);
    void stop();
    void scroll(qreal x, bool animate);
  signals:
    void changed();
  protected:
    bool childMouseEventFilter(QQuickItem *child, QEvent *event) override;
    void mousePressEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;
    void touchEvent(QTouchEvent *event) override;
    void touchUngrabEvent() override;
    void wheelEvent(QWheelEvent *event) override;
  private:
    void setOffset(qreal value);
    bool drag(QPointerEvent *event);
    QQuickItem *const m_content;
    QVariantAnimation m_motion;
    QElapsedTimer m_timer;
    QPointF m_start;
    qreal m_last = 0, m_velocity = 0;
    bool m_dragging = false;
};

} // namespace md3e
