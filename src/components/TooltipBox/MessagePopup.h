#pragma once

#include "MessageItems.h"
#include <QQuickWindow>

namespace md3e::message {

// Window overlay using public Quick API. The logical owner keeps ownership
// while the visual parent is the window root, outside clipping ancestors.
class Popup : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(bool opened READ opened NOTIFY openedChanged)
    Q_PROPERTY(bool modal READ modal NOTIFY policyChanged)
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT)
    Q_PROPERTY(bool placedBelow READ placedBelow NOTIFY placedBelowChanged)
    Q_PROPERTY(qreal zoom READ zoom NOTIFY zoomChanged)
  public:
    explicit Popup(QQuickItem *owner, const QString &name);
    ~Popup() override;
    void show(bool focus, bool modal);
    void hide();
    void setPolicy(bool focus, bool modal);
    bool opened() const { return m_opened; }
    void setOpened(bool value);
    bool modal() const { return m_modal; }
    bool focusable() const { return m_focusable; }
    QQuickItem *contentItem() const { return m_content; }
    Surface *scrim() const { return m_scrim; }
    bool placedBelow() const { return m_below; }
    void setBelow(bool below);
    void setZoom(qreal value, QPointF origin);
    qreal zoom() const { return m_zoom; }
    void trackAnchor();
    bool hovered() const { return m_hovered; }
    QQuickItem *owner() const { return m_owner; }
  signals:
    void openedChanged();
    void reposition();
    void outsidePress(QPointF scenePosition);
    void backPress();
    void hoveredChanged();
    void placedBelowChanged();
    void policyChanged();
    void zoomChanged();
    void keyPressed(QKeyEvent *event);
  protected:
    bool eventFilter(QObject *watched, QEvent *event) override;
    void hoverEnterEvent(QHoverEvent *event) override;
    void hoverLeaveEvent(QHoverEvent *event) override;
    void mousePressEvent(QMouseEvent *event) override;
    void geometryChange(const QRectF &now, const QRectF &old) override;
  private:
    bool inside(QPointF scenePosition) const;
    void focusNext(bool forward);
    QQuickItem *const m_owner;
    QQuickItem *const m_content;
    Surface *const m_scrim;
    QPointer<QQuickWindow> m_window;
    QPointer<QQuickItem> m_previous;
    QList<QMetaObject::Connection> m_tracking;
    Qt::FocusReason m_reason = Qt::OtherFocusReason;
    bool m_opened = false;
    bool m_focusable = false;
    bool m_modal = false;
    bool m_hovered = false;
    bool m_below = false;
    qreal m_zoom = 1;
};
} // namespace md3e::message
