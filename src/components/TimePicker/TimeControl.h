#pragma once

#include "../Button/ButtonReference.h"
#include "../TimePickerShapes/TimePickerShapes.h"
#include "../TimePickerState/TimePickerState.h"
#include <QQmlComponent>
#include <QQuickItem>

namespace md3e {

class ComponentSlot;
class TimeLabel;
class TimePeriodSelector;
namespace message { class Direction; }

// Shared focus scope and value-object bindings. Only the three concrete views
// are constructible from QML; their colors properties retain their own types.
class TimeControl : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(TimePickerState *state READ state WRITE setState NOTIFY stateChanged REQUIRED FINAL)
    Q_PROPERTY(TimePickerShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged FINAL)

  public:
    ~TimeControl() override;
    TimePickerState *state() const { return m_state; }
    void setState(TimePickerState *value);
    TimePickerShapes *shapes() const { return m_shapes; }
    void setShapes(TimePickerShapes *value);

  signals:
    void stateChanged();
    void shapesChanged();
    void colorsChanged();

  protected:
    explicit TimeControl(bool input, QQuickItem *parent);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &now, const QRectF &old) override;
    void updatePolish() override { refresh(); }
    bool event(QEvent *event) override;
    virtual void arrange() = 0;
    bool is12h() const { return !state() || !state()->is24hour(); }
    bool animate() const { return m_initialized && window(); }
    qreal fieldRadius() const;
    qreal rowX(qreal width, qreal x, qreal itemWidth) const;
    QObject *colorObject() const { return m_colors; }
    QObject *effectiveColors() const { return m_colors ? colorObject() : m_defaults; }
    void setColorObject(QObject *value);
    void preparePeriod(bool horizontal, qreal height);
    TimeLabel *const m_colon;
    TimePeriodSelector *const m_period;

  protected slots:
    void refresh();

  private:
    QObject *vibrantColors() const;
    const bool m_input;
    message::Direction *const m_direction;
    QObject *const m_defaults;
    button::Reference<TimePickerState> m_state;
    button::Reference<TimePickerShapes> m_shapes;
    button::Reference<QObject> m_colors;
    bool m_initialized = false;
    bool m_arranging = false;
};

class TimeFieldControl : public TimeControl {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QQmlComponent *toggle READ toggle WRITE setToggle NOTIFY toggleChanged FINAL)

  public:
    QQmlComponent *toggle() const { return m_toggle; }
    void setToggle(QQmlComponent *value);
    ~TimeFieldControl() override;
  signals:
    void toggleChanged();
  protected:
    explicit TimeFieldControl(bool input, QQuickItem *parent);
    void componentComplete() override;
    ComponentSlot *const m_slot;
  private:
    button::Reference<QQmlComponent> m_toggle;
};

} // namespace md3e
