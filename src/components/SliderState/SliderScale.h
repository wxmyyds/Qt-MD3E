#pragma once

#include <QList>
#include <QObject>
#include <QPointF>
#include <QQmlParserStatus>
#include <QtQml/qqmlregistration.h>

namespace md3e {

// Shared logical axis for both slider states. No separately creatable QML type.
class SliderScale : public QObject, public QQmlParserStatus {
    Q_OBJECT
    QML_ANONYMOUS
    Q_INTERFACES(QQmlParserStatus)

    Q_PROPERTY(QPointF trackRange READ trackRange WRITE setTrackRange NOTIFY trackRangeChanged FINAL)
    Q_PROPERTY(int steps READ steps WRITE setSteps NOTIFY stepsChanged FINAL)
    Q_PROPERTY(QList<qreal> tickFractions READ tickFractions NOTIFY tickFractionsChanged FINAL)
    Q_PROPERTY(bool isDragging READ isDragging NOTIFY isDraggingChanged FINAL)
    Q_PROPERTY(bool _dragging READ isDragging WRITE setDragging NOTIFY isDraggingChanged FINAL)
    Q_PROPERTY(bool _rtl READ rtl WRITE setRtl NOTIFY _rtlChanged FINAL)
    Q_PROPERTY(qreal _span READ span NOTIFY _spanChanged FINAL)

  public:
    QPointF trackRange() const { return m_trackRange; }
    void setTrackRange(const QPointF &range);
    int steps() const { return m_steps; }
    void setSteps(int steps);
    const QList<qreal> &tickFractions() const;
    bool isDragging() const { return m_dragging; }
    void setDragging(bool dragging);
    bool rtl() const { return m_rtl; }
    void setRtl(bool rtl);
    qreal span() const { return m_trackRange.y() - m_trackRange.x(); }

    Q_INVOKABLE qreal _fraction(qreal value) const;
    Q_INVOKABLE qreal _snap(qreal value, qreal low, qreal high) const;
    Q_INVOKABLE qreal _stepDelta(bool large) const;

    void classBegin() override { m_ready = false; }
    void componentComplete() override;

  signals:
    void trackRangeChanged();
    void stepsChanged();
    void tickFractionsChanged();
    void isDraggingChanged();
    void _rtlChanged();
    void _spanChanged();

  protected:
    explicit SliderScale(QObject *parent) : QObject(parent) {}
    bool ready() const { return m_ready; }
    virtual void normalize() = 0;

  private:
    QPointF m_trackRange{0, 1};
    int m_steps = 0;
    mutable QList<qreal> m_ticks;
    bool m_dragging = false;
    bool m_rtl = false;
    bool m_ready = true;
};

} // namespace md3e
