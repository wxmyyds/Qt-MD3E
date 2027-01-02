#pragma once

#include "../Button/ButtonReference.h"

#include <QQmlComponent>
#include <QQuickItem>
#include <QVariantAnimation>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ComponentSlot;
class FloatingActionButtonMenuItem;
namespace message { class Direction; class Viewport; }

class FloatingActionButtonMenu : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(bool expanded READ expanded WRITE setExpanded NOTIFY expandedChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *button READ button WRITE setButton NOTIFY buttonChanged REQUIRED FINAL)
    Q_PROPERTY(int horizontalAlignment READ horizontalAlignment WRITE setHorizontalAlignment NOTIFY horizontalAlignmentChanged FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(qreal _stagger READ stagger NOTIFY staggerChanged FINAL)
    Q_PROPERTY(int _revealedCount READ revealedCount NOTIFY revealedCountChanged FINAL)

  public:
    explicit FloatingActionButtonMenu(QQuickItem *parent = nullptr);
    ~FloatingActionButtonMenu() override;
    bool expanded() const { return m_expanded; }
    void setExpanded(bool expanded);
    QQmlComponent *button() const { return m_button; }
    void setButton(QQmlComponent *component);
    int horizontalAlignment() const { return m_alignment; }
    void setHorizontalAlignment(int alignment);
    QQmlListProperty<QObject> content();
    qreal stagger() const { return m_stagger; }
    int revealedCount() const { return m_revealedCount; }

  signals:
    void expandedChanged();
    void buttonChanged();
    void horizontalAlignmentChanged();
    void staggerChanged();
    void revealedCountChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;
    void updatePolish() override;
    bool eventFilter(QObject *object, QEvent *event) override;

  private:
    void syncItems();
    void revealItems(bool animate);
    void applyStagger(qreal value);
    void layout();
    void watchWindow(QQuickWindow *window);
    void updateFocus();
    void focusButton();
    bool focusItem(int index, int step);
    void focusFirstWhenReady();
    message::Direction *const m_direction;
    ComponentSlot *const m_buttonSlot;
    message::Viewport *const m_view;
    QList<QPointer<FloatingActionButtonMenuItem>> m_items;
    button::Reference<QQmlComponent> m_button;
    QMetaObject::Connection m_buttonDestroyed, m_focusChanged;
    QPointer<QQuickItem> m_focus;
    QVariantAnimation m_animation;
    int m_alignment = Qt::AlignRight;
    bool m_expanded = false;
    bool m_pendingFocus = false;
    bool m_layoutActive = false;
    qreal m_stagger = 0;
    int m_revealedCount = 0;
};

} // namespace md3e
