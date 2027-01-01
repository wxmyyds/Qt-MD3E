#pragma once

#include "../Badge/ComponentSlot.h"
#include <QVariantAnimation>

namespace md3e {

class SheetScroll final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(qreal contentX READ contentX CONSTANT)
    Q_PROPERTY(qreal contentY READ contentY WRITE moveTo NOTIFY contentYChanged)
    Q_PROPERTY(qreal contentHeight READ contentHeight NOTIFY contentHeightChanged)
    Q_PROPERTY(qreal bodyHeight READ contentHeight NOTIFY contentHeightChanged)
  public:
    explicit SheetScroll(QQuickItem *parent);
    qreal contentX() const { return 0; }
    qreal contentY() const { return -m_body->y(); }
    qreal contentHeight() const;
    void configure(QQmlComponent *content, QColor ink, qreal width, qreal padding);
    void moveTo(qreal y);
    void reveal(QQuickItem *item);
    bool containsItem(QQuickItem *item) const;
    void cancelFlick();
    void flick(qreal velocity);
  signals:
    void contentYChanged();
    void contentHeightChanged();
  private:
    ComponentSlot *const m_body;
    QVariantAnimation m_inertia;
};

} // namespace md3e
