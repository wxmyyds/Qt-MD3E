#pragma once

#include <QColor>
#include <QQuickItem>
#include <QtQml/qqmlregistration.h>

#include <array>
#include <optional>

namespace md3e {

class StateLayerOverlay;

class StateLayer : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool hovered READ hovered WRITE setHovered NOTIFY hoveredChanged FINAL)
    Q_PROPERTY(bool focused READ focused WRITE setFocused NOTIFY focusedChanged FINAL)
    Q_PROPERTY(bool pressed READ pressed WRITE setPressed NOTIFY pressedChanged FINAL)
    Q_PROPERTY(bool dragged READ dragged WRITE setDragged NOTIFY draggedChanged FINAL)

    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(QColor hoverColor READ hoverColor WRITE setHoverColor NOTIFY hoverColorChanged FINAL)
    Q_PROPERTY(QColor focusColor READ focusColor WRITE setFocusColor NOTIFY focusColorChanged FINAL)
    Q_PROPERTY(QColor pressedColor READ pressedColor WRITE setPressedColor NOTIFY pressedColorChanged FINAL)
    Q_PROPERTY(QColor draggedColor READ draggedColor WRITE setDraggedColor NOTIFY draggedColorChanged FINAL)

    Q_PROPERTY(qreal hoverOpacity READ hoverOpacity WRITE setHoverOpacity NOTIFY hoverOpacityChanged FINAL)
    Q_PROPERTY(qreal focusOpacity READ focusOpacity WRITE setFocusOpacity NOTIFY focusOpacityChanged FINAL)
    Q_PROPERTY(qreal pressedOpacity READ pressedOpacity WRITE setPressedOpacity NOTIFY pressedOpacityChanged FINAL)
    Q_PROPERTY(qreal draggedOpacity READ draggedOpacity WRITE setDraggedOpacity NOTIFY draggedOpacityChanged FINAL)

    Q_PROPERTY(qreal layerRadius READ layerRadius WRITE setLayerRadius NOTIFY layerRadiusChanged FINAL)
    Q_PROPERTY(qreal leftRadius READ leftRadius WRITE setLeftRadius NOTIFY leftRadiusChanged FINAL)
    Q_PROPERTY(qreal rightRadius READ rightRadius WRITE setRightRadius NOTIFY rightRadiusChanged FINAL)
    Q_PROPERTY(qreal topLeftRadius READ topLeftRadius WRITE setTopLeftRadius NOTIFY topLeftRadiusChanged FINAL)
    Q_PROPERTY(qreal bottomLeftRadius READ bottomLeftRadius WRITE setBottomLeftRadius NOTIFY bottomLeftRadiusChanged FINAL)
    Q_PROPERTY(qreal topRightRadius READ topRightRadius WRITE setTopRightRadius NOTIFY topRightRadiusChanged FINAL)
    Q_PROPERTY(qreal bottomRightRadius READ bottomRightRadius WRITE setBottomRightRadius NOTIFY bottomRightRadiusChanged FINAL)

    Q_PROPERTY(QString activeState READ activeState NOTIFY activeStateChanged FINAL)
    Q_PROPERTY(bool active READ active NOTIFY activeChanged FINAL)
    Q_PROPERTY(QColor activeColor READ activeColor NOTIFY activeColorChanged FINAL)
    Q_PROPERTY(qreal activeOpacity READ activeOpacity NOTIFY activeOpacityChanged FINAL)

  public:
    explicit StateLayer(QQuickItem *parent = nullptr);

    bool hovered() const { return m_inputs[Hovered]; }
    void setHovered(bool value) { setInput(Hovered, value); }
    bool focused() const { return m_inputs[Focused]; }
    void setFocused(bool value) { setInput(Focused, value); }
    bool pressed() const { return m_inputs[Pressed]; }
    void setPressed(bool value) { setInput(Pressed, value); }
    bool dragged() const { return m_inputs[Dragged]; }
    void setDragged(bool value) { setInput(Dragged, value); }

    QColor color() const { return stateColor(None); }
    void setColor(const QColor &value) { setStateColor(None, value); }
    QColor hoverColor() const { return stateColor(Hovered); }
    void setHoverColor(const QColor &value) { setStateColor(Hovered, value); }
    QColor focusColor() const { return stateColor(Focused); }
    void setFocusColor(const QColor &value) { setStateColor(Focused, value); }
    QColor pressedColor() const { return stateColor(Pressed); }
    void setPressedColor(const QColor &value) { setStateColor(Pressed, value); }
    QColor draggedColor() const { return stateColor(Dragged); }
    void setDraggedColor(const QColor &value) { setStateColor(Dragged, value); }

    qreal hoverOpacity() const { return m_opacities[Hovered]; }
    void setHoverOpacity(qreal value) { setStateOpacity(Hovered, value); }
    qreal focusOpacity() const { return m_opacities[Focused]; }
    void setFocusOpacity(qreal value) { setStateOpacity(Focused, value); }
    qreal pressedOpacity() const { return m_opacities[Pressed]; }
    void setPressedOpacity(qreal value) { setStateOpacity(Pressed, value); }
    qreal draggedOpacity() const { return m_opacities[Dragged]; }
    void setDraggedOpacity(qreal value) { setStateOpacity(Dragged, value); }

    qreal layerRadius() const { return radius(Layer); }
    void setLayerRadius(qreal value) { setRadius(Layer, value); }
    qreal leftRadius() const { return radius(Left); }
    void setLeftRadius(qreal value) { setRadius(Left, value); }
    qreal rightRadius() const { return radius(Right); }
    void setRightRadius(qreal value) { setRadius(Right, value); }
    qreal topLeftRadius() const { return radius(TopLeft); }
    void setTopLeftRadius(qreal value) { setRadius(TopLeft, value); }
    qreal bottomLeftRadius() const { return radius(BottomLeft); }
    void setBottomLeftRadius(qreal value) { setRadius(BottomLeft, value); }
    qreal topRightRadius() const { return radius(TopRight); }
    void setTopRightRadius(qreal value) { setRadius(TopRight, value); }
    qreal bottomRightRadius() const { return radius(BottomRight); }
    void setBottomRightRadius(qreal value) { setRadius(BottomRight, value); }

    QString activeState() const;
    bool active() const { return m_state != None; }
    QColor activeColor() const { return stateColor(m_state); }
    qreal activeOpacity() const { return m_opacities[m_state]; }

  signals:
    void hoveredChanged();
    void focusedChanged();
    void pressedChanged();
    void draggedChanged();

    void colorChanged();
    void hoverColorChanged();
    void focusColorChanged();
    void pressedColorChanged();
    void draggedColorChanged();

    void hoverOpacityChanged();
    void focusOpacityChanged();
    void pressedOpacityChanged();
    void draggedOpacityChanged();

    void layerRadiusChanged();
    void leftRadiusChanged();
    void rightRadiusChanged();
    void topLeftRadiusChanged();
    void bottomLeftRadiusChanged();
    void topRightRadiusChanged();
    void bottomRightRadiusChanged();

    void activeStateChanged();
    void activeChanged();
    void activeColorChanged();
    void activeOpacityChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private:
    enum State { None, Hovered, Focused, Pressed, Dragged, StateCount };
    enum Radius { Layer, Left, Right, TopLeft, BottomLeft, TopRight, BottomRight, RadiusCount };

    void setInput(State state, bool value);
    void updateState();
    void animateOpacity(State previous);
    void setStateOpacity(State state, qreal value);
    void setStateColor(State state, const QColor &value);
    QColor stateColor(State state) const;
    void updateBaseColor(const QColor &value);
    void setRadius(Radius which, qreal value);
    qreal radius(Radius which) const;

    StateLayerOverlay *const m_overlay;
    QMetaObject::Connection m_paletteConnection;
    State m_state = None;
    std::array<bool, StateCount> m_inputs{};
    std::array<qreal, StateCount> m_opacities;
    std::array<QColor, StateCount> m_colors;
    std::array<std::optional<qreal>, RadiusCount> m_radii;
};

} // namespace md3e
