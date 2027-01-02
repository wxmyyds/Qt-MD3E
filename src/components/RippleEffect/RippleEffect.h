#pragma once

#include <QColor>
#include <QQuickItem>
#include <QtQml/qqmlregistration.h>

#include <array>
#include <optional>

namespace md3e {

class RippleInk;
class RippleHost;

class RippleEffect : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(qreal effectOpacity READ effectOpacity WRITE setEffectOpacity NOTIFY effectOpacityChanged FINAL)
    Q_PROPERTY(int fadeInDuration READ fadeInDuration WRITE setFadeInDuration NOTIFY fadeInDurationChanged FINAL)
    Q_PROPERTY(int expandDuration READ expandDuration WRITE setExpandDuration NOTIFY expandDurationChanged FINAL)
    Q_PROPERTY(int fadeOutDuration READ fadeOutDuration WRITE setFadeOutDuration NOTIFY fadeOutDurationChanged FINAL)
    Q_PROPERTY(qreal startRadiusFactor READ startRadiusFactor WRITE setStartRadiusFactor NOTIFY startRadiusFactorChanged FINAL)
    Q_PROPERTY(bool bounded READ bounded WRITE setBounded NOTIFY boundedChanged FINAL)
    Q_PROPERTY(qreal radius READ radius WRITE setRadius NOTIFY radiusChanged FINAL)
    Q_PROPERTY(qreal shapeRadius READ shapeRadius WRITE setShapeRadius NOTIFY shapeRadiusChanged FINAL)
    Q_PROPERTY(qreal leftRadius READ leftRadius WRITE setLeftRadius NOTIFY leftRadiusChanged FINAL)
    Q_PROPERTY(qreal rightRadius READ rightRadius WRITE setRightRadius NOTIFY rightRadiusChanged FINAL)
    Q_PROPERTY(qreal topLeftRadius READ topLeftRadius WRITE setTopLeftRadius NOTIFY topLeftRadiusChanged FINAL)
    Q_PROPERTY(qreal bottomLeftRadius READ bottomLeftRadius WRITE setBottomLeftRadius NOTIFY bottomLeftRadiusChanged FINAL)
    Q_PROPERTY(qreal topRightRadius READ topRightRadius WRITE setTopRightRadius NOTIFY topRightRadiusChanged FINAL)
    Q_PROPERTY(qreal bottomRightRadius READ bottomRightRadius WRITE setBottomRightRadius NOTIFY bottomRightRadiusChanged FINAL)

    Q_PROPERTY(bool active READ active NOTIFY activeChanged FINAL)
    Q_PROPERTY(qreal progress READ progress NOTIFY progressChanged FINAL)
    Q_PROPERTY(qreal alpha READ alpha NOTIFY alphaChanged FINAL)
    Q_PROPERTY(qreal centerX READ centerX NOTIFY centerXChanged FINAL)
    Q_PROPERTY(qreal centerY READ centerY NOTIFY centerYChanged FINAL)
    Q_PROPERTY(qreal targetDiameter READ targetDiameter NOTIFY targetDiameterChanged FINAL)
    Q_PROPERTY(qreal currentRadius READ currentRadius NOTIFY currentRadiusChanged FINAL)

  public:
    explicit RippleEffect(QQuickItem *parent = nullptr);

    QColor color() const { return m_color; }
    void setColor(const QColor &value);
    qreal effectOpacity() const { return m_effectOpacity; }
    void setEffectOpacity(qreal value);
    int fadeInDuration() const { return m_fadeInDuration; }
    void setFadeInDuration(int value);
    int expandDuration() const { return m_expandDuration; }
    void setExpandDuration(int value);
    int fadeOutDuration() const { return m_fadeOutDuration; }
    void setFadeOutDuration(int value);
    qreal startRadiusFactor() const { return m_startRadiusFactor; }
    void setStartRadiusFactor(qreal value);
    bool bounded() const { return m_bounded; }
    void setBounded(bool value);
    qreal radius() const { return m_radius; }
    void setRadius(qreal value);
    qreal shapeRadius() const { return m_radii[Shape].value_or(0); }
    void setShapeRadius(qreal value) { setCorner(Shape, value); }
    qreal leftRadius() const { return m_radii[Left].value_or(shapeRadius()); }
    void setLeftRadius(qreal value) { setCorner(Left, value); }
    qreal rightRadius() const { return m_radii[Right].value_or(shapeRadius()); }
    void setRightRadius(qreal value) { setCorner(Right, value); }
    qreal topLeftRadius() const { return m_radii[TopLeft].value_or(leftRadius()); }
    void setTopLeftRadius(qreal value) { setCorner(TopLeft, value); }
    qreal bottomLeftRadius() const { return m_radii[BottomLeft].value_or(leftRadius()); }
    void setBottomLeftRadius(qreal value) { setCorner(BottomLeft, value); }
    qreal topRightRadius() const { return m_radii[TopRight].value_or(rightRadius()); }
    void setTopRightRadius(qreal value) { setCorner(TopRight, value); }
    qreal bottomRightRadius() const { return m_radii[BottomRight].value_or(rightRadius()); }
    void setBottomRightRadius(qreal value) { setCorner(BottomRight, value); }

    bool active() const;
    qreal progress() const { return m_progress; }
    qreal alpha() const { return m_alpha; }
    qreal centerX() const { return m_center.x(); }
    qreal centerY() const { return m_center.y(); }
    qreal targetDiameter() const { return m_targetDiameter; }
    qreal currentRadius() const { return m_currentRadius; }

    Q_INVOKABLE void startAt(qreal x, qreal y);
    Q_INVOKABLE void finish();
    Q_INVOKABLE void clear();

  signals:
    void colorChanged();
    void effectOpacityChanged();
    void fadeInDurationChanged();
    void expandDurationChanged();
    void fadeOutDurationChanged();
    void startRadiusFactorChanged();
    void boundedChanged();
    void radiusChanged();
    void shapeRadiusChanged();
    void leftRadiusChanged();
    void rightRadiusChanged();
    void topLeftRadiusChanged();
    void bottomLeftRadiusChanged();
    void topRightRadiusChanged();
    void bottomRightRadiusChanged();
    void activeChanged();
    void progressChanged();
    void alphaChanged();
    void centerXChanged();
    void centerYChanged();
    void targetDiameterChanged();
    void currentRadiusChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private:
    friend class RippleInk;
    enum Corner { Shape, Left, Right, TopLeft, BottomLeft, TopRight, BottomRight, CornerCount };

    void updateColor(const QColor &color);
    void setCorner(Corner which, qreal value);
    void updateGeometry();
    void setExpansion(qreal progress, qreal growth);
    void setAlpha(qreal alpha);

    RippleHost *const m_host;
    QMetaObject::Connection m_paletteConnection;
    QColor m_color;
    qreal m_effectOpacity;
    int m_fadeInDuration;
    int m_expandDuration;
    int m_fadeOutDuration;
    qreal m_startRadiusFactor;
    bool m_bounded = true;
    bool m_explicitRadius = false;
    qreal m_radius;
    std::array<std::optional<qreal>, CornerCount> m_radii;

    QPointF m_origin;
    QPointF m_center;
    qreal m_progress = 0;
    qreal m_growth = 0;
    qreal m_alpha = 0;
    qreal m_targetDiameter = 0;
    qreal m_currentRadius = 0;
};

} // namespace md3e
