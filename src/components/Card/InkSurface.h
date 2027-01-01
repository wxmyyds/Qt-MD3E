#pragma once

#include "../Checkbox/InkControl.h"
#include "../Checkbox/InkDrawing.h"

namespace md3e {

class SurfaceShadow;

// A bounded interactive surface. Content is stacked above the input target,
// so a button in a card or a trailing list action can receive its own grab.
class InkSurface : public InkControl {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged FINAL)
    Q_PROPERTY(qreal _targetElevation READ targetElevation NOTIFY targetElevationChanged FINAL)

  public:
    QJSValue onClick() const { return m_click; }
    void setOnClick(const QJSValue &callback);
    qreal targetElevation() const;

  signals:
    void onClickChanged();
    void targetElevationChanged();

  protected:
    explicit InkSurface(bool list, QQuickItem *parent);
    void activate() override;
    virtual void updateAction();
    void updateSurface(const QVariant &shape, const QColor &container, const QColor &ink, qreal elevation);
    InkRect *const m_surface;

  private:
    void updateCorners();
    const bool m_list;
    SurfaceShadow *const m_shadow;
    InkRect *const m_focus;
    QJSValue m_click{QJSValue::NullValue};
    QPointer<QObject> m_shapeObject;
    InkMotion m_fill;
    std::array<InkMotion, 4> m_rounding;
};

} // namespace md3e
