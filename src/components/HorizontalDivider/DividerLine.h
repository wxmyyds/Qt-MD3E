#pragma once

#include <QColor>
#include <QQuickItem>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class BarSurface;

class DividerLine : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(qreal thickness READ thickness WRITE setThickness NOTIFY thicknessChanged FINAL)
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)

  public:
    qreal thickness() const { return m_thickness; }
    void setThickness(qreal thickness);
    QColor color() const;
    void setColor(const QColor &color);

  signals:
    void thicknessChanged();
    void colorChanged();

  protected:
    DividerLine(Qt::Orientation orientation, QQuickItem *parent);
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private:
    void refresh();
    void updateParent(QQuickItem *parent);
    void measure();
    void layout();
    BarSurface *const m_line;
    const bool m_horizontal;
    QMetaObject::Connection m_parentSize;
    bool m_customThickness = false;
    bool m_customColor = false;
    qreal m_thickness = 0;
};

} // namespace md3e
