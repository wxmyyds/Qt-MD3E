#include "StateLayer.h"

#include "ThemeController.h"

#include <QAbstractAnimation>
#include <QPainter>
#include <QPainterPath>
#include <QQmlContext>
#include <QQmlProperty>
#include <QQuickWindow>
#include <QSGImageNode>

namespace md3e {

class StateLayerFade final : public QAbstractAnimation {
  public:
    explicit StateLayerFade(QQuickItem *fill) : QAbstractAnimation(fill), m_fill(fill) {}

    int duration() const override { return m_duration; }

    void run(qreal target, int duration)
    {
        m_from = m_fill->opacity();
        m_to = target;
        m_duration = duration;
        start();
    }

  private:
    void updateCurrentTime(int ms) override
    {
        // Preserve exact end values, including transitions from 1 to 0.1.
        m_fill->setOpacity(ms >= m_duration ? m_to : m_from + (m_to - m_from) * ms / m_duration);
    }

    QQuickItem *const m_fill;
    qreal m_from = 0;
    qreal m_to = 0;
    int m_duration = 0;
};

// Animate the fill, not the public item's opacity (which belongs to the host).
// The scene graph composites the cached shape; a fade does not repaint it.
class StateLayerOverlay final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(qreal radius READ radius NOTIFY radiusChanged)
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged)

  public:
    explicit StateLayerOverlay(StateLayer *layer) : QQuickItem(layer), m_layer(layer)
    {
        setOpacity(0);
        setFlag(ItemHasContents);
        connect(layer, &StateLayer::layerRadiusChanged, this, &StateLayerOverlay::radiusChanged);
        connect(layer, &StateLayer::activeColorChanged, this, &StateLayerOverlay::colorChanged);
    }

    qreal radius() const { return m_layer->layerRadius(); }
    QColor color() const { return m_layer->activeColor(); }

    void invalidateShape()
    {
        if (opacity() > 0)
            update();
    }

    void fadeTo(qreal target, int duration)
    {
        if (m_fade)
            m_fade->stop();
        if (duration == 0 || opacity() == target) {
            setOpacity(target);
            return;
        }
        if (!m_fade)
            m_fade = new StateLayerFade(this);
        m_fade->run(target, duration);
    }

  signals:
    void radiusChanged();
    void colorChanged();

  protected:
    void itemChange(ItemChange change, const ItemChangeData &data) override
    {
        QQuickItem::itemChange(change, data);
        if (change == ItemDevicePixelRatioHasChanged)
            invalidateShape();
        if (change == ItemOpacityHasChanged && (data.realValue > 0) != m_hasFill) {
            // Request synchronization on both edges, including release after a fade.
            m_hasFill = data.realValue > 0;
            update();
        }
    }

    QSGNode *updatePaintNode(QSGNode *old, UpdatePaintNodeData *) override
    {
        const qreal dpr = window()->effectiveDevicePixelRatio();
        const QSize pixels = (size() * dpr).toSize();
        if (!m_hasFill || pixels.isEmpty() || !color().alpha()) {
            delete old;
            return nullptr;
        }

        const QImage image = rasterize(pixels);
        QSGTexture *texture = image.isNull() ? nullptr : window()->createTextureFromImage(image);
        if (!texture) {
            delete old;
            return nullptr;
        }
        auto *node = static_cast<QSGImageNode *>(old);
        if (!node) {
            node = window()->createImageNode();
            node->setOwnsTexture(true);
            node->setFiltering(QSGTexture::Linear);
        }
        node->setTexture(texture);
        node->setRect(boundingRect());
        return node;
    }

  private:
    QImage rasterize(const QSize &pixels) const
    {
        const qreal limit = qMin(width(), height()) / 2;
        const auto corner = [this, limit](qreal r) {
            return qBound<qreal>(0, r < 0 ? radius() : r, limit);
        };
        const qreal tl = corner(m_layer->topLeftRadius());
        const qreal tr = corner(m_layer->topRightRadius());
        const qreal br = corner(m_layer->bottomRightRadius());
        const qreal bl = corner(m_layer->bottomLeftRadius());
        if (tl == 0 && tr == 0 && br == 0 && bl == 0) {
            QImage solid(1, 1, QImage::Format_ARGB32_Premultiplied);
            solid.fill(color());
            return solid;
        }

        QPainterPath path;
        path.moveTo(tl, 0);
        path.lineTo(width() - tr, 0);
        if (tr > 0)
            path.arcTo(width() - 2 * tr, 0, 2 * tr, 2 * tr, 90, -90);
        path.lineTo(width(), height() - br);
        if (br > 0)
            path.arcTo(width() - 2 * br, height() - 2 * br, 2 * br, 2 * br, 0, -90);
        path.lineTo(bl, height());
        if (bl > 0)
            path.arcTo(0, height() - 2 * bl, 2 * bl, 2 * bl, -90, -90);
        path.lineTo(0, tl);
        if (tl > 0)
            path.arcTo(0, 0, 2 * tl, 2 * tl, 180, -90);
        path.closeSubpath();

        QImage image(pixels, QImage::Format_ARGB32_Premultiplied);
        if (image.isNull())
            return {};
        image.fill(Qt::transparent);
        QPainter painter(&image);
        painter.scale(pixels.width() / width(), pixels.height() / height());
        painter.setRenderHint(QPainter::Antialiasing);
        painter.fillPath(path, color());
        painter.end();
        return image;
    }

    bool m_hasFill = false;
    StateLayer *const m_layer;
    StateLayerFade *m_fade = nullptr;
};

StateLayer::StateLayer(QQuickItem *parent)
    : QQuickItem(parent), m_overlay(new StateLayerOverlay(this)),
      m_opacities{0, InteractionTokens::hoverStateLayerOpacity(), InteractionTokens::focusStateLayerOpacity(),
                  InteractionTokens::pressedStateLayerOpacity(), InteractionTokens::draggedStateLayerOpacity()}
{
    auto *palette = ThemeController::instance()->colors();
    m_colors[None] = palette->onSurface();
    m_paletteConnection = connect(palette, &ColorPalette::roleValueChanged, this, [this, palette] {
        updateBaseColor(palette->onSurface());
    });
    connect(this, &QQuickItem::enabledChanged, this, &StateLayer::updateState);
}

void StateLayer::componentComplete()
{
    QQuickItem::componentComplete();
    // Native items have no accessible role. Also exclude the attached object
    // created by a QML host from its accessibility tree.
    QQmlProperty::write(this, QStringLiteral("Accessible.ignored"), true, qmlContext(this));
}

void StateLayer::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        m_overlay->setSize(geometry.size());
}

QString StateLayer::activeState() const
{
    static const QString names[] = {QStringLiteral("none"), QStringLiteral("hovered"), QStringLiteral("focused"),
                                    QStringLiteral("pressed"), QStringLiteral("dragged")};
    return names[m_state];
}

void StateLayer::setInput(State state, bool value)
{
    if (m_inputs[state] == value)
        return;
    m_inputs[state] = value;
    updateState();
    static constexpr auto changed = std::array{&StateLayer::hoveredChanged, &StateLayer::focusedChanged,
                                               &StateLayer::pressedChanged, &StateLayer::draggedChanged};
    emit (this->*changed[state - 1])();
}

void StateLayer::updateState()
{
    const State next = !isEnabled() ? None : dragged() ? Dragged : pressed() ? Pressed
        : focused() ? Focused : hovered() ? Hovered : None;
    const State previous = m_state;
    const QColor oldColor = activeColor();
    const qreal oldOpacity = activeOpacity();
    m_state = next;
    if (!isEnabled()) {
        // Even an already inactive layer may still be fading out.
        m_overlay->fadeTo(0, 0);
    } else if (activeOpacity() != oldOpacity) {
        animateOpacity(previous);
    }
    if (next == previous)
        return;
    if (oldColor != activeColor()) {
        m_overlay->invalidateShape();
        emit activeColorChanged();
    }
    if (activeOpacity() != oldOpacity)
        emit activeOpacityChanged();
    if ((previous == None) != (next == None))
        emit activeChanged();
    emit activeStateChanged();
}

void StateLayer::animateOpacity(State previous)
{
    const int exit = previous == Dragged ? InteractionTokens::draggedStateLayerFadeOutDuration()
                                         : InteractionTokens::stateLayerFadeOutDuration();
    static constexpr int durations[] = {0, InteractionTokens::hoverStateLayerDuration(),
        InteractionTokens::focusStateLayerDuration(), InteractionTokens::pressedStateLayerDuration(),
        InteractionTokens::draggedStateLayerDuration()};
    m_overlay->fadeTo(activeOpacity(), active() ? durations[m_state] : exit);
}

void StateLayer::setStateOpacity(State state, qreal value)
{
    if (m_opacities[state] == value)
        return;
    m_opacities[state] = value;
    if (state == m_state) {
        animateOpacity(state);
        emit activeOpacityChanged();
    }
    static constexpr auto changed = std::array{&StateLayer::hoverOpacityChanged, &StateLayer::focusOpacityChanged,
                                               &StateLayer::pressedOpacityChanged, &StateLayer::draggedOpacityChanged};
    emit (this->*changed[state - 1])();
}

QColor StateLayer::stateColor(State state) const
{
    return m_colors[state].isValid() ? m_colors[state] : m_colors[None];
}

void StateLayer::setStateColor(State state, const QColor &value)
{
    if (state == None) {
        if (m_paletteConnection)
            disconnect(m_paletteConnection);
        updateBaseColor(value);
        return;
    }
    const QColor before = stateColor(state);
    m_colors[state] = value;
    if (before == stateColor(state))
        return;
    if (state == m_state) {
        m_overlay->invalidateShape();
        emit activeColorChanged();
    }
    static constexpr auto changed = std::array{&StateLayer::hoverColorChanged, &StateLayer::focusColorChanged,
                                               &StateLayer::pressedColorChanged, &StateLayer::draggedColorChanged};
    emit (this->*changed[state - 1])();
}

void StateLayer::updateBaseColor(const QColor &value)
{
    if (m_colors[None] == value)
        return;
    m_colors[None] = value;
    if (!active() || !m_colors[m_state].isValid()) {
        m_overlay->invalidateShape();
        emit activeColorChanged();
    }
    if (!m_colors[Hovered].isValid()) emit hoverColorChanged();
    if (!m_colors[Focused].isValid()) emit focusColorChanged();
    if (!m_colors[Pressed].isValid()) emit pressedColorChanged();
    if (!m_colors[Dragged].isValid()) emit draggedColorChanged();
    emit colorChanged();
}

qreal StateLayer::radius(Radius which) const
{
    if (m_radii[which])
        return *m_radii[which];
    switch (which) {
    case TopLeft:
    case BottomLeft: return leftRadius();
    case TopRight:
    case BottomRight: return rightRadius();
    case Left:
    case Right: return layerRadius();
    default: return 0;
    }
}

void StateLayer::setRadius(Radius which, qreal value)
{
    if (m_radii[which] == value)
        return;
    const std::array before{layerRadius(), leftRadius(), rightRadius(), topLeftRadius(),
                            bottomLeftRadius(), topRightRadius(), bottomRightRadius()};
    m_radii[which] = value;
    m_overlay->invalidateShape();
    static constexpr auto changed = std::array{&StateLayer::layerRadiusChanged, &StateLayer::leftRadiusChanged,
        &StateLayer::rightRadiusChanged, &StateLayer::topLeftRadiusChanged, &StateLayer::bottomLeftRadiusChanged,
        &StateLayer::topRightRadiusChanged, &StateLayer::bottomRightRadiusChanged};
    for (int i = which; i < RadiusCount; ++i) {
        if (before[i] != radius(Radius(i)))
            emit (this->*changed[i])();
    }
}

} // namespace md3e

#include "StateLayer.moc"
