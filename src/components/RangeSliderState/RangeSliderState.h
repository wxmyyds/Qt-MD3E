#pragma once

#include "../SliderState/SliderScale.h"

namespace md3e {

class RangeSliderState : public SliderScale {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(qreal startValue READ startValue WRITE setStartValue NOTIFY startValueChanged FINAL)
    Q_PROPERTY(qreal endValue READ endValue WRITE setEndValue NOTIFY endValueChanged FINAL)
    Q_PROPERTY(qreal activeRangeStart READ startValue WRITE setStartValue NOTIFY activeRangeStartChanged FINAL)
    Q_PROPERTY(qreal activeRangeEnd READ endValue WRITE setEndValue NOTIFY activeRangeEndChanged FINAL)
    Q_PROPERTY(qreal coercedStartValueAsFraction READ coercedStartValueAsFraction NOTIFY coercedStartValueAsFractionChanged FINAL)
    Q_PROPERTY(qreal coercedEndValueAsFraction READ coercedEndValueAsFraction NOTIFY coercedEndValueAsFractionChanged FINAL)
    Q_PROPERTY(bool _startVisualFocus READ startVisualFocus WRITE setStartVisualFocus NOTIFY _startVisualFocusChanged FINAL)
    Q_PROPERTY(bool _endVisualFocus READ endVisualFocus WRITE setEndVisualFocus NOTIFY _endVisualFocusChanged FINAL)
    Q_PROPERTY(qreal _startThumbWidth READ startThumbWidth WRITE setStartThumbWidth NOTIFY _startThumbWidthChanged FINAL)
    Q_PROPERTY(qreal _endThumbWidth READ endThumbWidth WRITE setEndThumbWidth NOTIFY _endThumbWidthChanged FINAL)

  public:
    explicit RangeSliderState(QObject *parent = nullptr) : SliderScale(parent) {}

    qreal startValue() const { return m_start; }
    void setStartValue(qreal value);
    qreal endValue() const { return m_end; }
    void setEndValue(qreal value);
    qreal coercedStartValueAsFraction() const { return m_startFraction; }
    qreal coercedEndValueAsFraction() const { return m_endFraction; }

    bool startVisualFocus() const { return m_startVisualFocus; }
    void setStartVisualFocus(bool focused);
    bool endVisualFocus() const { return m_endVisualFocus; }
    void setEndVisualFocus(bool focused);
    qreal startThumbWidth() const { return m_startThumbWidth; }
    void setStartThumbWidth(qreal width);
    qreal endThumbWidth() const { return m_endThumbWidth; }
    void setEndThumbWidth(qreal width);

  signals:
    void startValueChanged();
    void endValueChanged();
    void activeRangeStartChanged();
    void activeRangeEndChanged();
    void coercedStartValueAsFractionChanged();
    void coercedEndValueAsFractionChanged();
    void _startVisualFocusChanged();
    void _endVisualFocusChanged();
    void _startThumbWidthChanged();
    void _endThumbWidthChanged();

  private:
    void normalize() override;
    void updateRange(qreal start, qreal end);

    qreal m_start = 0;
    qreal m_end = 1;
    qreal m_startFraction = 0;
    qreal m_endFraction = 1;
    bool m_startVisualFocus = false;
    bool m_endVisualFocus = false;
    qreal m_startThumbWidth = 0;
    qreal m_endThumbWidth = 0;
};

} // namespace md3e
