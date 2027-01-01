#pragma once

#include <QPointer>
#include <QQmlComponent>
#include <QQuickItem>

namespace md3e {

class ComponentSlot;

class BadgedBox : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlComponent *badge READ badge WRITE setBadge NOTIFY badgeChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content DESIGNABLE false FINAL)

  public:
    explicit BadgedBox(QQuickItem *parent = nullptr);
    QQmlComponent *badge() const { return m_badge; }
    void setBadge(QQmlComponent *badge);
    QQmlListProperty<QObject> content();

  signals:
    void badgeChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private slots:
    void layout();

  private:
    void measure();
    QQuickItem *const m_anchor;
    ComponentSlot *const m_badgeHost;
    QPointer<QQmlComponent> m_badge;
};

} // namespace md3e
