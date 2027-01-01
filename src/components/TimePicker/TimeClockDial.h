#pragma once

#include "../Checkbox/InkDrawing.h"
#include "../TimePickerColors/TimePickerColors.h"
#include "../TimePickerState/TimePickerState.h"

namespace md3e {

class TimeLabel;

class TimeClockDial final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(TimePickerState *state READ state NOTIFY stateChanged)
    Q_PROPERTY(TimePickerColors *colors READ colors NOTIFY colorsChanged)
    Q_PROPERTY(int _preview READ preview NOTIFY previewChanged)
  public:
    explicit TimeClockDial(QQuickItem *parent);
    ~TimeClockDial() override;
    void configure(TimePickerState *state, TimePickerColors *colors, bool animate);
    TimePickerState *state() const { return m_state; }
    TimePickerColors *colors() const { return m_colors; }
    int preview() const { return m_preview; }
  signals:
    void stateChanged();
    void colorsChanged();
    void previewChanged();
  protected:
    void mousePressEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;
  private:
    int divisions() const { return m_hour ? 12 : 60; }
    qreal radius(int n) const;
    int current() const;
    int valueAt(QPointF point) const;
    void previewAt(QPointF point);
    void cancel();
    void pointTo(int n, bool animate);
    void positionHand();
    InkRect *const m_face;
    QQuickItem *const m_hand;
    InkRect *const m_track;
    InkRect *const m_center;
    InkRect *const m_handle;
    InkRect *const m_dot;
    QList<TimeLabel *> m_labels;
    QPointer<TimePickerState> m_state;
    QPointer<TimePickerColors> m_colors;
    InkMotion m_angle, m_length;
    QPointF m_origin;
    int m_preview = -1;
    qreal m_outer = 0;
    bool m_hour = true, m_dual = false, m_dragging = false;
};

} // namespace md3e
