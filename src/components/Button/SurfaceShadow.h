#pragma once

#include <QQuickPaintedItem>
#include <QVariantAnimation>
#include <QtQml/qqmlregistration.h>

#include <array>

namespace md3e {

class ShadowContext;

// A negative-z child of the visible container. Its own bounds include both
// penumbras so the scene graph does not clip or cull the outside pixels.
class SurfaceShadow : public QQuickPaintedItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(qreal targetElevation READ targetElevation WRITE setTargetElevation NOTIFY targetElevationChanged FINAL)
    Q_PROPERTY(qreal elevation READ elevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(qreal blur READ blur NOTIFY elevationChanged FINAL)
    Q_PROPERTY(qreal offsetY READ offsetY NOTIFY elevationChanged FINAL)
    Q_PROPERTY(qreal bleed READ bleed NOTIFY elevationChanged FINAL)
    Q_PROPERTY(QColor tint READ tint WRITE setTint NOTIFY tintChanged FINAL)
    Q_PROPERTY(qreal leftCorner READ topLeftCorner NOTIFY cornersChanged FINAL)
    Q_PROPERTY(qreal rightCorner READ topRightCorner NOTIFY cornersChanged FINAL)
    Q_PROPERTY(qreal topLeftCorner READ topLeftCorner NOTIFY cornersChanged FINAL)
    Q_PROPERTY(qreal topRightCorner READ topRightCorner NOTIFY cornersChanged FINAL)
    Q_PROPERTY(qreal bottomRightCorner READ bottomRightCorner NOTIFY cornersChanged FINAL)
    Q_PROPERTY(qreal bottomLeftCorner READ bottomLeftCorner NOTIFY cornersChanged FINAL)
    Q_PROPERTY(bool snapWhenDisabled READ snapWhenDisabled WRITE setSnapWhenDisabled NOTIFY snapWhenDisabledChanged FINAL)
    Q_PROPERTY(QObject *context READ context NOTIFY contextChanged FINAL)

  public:
    explicit SurfaceShadow(QQuickItem *parent);
    void paint(QPainter *painter) override;
    qreal elevation() const { return m_elevation; }
    qreal blur() const { return m_elevation <= 1 ? 3 : qMax<qreal>(6, m_elevation); }
    qreal offsetY() const { return m_elevation <= 1 ? 1 : qMax<qreal>(2, m_elevation / 2); }
    qreal bleed() const { return qCeil(blur() + offsetY()); }
    qreal targetElevation() const { return m_target; }
    void setTargetElevation(qreal value);
    QColor tint() const { return m_tint; }
    void setTint(const QColor &color);
    void setCorners(const std::array<qreal, 4> &corners);
    qreal topLeftCorner() const { return m_corners[0]; }
    qreal topRightCorner() const { return m_corners[1]; }
    qreal bottomRightCorner() const { return m_corners[2]; }
    qreal bottomLeftCorner() const { return m_corners[3]; }
    bool snapWhenDisabled() const { return m_snap; }
    void setSnapWhenDisabled(bool value);
    QObject *context() const;

  signals:
    void elevationChanged();
    void targetElevationChanged();
    void tintChanged();
    void cornersChanged();
    void snapWhenDisabledChanged();
    void contextChanged();

  private:
    void resizeToParent();
    void applyElevation(qreal value);
    void ensureContext();
    void snap();

    ShadowContext *m_context = nullptr;
    QVariantAnimation m_animation;
    qreal m_target = 0;
    qreal m_elevation = 0;
    QColor m_tint = Qt::black;
    std::array<qreal, 4> m_corners{};
    bool m_snap = false;
};

} // namespace md3e
