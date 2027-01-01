#pragma once

#include "ButtonReference.h"

#include <QPointer>
#include <QQuickPaintedItem>
#include <QVariantAnimation>
#include <QtQml/qqmlregistration.h>

#include <array>

namespace md3e {

class ButtonInput;
class ButtonFocusRing;
class StateLayer;
class RippleEffect;

// Native background shared by button variants. All overlay geometry follows
// the painted radii, even during a shape transition or a simultaneous resize.
class ButtonSurface : public QQuickPaintedItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(QVariantMap border READ border NOTIFY borderChanged FINAL)
    Q_PROPERTY(qreal radius READ radius NOTIFY cornersChanged FINAL)
    Q_PROPERTY(qreal topLeftRadius READ topLeftRadius NOTIFY cornersChanged FINAL)
    Q_PROPERTY(qreal topRightRadius READ topRightRadius NOTIFY cornersChanged FINAL)
    Q_PROPERTY(qreal bottomRightRadius READ bottomRightRadius NOTIFY cornersChanged FINAL)
    Q_PROPERTY(qreal bottomLeftRadius READ bottomLeftRadius NOTIFY cornersChanged FINAL)
    Q_PROPERTY(QObject *tokens READ tokens NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal focusOutset READ focusOutset NOTIFY focusOutsetChanged FINAL)
    Q_PROPERTY(bool mirrored READ mirrored NOTIFY mirroredChanged FINAL)
    Q_PROPERTY(QVariant targetShape READ targetShape WRITE setTargetShape NOTIFY targetShapeChanged FINAL)
    Q_PROPERTY(QColor stateLayerColor READ stateLayerColor WRITE setStateLayerColor NOTIFY stateLayerColorChanged FINAL)
    Q_PROPERTY(QColor rippleColor READ rippleColor WRITE setRippleColor NOTIFY rippleColorChanged FINAL)
    Q_PROPERTY(QColor focusIndicatorColor READ focusIndicatorColor WRITE setFocusIndicatorColor NOTIFY focusIndicatorColorChanged FINAL)
    Q_PROPERTY(bool valid READ valid WRITE setValid NOTIFY validChanged FINAL)
    Q_PROPERTY(bool animateSurface READ animateSurface WRITE setAnimateSurface NOTIFY animateSurfaceChanged FINAL)

  public:
    explicit ButtonSurface(ButtonInput *control);
    void paint(QPainter *painter) override;
    void setReady(bool value);
    bool isReady() const { return m_ready; }
    QObject *tokens() const { return m_tokens; }
    void setTokens(QObject *tokens);
    void setShapeMotion(QObject *motion);
    void setTargetShape(const QVariant &value);
    QVariant targetShape() const { return m_shape.get(); }
    void setColor(const QColor &value);
    QColor color() const { return m_color; }
    void setBorder(qreal width, const QColor &color);
    void setBorderSpec(const QVariant &value, bool animate = false);
    QVariantMap border() const;
    const std::array<qreal, 4> &corners() const { return m_corners; }
    qreal radius() const;
    qreal topLeftRadius() const { return m_corners[0]; }
    qreal topRightRadius() const { return m_corners[1]; }
    qreal bottomRightRadius() const { return m_corners[2]; }
    qreal bottomLeftRadius() const { return m_corners[3]; }
    qreal focusOutset() const { return m_outset; }
    bool mirrored() const;
    QColor stateLayerColor() const;
    void setStateLayerColor(const QColor &color);
    QColor rippleColor() const;
    void setRippleColor(const QColor &color);
    QColor focusIndicatorColor() const;
    void setFocusIndicatorColor(const QColor &color);
    bool valid() const { return m_valid; }
    void setValid(bool value);
    bool animateSurface() const { return m_animate; }
    void setAnimateSurface(bool value);
    StateLayer *stateLayer() const { return m_state; }
    RippleEffect *ripple() const { return m_ripple; }

  signals:
    void colorChanged();
    void borderChanged();
    void cornersChanged();
    void tokensChanged();
    void focusOutsetChanged();
    void mirroredChanged();
    void targetShapeChanged();
    void stateLayerColorChanged();
    void rippleColorChanged();
    void focusIndicatorColorChanged();
    void validChanged();
    void animateSurfaceChanged();

  protected:
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private slots:
    void updateFocusRing();
    void resolveCorners();
    void resolveBorder();

  private:
    void applyColor(const QColor &color);
    void applyCorners(qreal progress);
    void applyBorder(qreal width, const QColor &color);
    void updateInteraction();
    void updateRipple();
    bool canAnimate() const;

    ButtonInput *const m_control;
    ButtonFocusRing *const m_focus;
    StateLayer *const m_state;
    RippleEffect *const m_ripple;
    QPointer<QObject> m_tokens;
    QPointer<QObject> m_motion;
    button::Spec m_shape;
    QColor m_color = Qt::transparent;
    QColor m_targetColor = Qt::transparent;
    button::Spec m_borderSpec;
    QColor m_borderColor = Qt::transparent;
    QColor m_targetBorderColor = Qt::transparent;
    qreal m_targetBorderWidth = 0;
    QColor m_focusColor;
    QColor m_resolvedFocusColor;
    qreal m_borderWidth = 0;
    qreal m_outset = 0;
    std::array<qreal, 4> m_from{}, m_to{}, m_corners{};
    QVariantAnimation m_cornerMotion;
    QVariantAnimation m_colorMotion;
    QVariantAnimation m_borderColorMotion;
    QVariantAnimation m_borderWidthMotion;
    bool m_animateBorder = false;
    bool m_ready = false;
    bool m_valid = true;
    bool m_animate = true;
};

} // namespace md3e
