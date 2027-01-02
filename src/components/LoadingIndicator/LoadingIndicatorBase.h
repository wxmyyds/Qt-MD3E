#pragma once

#include "../Button/ButtonReference.h"
#include <QQuickItem>
#include <optional>

QT_BEGIN_NAMESPACE
class QAbstractAnimation;
QT_END_NAMESPACE

namespace md3e {

class LoadingContainer;
class LoadingCanvas;

class LoadingIndicatorBase : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(qreal progress READ progress WRITE setProgress NOTIFY progressChanged FINAL)
    Q_PROPERTY(QColor indicatorColor READ indicatorColor WRITE setIndicatorColor NOTIFY indicatorColorChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(qreal containerShape READ containerShape WRITE setContainerShape NOTIFY containerShapeChanged FINAL)
    Q_PROPERTY(QVariant polygons READ polygons WRITE setPolygons NOTIFY polygonsChanged FINAL)
    Q_PROPERTY(bool determinate READ determinate NOTIFY determinateChanged FINAL)
    Q_PROPERTY(qreal clampedProgress READ clampedProgress NOTIFY clampedProgressChanged FINAL)
    Q_PROPERTY(bool valid READ valid NOTIFY validChanged FINAL)
    Q_PROPERTY(qreal value READ value NOTIFY valueChanged FINAL)
    Q_PROPERTY(qreal minimumValue READ minimumValue CONSTANT FINAL)
    Q_PROPERTY(qreal maximumValue READ maximumValue CONSTANT FINAL)
    Q_PROPERTY(QObject *spec READ spec CONSTANT FINAL)
    Q_PROPERTY(QObject *shapes READ shapes CONSTANT FINAL)
    Q_PROPERTY(bool _contained READ contained CONSTANT FINAL)
    Q_PROPERTY(qreal _elapsedMs READ elapsedMs NOTIFY frameChanged FINAL)
    Q_PROPERTY(int _morphIndex READ morphIndex NOTIFY frameChanged FINAL)
    Q_PROPERTY(qreal _morphProgress READ morphProgress NOTIFY frameChanged FINAL)
    Q_PROPERTY(qreal _quarterAngle READ quarterAngle NOTIFY frameChanged FINAL)
    Q_PROPERTY(qreal _globalAngle READ globalAngle NOTIFY frameChanged FINAL)

  public:
    ~LoadingIndicatorBase() override;
    qreal progress() const { return m_progress; }
    void setProgress(qreal value);
    QColor indicatorColor() const { return m_ink; }
    void setIndicatorColor(const QColor &value);
    QColor containerColor() const { return m_fill; }
    void setContainerColor(const QColor &value);
    qreal containerShape() const { return m_radius; }
    void setContainerShape(qreal value);
    QVariant polygons() const { return m_polygons.get(); }
    void setPolygons(const QVariant &value);
    bool determinate() const { return qIsFinite(m_progress); }
    bool valid() const { return determinate() || qIsNaN(m_progress); }
    qreal clampedProgress() const { return determinate() ? qBound<qreal>(0, m_progress, 1) : 0; }
    qreal value() const { return qRound(clampedProgress() * 100); }
    qreal minimumValue() const { return 0; }
    qreal maximumValue() const { return 100; }
    QObject *spec() const { return m_spec; }
    QObject *shapes() const;
    Q_INVOKABLE void advance(qreal ms);
    Q_INVOKABLE void resetAnimation();

  signals:
    void progressChanged();
    void indicatorColorChanged();
    void containerColorChanged();
    void containerShapeChanged();
    void polygonsChanged();
    void determinateChanged();
    void clampedProgressChanged();
    void validChanged();
    void valueChanged();
    void frameChanged();

  protected:
    explicit LoadingIndicatorBase(bool contained, QQuickItem *parent);
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &old) override;

  private:
    bool contained() const { return m_contained; }
    qreal elapsedMs() const { return m_elapsed; }
    int morphIndex() const { return m_index; }
    qreal morphProgress() const { return m_fraction; }
    qreal quarterAngle() const { return m_quarter; }
    qreal globalAngle() const { return m_angle; }
    void resolve();
    void layout();
    void syncClock();
    void updateFrame();

    const bool m_contained;
    QObject *const m_spec;
    QQuickItem *const m_viewport;
    LoadingContainer *const m_background;
    LoadingCanvas *const m_canvas;
    QAbstractAnimation *const m_clock;
    QMetaObject::Connection m_windowVisible;
    std::optional<QColor> m_indicatorOverride, m_containerOverride;
    std::optional<qreal> m_shapeOverride;
    QColor m_ink, m_fill;
    qreal m_radius = 0, m_ratio = 0;
    button::SpecValue m_polygons;
    qreal m_progress = qQNaN();
    bool m_hiddenInvalid = false;
    int m_index = 0;
    qreal m_elapsed = 0, m_fraction = 0, m_quarter = 90, m_angle = 0;
};

} // namespace md3e
