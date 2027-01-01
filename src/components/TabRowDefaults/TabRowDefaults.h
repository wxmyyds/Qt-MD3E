#pragma once

#include "../Style/Defaults.h"
#include <QQmlComponent>
#include <QQuickPaintedItem>

namespace md3e {

class TabRowDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QColor primaryContainerColor READ containerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor secondaryContainerColor READ containerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor primaryContentColor READ primaryContentColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor secondaryContentColor READ secondaryContentColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal scrollableTabRowEdgeStartPadding READ edgePadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal scrollableTabRowMinTabWidth READ minTabWidth NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QQmlComponent *primaryIndicator READ primaryIndicator CONSTANT FINAL)
    Q_PROPERTY(QQmlComponent *secondaryIndicator READ secondaryIndicator CONSTANT FINAL)
  public:
    using style::Defaults::Defaults;
    QColor containerColor() const { return Appearance::token("tabs.containerColor").value<QColor>(); }
    QColor primaryContentColor() const { return Appearance::token("tabs.primaryContentColor").value<QColor>(); }
    QColor secondaryContentColor() const { return Appearance::token("tabs.secondaryContentColor").value<QColor>(); }
    qreal edgePadding() const { return Appearance::token("tabs.edgePadding").toReal(); }
    qreal minTabWidth() const { return Appearance::token("tabs.minTabWidth").toReal(); }
    QQmlComponent *primaryIndicator();
    QQmlComponent *secondaryIndicator();
  private:
    QQmlComponent *m_primary = nullptr, *m_secondary = nullptr;
};

class TabIndicator : public QQuickPaintedItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(qreal topLeftRadius READ radius NOTIFY radiusChanged FINAL)
    Q_PROPERTY(qreal topRightRadius READ radius NOTIFY radiusChanged FINAL)
    Q_PROPERTY(qreal bottomLeftRadius READ square CONSTANT FINAL)
    Q_PROPERTY(qreal bottomRightRadius READ square CONSTANT FINAL)
  public:
    QColor color() const { return m_color.get(); }
    qreal radius() const { return m_radius.get(); }
    qreal square() const { return 0; }
    void setColor(QColor color);
    void paint(QPainter *painter) override;
  signals:
    void radiusChanged();
    void colorChanged();
  protected:
    TabIndicator(bool primary, QQuickItem *parent);
    void setRadius(qreal value);
  private:
    void refresh();
    const bool m_primary;
    style::Value<QColor> m_color;
    style::Value<qreal> m_radius;
    qreal m_defaultWidth = 0, m_defaultHeight = 0;
};

class TabRowPrimaryIndicator : public TabIndicator {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal shape READ radius WRITE setRadius NOTIFY radiusChanged FINAL)
  public:
    explicit TabRowPrimaryIndicator(QQuickItem *parent = nullptr) : TabIndicator(true, parent) {}
    using TabIndicator::setRadius;
};

class TabRowSecondaryIndicator : public TabIndicator {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit TabRowSecondaryIndicator(QQuickItem *parent = nullptr) : TabIndicator(false, parent) {}
};

} // namespace md3e
