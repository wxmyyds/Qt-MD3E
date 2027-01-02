#pragma once

#include "../Button/ButtonReference.h"
#include "../Style/StyleValues.h"
#include <QQmlComponent>
#include <QQuickItem>
#include <QVariantAnimation>

namespace md3e {
class TabButton;
class TabViewport;
class TabDecoration;
class TabScrollState;
class InkRect;
namespace message { class Direction; }

class TabStrip : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "tabs")
    Q_PROPERTY(int selectedTabIndex READ selectedTabIndex WRITE setSelectedTabIndex NOTIFY selectedTabIndexChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> tabs READ tabs FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QQmlComponent *indicator READ indicator WRITE setIndicator NOTIFY indicatorChanged FINAL)
    Q_PROPERTY(QQmlComponent *divider READ divider WRITE setDivider NOTIFY dividerChanged FINAL)
  public:
    ~TabStrip() override;
    int selectedTabIndex() const { return m_index; }
    void setSelectedTabIndex(int value);
    QQmlListProperty<QObject> tabs();
    QColor containerColor() const { return m_container.get(); }
    QColor contentColor() const { return m_ink.get(); }
    void setContainerColor(QColor value);
    void setContentColor(QColor value);
    QQmlComponent *indicator() const;
    QQmlComponent *divider() const;
    void setIndicator(QQmlComponent *value);
    void setDivider(QQmlComponent *value);
    void navigate(TabButton *item, int key);
    void revealFocus(TabButton *item);
  signals:
    void selectedTabIndexChanged();
    void containerColorChanged();
    void contentColorChanged();
    void indicatorChanged();
    void dividerChanged();
    void scrollStateChanged();
    void edgePaddingChanged();
    void minTabWidthChanged();
  protected:
    explicit TabStrip(bool primary, bool scrolling, QQuickItem *parent);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &now, const QRectF &old) override;
    void updatePolish() override;
    QObject *scrollState() const { return m_state; }
    void setScrollState(QObject *state);
    qreal edgePadding() const { return m_edge.get(); }
    void setEdgePadding(qreal value);
    qreal minTabWidth() const { return m_minimum.get(); }
    void setMinTabWidth(qreal value);
  private slots:
    void restore();
  private:
    void refresh();
    void collect();
    void layout();
    void publish();
    void scrollStateUpdated();
    void reveal(int index, bool center);
    void updateMark();
    void positionMark(qreal progress);
    const bool m_primary, m_scrolling;
    message::Direction *const m_direction;
    InkRect *const m_background;
    TabDecoration *const m_line;
    TabViewport *const m_view;
    QQuickItem *const m_host;
    TabDecoration *const m_mark;
    TabScrollState *const m_defaultState;
    QList<QPointer<TabButton>> m_items;
    QVariantList m_positions;
    button::Reference<QObject> m_state;
    button::Reference<QQmlComponent> m_indicator, m_divider;
    style::Value<QColor> m_container, m_ink;
    style::Value<qreal> m_edge, m_minimum;
    QVariantAnimation m_motion;
    QRectF m_from, m_target;
    int m_index = 0;
    bool m_ready = false, m_busy = false, m_publish = false, m_pending = false;
    bool m_stateDirty = false;
    bool m_defaultIndicator = true, m_defaultDivider = true;
};

class ScrollableTabStrip : public TabStrip {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QObject *scrollState READ scrollState WRITE setScrollState NOTIFY scrollStateChanged FINAL)
    Q_PROPERTY(qreal edgePadding READ edgePadding WRITE setEdgePadding NOTIFY edgePaddingChanged FINAL)
    Q_PROPERTY(qreal minTabWidth READ minTabWidth WRITE setMinTabWidth NOTIFY minTabWidthChanged FINAL)
  public:
    using TabStrip::scrollState;
    using TabStrip::setScrollState;
    using TabStrip::edgePadding;
    using TabStrip::setEdgePadding;
    using TabStrip::minTabWidth;
    using TabStrip::setMinTabWidth;
  protected:
    ScrollableTabStrip(bool primary, QQuickItem *parent) : TabStrip(primary, true, parent) {}
};

} // namespace md3e
