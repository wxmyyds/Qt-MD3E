#pragma once

#include <QPointer>
#include <QQmlParserStatus>
#include <QQuickItem>

namespace md3e {

class FloatingToolbarVerticalNestedScroll : public QObject, public QQmlParserStatus {
    Q_OBJECT
    QML_ELEMENT
    Q_INTERFACES(QQmlParserStatus)
    Q_PROPERTY(bool expanded READ expanded WRITE setExpanded NOTIFY expandedChanged REQUIRED FINAL)
    Q_PROPERTY(QQuickItem *flickable READ flickable WRITE setFlickable NOTIFY flickableChanged FINAL)
    Q_PROPERTY(bool reverseLayout READ reverseLayout WRITE setReverseLayout NOTIFY reverseLayoutChanged FINAL)
    Q_PROPERTY(qreal expandScrollDistanceThreshold READ expandScrollDistanceThreshold WRITE setExpandScrollDistanceThreshold NOTIFY expandScrollDistanceThresholdChanged FINAL)
    Q_PROPERTY(qreal collapseScrollDistanceThreshold READ collapseScrollDistanceThreshold WRITE setCollapseScrollDistanceThreshold NOTIFY collapseScrollDistanceThresholdChanged FINAL)

  public:
    explicit FloatingToolbarVerticalNestedScroll(QObject *parent = nullptr);
    bool expanded() const { return m_expanded; }
    void setExpanded(bool value);
    QQuickItem *flickable() const { return m_view; }
    void setFlickable(QQuickItem *view);
    bool reverseLayout() const { return m_reverse; }
    void setReverseLayout(bool value);
    qreal expandScrollDistanceThreshold() const { return m_expandThreshold; }
    void setExpandScrollDistanceThreshold(qreal threshold);
    qreal collapseScrollDistanceThreshold() const { return m_collapseThreshold; }
    void setCollapseScrollDistanceThreshold(qreal threshold);
    void classBegin() override { m_ready = false; }
    void componentComplete() override;

  signals:
    void expand();
    void collapse();
    void expandedChanged();
    void flickableChanged();
    void reverseLayoutChanged();
    void expandScrollDistanceThresholdChanged();
    void collapseScrollDistanceThresholdChanged();

  private slots:
    void scroll();

  private:
    void reset();
    void refresh();
    QPointer<QQuickItem> m_view;
    qreal m_previous = 0;
    qreal m_distance = 0;
    qreal m_expandThreshold = 0;
    qreal m_collapseThreshold = 0;
    bool m_customExpand = false;
    bool m_customCollapse = false;
    bool m_expanded = false;
    bool m_reverse = false;
    bool m_ready = true;
};

} // namespace md3e
