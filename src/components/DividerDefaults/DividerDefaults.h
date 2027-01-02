#pragma once

#include <QColor>
#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class DividerDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(qreal thickness READ thickness NOTIFY thicknessChanged FINAL)
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged FINAL)

  public:
    explicit DividerDefaults(QObject *parent = nullptr);

    qreal thickness() const { return m_thickness; }
    QColor color() const { return m_color; }

  signals:
    void thicknessChanged();
    void colorChanged();

  private:
    void refresh();

    qreal m_thickness = 0;
    QColor m_color;
};

} // namespace md3e
