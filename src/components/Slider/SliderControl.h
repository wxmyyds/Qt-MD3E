#pragma once

#include "../SliderDefaults/SliderParts.h"
#include "../SliderState/SliderState.h"
#include "../RangeSliderState/RangeSliderState.h"
#include <QJSValue>
#include <QQmlComponent>
#include <array>

namespace md3e {

class SliderFocus;
class SliderTrack;
class SliderThumb;
class SliderSlot;
class SliderValueIndicator;

class SliderControl : public SliderPart {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool showValueIndicator READ showValueIndicator WRITE setShowValueIndicator NOTIFY showValueIndicatorChanged FINAL)
    Q_PROPERTY(QJSValue valueFormatter READ valueFormatter WRITE setValueFormatter NOTIFY valueFormatterChanged FINAL)
    Q_PROPERTY(QQmlComponent *track READ track WRITE setTrack NOTIFY trackChanged FINAL)

  public:
    ~SliderControl() override;
    bool showValueIndicator() const { return m_showIndicator; }
    void setShowValueIndicator(bool value);
    QJSValue valueFormatter() const { return m_formatter; }
    void setValueFormatter(const QJSValue &value);
    QQmlComponent *track() const { return m_trackSource; }
    void setTrack(QQmlComponent *component);

  signals:
    void showValueIndicatorChanged();
    void valueFormatterChanged();
    void trackChanged();
    void valueChangeFinished();
    void sliderStateChanged();
    void directionChanged();
    void positionsChanged();
    void firstSourceChanged();
    void lastSourceChanged();
    void firstThumbChanged();
    void lastThumbChanged();

  protected:
    enum Kind { Horizontal, Vertical, Range };
    explicit SliderControl(Kind kind, QQuickItem *parent);
    SliderScale *scaleState() const { return m_scale; }
    void setScaleState(SliderScale *state);
    bool vertical() const { return m_vertical; }
    bool topToBottom() const { return m_topToBottom; }
    void setVertical(bool value);
    void setTopToBottom(bool value);
    qreal thumbPos() const { return m_handles[0].position; }
    QObject *interaction(int index) const { return m_handles[index].source; }
    void setInteraction(int index, QObject *source);
    QQmlComponent *thumbComponent(int index) const { return m_handles[index].component; }
    void setThumbComponent(int index, QQmlComponent *value);
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;
    void hoverEnterEvent(QHoverEvent *event) override;
    void hoverMoveEvent(QHoverEvent *event) override;
    void hoverLeaveEvent(QHoverEvent *event) override;
    void mousePressEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;
    virtual void notifyValue() = 0;

  private slots:
    void updateMirror();
    void updateNames();

  private:
    struct Handle {
        SliderSlot *slot = nullptr;
        SliderFocus *focus = nullptr;
        SliderThumb *standard = nullptr;
        QPointer<QQmlComponent> component;
        QPointer<QObject> source;
        std::array<QVariant, 3> previous;
        QMetaObject::Connection sourceDestroyed;
        QMetaObject::Connection componentDestroyed;
        qreal position = 0;
        bool hovered = false;
    };
    int count() const { return m_range ? 2 : 1; }
    bool reversed() const { return m_vertical ? !m_topToBottom : m_rtl; }
    SliderState *single() const { return m_range ? nullptr : static_cast<SliderState *>(m_scale.data()); }
    RangeSliderState *range() const { return m_range ? static_cast<RangeSliderState *>(m_scale.data()) : nullptr; }
    qreal current(int index) const;
    void applyValue(int index, qreal value);
    void refresh();
    void reloadTrack();
    void reloadThumb(int index);
    void updateIndicator();
    void select(int index);
    void movePointer(const QPointF &point);
    void clearDrag();
    void updateHover(const QPointF &point);
    void capture(Handle &handle);
    void restore(Handle &handle);
    void detachScale();
    void layout();
    QPointer<SliderScale> m_scale;
    QPointer<QQmlComponent> m_trackSource;
    QMetaObject::Connection m_trackDestroyed;
    SliderSlot *m_track;
    SliderTrack *m_standardTrack = nullptr;
    SliderValueIndicator *m_indicator;
    std::array<Handle, 2> m_handles;
    QJSValue m_formatter{QJSValue::NullValue};
    const bool m_range;
    bool m_vertical, m_topToBottom = true, m_rtl = false;
    bool m_showIndicator = false, m_overlap = false, m_layoutActive = false;
    int m_active = -1, m_label = 0;
    QPointF m_lastPointer;
    qreal m_pressX = 0, m_corner = 0;
};

class SingleSlider : public SliderControl {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(md3e::SliderState *state READ sliderState WRITE setSliderState NOTIFY sliderStateChanged REQUIRED FINAL)
    Q_PROPERTY(bool vertical READ vertical WRITE setVertical NOTIFY directionChanged FINAL)
    Q_PROPERTY(bool topToBottom READ topToBottom WRITE setTopToBottom NOTIFY directionChanged FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY firstSourceChanged FINAL)
    Q_PROPERTY(QQmlComponent *thumb READ thumb WRITE setThumb NOTIFY firstThumbChanged FINAL)
    Q_PROPERTY(qreal _thumbPos READ thumbPos NOTIFY positionsChanged FINAL)
  public:
    SliderState *sliderState() const { return static_cast<SliderState *>(scaleState()); }
    void setSliderState(SliderState *state) { setScaleState(state); }
    using SliderControl::vertical;
    using SliderControl::setVertical;
    using SliderControl::topToBottom;
    using SliderControl::setTopToBottom;
    QObject *interactionSource() const { return interaction(0); }
    void setInteractionSource(QObject *source) { setInteraction(0, source); }
    QQmlComponent *thumb() const { return thumbComponent(0); }
    void setThumb(QQmlComponent *thumb) { setThumbComponent(0, thumb); }
  signals:
    void valueChange(qreal value);
  protected:
    explicit SingleSlider(Kind kind, QQuickItem *parent) : SliderControl(kind, parent) {}
    void notifyValue() override { emit valueChange(sliderState()->value()); }
};

} // namespace md3e
