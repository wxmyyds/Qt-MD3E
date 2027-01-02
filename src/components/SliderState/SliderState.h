#pragma once

#include "SliderScale.h"

namespace md3e {

class SliderState : public SliderScale {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(qreal value READ value WRITE setValue NOTIFY valueChanged FINAL)
    Q_PROPERTY(bool shouldAutoSnap READ shouldAutoSnap WRITE setShouldAutoSnap NOTIFY shouldAutoSnapChanged FINAL)
    Q_PROPERTY(qreal coercedValueAsFraction READ coercedValueAsFraction NOTIFY coercedValueAsFractionChanged FINAL)
    Q_PROPERTY(bool _vertical READ vertical WRITE setVertical NOTIFY _verticalChanged FINAL)
    Q_PROPERTY(bool _reverseVertical READ reverseVertical WRITE setReverseVertical NOTIFY _reverseVerticalChanged FINAL)
    Q_PROPERTY(bool _visualFocus READ visualFocus WRITE setVisualFocus NOTIFY _visualFocusChanged FINAL)
    Q_PROPERTY(qreal _thumbWidth READ thumbWidth WRITE setThumbWidth NOTIFY _thumbWidthChanged FINAL)
    Q_PROPERTY(qreal _thumbHeight READ thumbHeight WRITE setThumbHeight NOTIFY _thumbHeightChanged FINAL)

  public:
    explicit SliderState(QObject *parent = nullptr) : SliderScale(parent) {}

    qreal value() const { return m_value; }
    void setValue(qreal value);
    bool shouldAutoSnap() const { return m_shouldAutoSnap; }
    void setShouldAutoSnap(bool snap);
    qreal coercedValueAsFraction() const { return m_fraction; }

    bool vertical() const { return m_vertical; }
    void setVertical(bool vertical);
    bool reverseVertical() const { return m_reverseVertical; }
    void setReverseVertical(bool reverse);
    bool visualFocus() const { return m_visualFocus; }
    void setVisualFocus(bool focused);
    qreal thumbWidth() const { return m_thumbWidth; }
    void setThumbWidth(qreal width);
    qreal thumbHeight() const { return m_thumbHeight; }
    void setThumbHeight(qreal height);

  signals:
    void valueChanged();
    void shouldAutoSnapChanged();
    void coercedValueAsFractionChanged();
    void _verticalChanged();
    void _reverseVerticalChanged();
    void _visualFocusChanged();
    void _thumbWidthChanged();
    void _thumbHeightChanged();

  private:
    void normalize() override { setValue(m_value); }

    qreal m_value = 0;
    qreal m_fraction = 0;
    bool m_shouldAutoSnap = true;
    bool m_vertical = false;
    bool m_reverseVertical = false;
    bool m_visualFocus = false;
    qreal m_thumbWidth = 0;
    qreal m_thumbHeight = 0;
};

} // namespace md3e
