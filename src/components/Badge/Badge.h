#pragma once

#include "../Style/TextStyle.h"

#include <QColor>
#include <QHash>
#include <QPointer>
#include <QQmlComponent>
#include <QQuickItem>

namespace md3e {

class BarSurface;
class ComponentSlot;

class Badge : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "contentData")
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QQmlComponent *content READ content WRITE setContent NOTIFY contentChanged FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> contentData READ contentData DESIGNABLE false FINAL)
    Q_PROPERTY(bool _hasSlot READ hasSlot NOTIFY hasSlotChanged FINAL)

  public:
    explicit Badge(QQuickItem *parent = nullptr);
    QColor containerColor() const { return m_container; }
    void setContainerColor(const QColor &color);
    QColor contentColor() const { return m_ink; }
    void setContentColor(const QColor &color);
    QQmlComponent *content() const { return m_content; }
    void setContent(QQmlComponent *content);
    QQmlListProperty<QObject> contentData();
    bool hasSlot() const { return m_hasSlot; }

  signals:
    void containerColorChanged();
    void contentColorChanged();
    void contentChanged();
    void hasSlotChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private:
    void refresh();
    void measure();
    void layout();
    void styleChildren();
    BarSurface *const m_surface;
    ComponentSlot *const m_slot;
    QQuickItem *const m_inner;
    QPointer<QQmlComponent> m_content;
    QHash<QQuickItem *, QColor> m_tinted;
    QHash<QQuickItem *, style::TextStyle> m_textStyles;
    QColor m_container, m_ink;
    bool m_hasSlot = false;
    bool m_customContainer = false;
    bool m_customInk = false;
};

} // namespace md3e
