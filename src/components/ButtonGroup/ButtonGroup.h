#pragma once

#include "../Button/ButtonReference.h"
#include "../ButtonGroupMenuState/ButtonGroupMenuState.h"

#include <QQmlComponent>
#include <QQuickItem>
#include <QTimer>
#include <QVariantAnimation>

namespace md3e {

namespace message { class Direction; }
class ButtonGroupMenu;
class ButtonGroupOverflowIndicator;
class ComponentSlot;

class ButtonGroup : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QQmlComponent *overflowIndicator READ overflowIndicator WRITE setOverflowIndicator RESET resetOverflowIndicator NOTIFY overflowIndicatorChanged FINAL)
    Q_PROPERTY(ButtonGroupMenuState *menuState READ menuState WRITE setMenuState NOTIFY menuStateChanged FINAL)
    Q_PROPERTY(qreal expandedRatio READ expandedRatio WRITE setExpandedRatio NOTIFY expandedRatioChanged FINAL)
    Q_PROPERTY(QVariant horizontalArrangement READ horizontalArrangement WRITE setHorizontalArrangement NOTIFY horizontalArrangementChanged FINAL)
    Q_PROPERTY(int verticalAlignment READ verticalAlignment WRITE setVerticalAlignment NOTIFY verticalAlignmentChanged FINAL)
    Q_PROPERTY(QVariantList _items READ items NOTIFY itemsChanged FINAL)
    Q_PROPERTY(bool _rtl READ rtl NOTIFY rtlChanged FINAL)
    Q_PROPERTY(qreal _spacing READ spacing NOTIFY spacingChanged FINAL)
    Q_PROPERTY(int _visibleCount READ visibleCount NOTIFY visibleCountChanged FINAL)
    Q_PROPERTY(bool _hasOverflow READ hasOverflow NOTIFY hasOverflowChanged FINAL)

  public:
    explicit ButtonGroup(QQuickItem *parent = nullptr);
    ~ButtonGroup() override;
    QQmlListProperty<QObject> content();
    QQmlComponent *overflowIndicator() const { return m_component; }
    void setOverflowIndicator(QQmlComponent *component);
    void resetOverflowIndicator();
    ButtonGroupMenuState *menuState() const { return m_state; }
    void setMenuState(ButtonGroupMenuState *state);
    qreal expandedRatio() const { return m_ratio; }
    void setExpandedRatio(qreal ratio);
    QVariant horizontalArrangement() const { return m_arrangement.get(); }
    void setHorizontalArrangement(const QVariant &arrangement);
    int verticalAlignment() const { return m_alignment; }
    void setVerticalAlignment(int alignment);
    QVariantList items() const;
    bool rtl() const;
    qreal spacing() const { return m_spacing; }
    int visibleCount() const { return m_visible; }
    bool hasOverflow() const { return m_overflowing; }

  signals:
    void overflowIndicatorChanged();
    void menuStateChanged();
    void expandedRatioChanged();
    void horizontalArrangementChanged();
    void verticalAlignmentChanged();
    void itemsChanged();
    void rtlChanged();
    void spacingChanged();
    void visibleCountChanged();
    void hasOverflowChanged();

  protected:
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;
    void componentComplete() override;
    void updatePolish() override;

  private slots:
    void updateSpacing();
    void layout();
    void downChanged();

  private:
    void refreshDefaults();
    void updateIndicator();
    void updateMenu();
    void syncItems();
    void positionItems();
    void animateTo(qreal target);
    void release();
    qreal alignedY(qreal itemHeight) const;
    qreal weight(QQuickItem *item) const;
    int fitCount(qreal naturalWidth) const;

    QQuickItem *const m_host;
    ComponentSlot *const m_overflow;
    message::Direction *const m_direction;
    ButtonGroupOverflowIndicator *m_defaultIndicator = nullptr;
    ButtonGroupMenu *m_menu = nullptr;
    button::Reference<QQmlComponent> m_component;
    button::Reference<ButtonGroupMenuState> m_state;
    QMetaObject::Connection m_componentDestroyed;
    QMetaObject::Connection m_stateChanged;
    QMetaObject::Connection m_stateDestroyed;
    button::Spec m_arrangement;
    QList<QPointer<QQuickItem>> m_items;
    QList<QMetaObject::Connection> m_watches;
    QList<qreal> m_widths;
    QPointer<QQuickItem> m_active;
    QVariantAnimation m_animation;
    QTimer m_release;
    qreal m_progress = 0;
    qreal m_spacing = 0;
    qreal m_ratio = 0;
    int m_alignment = Qt::AlignTop;
    int m_visible = 0;
    bool m_overflowing = false;
    bool m_useDefaultIndicator = true;
    bool m_customRatio = false;
    bool m_customArrangement = false;
    bool m_busy = false;
};

} // namespace md3e
