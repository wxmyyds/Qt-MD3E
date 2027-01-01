#pragma once

#include "../SliderState/SliderScale.h"
#include <QPointer>
#include <QQuickItem>

namespace md3e {

class SliderFocus : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool visualFocus READ visualFocus NOTIFY visualFocusChanged FINAL)
    Q_PROPERTY(qreal currentValue READ currentValue NOTIFY boundsChanged FINAL)
    Q_PROPERTY(qreal minimum READ minimum NOTIFY boundsChanged FINAL)
    Q_PROPERTY(qreal maximum READ maximum NOTIFY boundsChanged FINAL)

  public:
    explicit SliderFocus(QQuickItem *parent);
    void installAccessibility(QQmlContext *context);
    void setBounds(SliderScale *scale, qreal value, qreal low, qreal high, bool vertical, bool reverse);
    void setName(const QString &name);
    void takePointerFocus();
    bool visualFocus() const { return m_visualFocus; }
    qreal currentValue() const { return m_value; }
    qreal minimum() const { return m_low; }
    qreal maximum() const { return m_high; }

  signals:
    void adjust(qreal value);
    void boundsChanged();
    void visualFocusChanged();

  protected:
    void keyPressEvent(QKeyEvent *event) override;
    void keyReleaseEvent(QKeyEvent *event) override;
    void focusInEvent(QFocusEvent *event) override;
    void focusOutEvent(QFocusEvent *event) override;

  private slots:
    void increase() { move(1, false); }
    void decrease() { move(-1, false); }

  private:
    void move(int direction, bool large);
    void setVisualFocus(bool value);
    void updateAccessible();
    QPointer<QObject> m_accessible;
    QPointer<SliderScale> m_scale;
    qreal m_value = 0, m_low = 0, m_high = 1;
    bool m_vertical = false, m_reverse = false, m_space = false, m_visualFocus = false;
};

} // namespace md3e
