#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

// Immutable interaction defaults, shared by native items and Appearance.interaction.
class InteractionTokens : public QObject {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(int rippleFadeInDuration READ rippleFadeInDuration CONSTANT)
    Q_PROPERTY(int rippleExpandDuration READ rippleExpandDuration CONSTANT)
    Q_PROPERTY(int rippleFadeOutDuration READ rippleFadeOutDuration CONSTANT)
    Q_PROPERTY(qreal rippleOpacity READ rippleOpacity CONSTANT)
    Q_PROPERTY(qreal rippleStartRadiusFactor READ rippleStartRadiusFactor CONSTANT)
    Q_PROPERTY(qreal rippleRadiusPadding READ rippleRadiusPadding CONSTANT)
    Q_PROPERTY(int hoverStateLayerDuration READ hoverStateLayerDuration CONSTANT)
    Q_PROPERTY(int focusStateLayerDuration READ focusStateLayerDuration CONSTANT)
    Q_PROPERTY(int pressedStateLayerDuration READ pressedStateLayerDuration CONSTANT)
    Q_PROPERTY(int draggedStateLayerDuration READ draggedStateLayerDuration CONSTANT)
    Q_PROPERTY(int draggedStateLayerFadeOutDuration READ draggedStateLayerFadeOutDuration CONSTANT)
    Q_PROPERTY(int stateLayerFadeOutDuration READ stateLayerFadeOutDuration CONSTANT)
    Q_PROPERTY(qreal hoverStateLayerOpacity READ hoverStateLayerOpacity CONSTANT)
    Q_PROPERTY(qreal focusStateLayerOpacity READ focusStateLayerOpacity CONSTANT)
    Q_PROPERTY(qreal pressedStateLayerOpacity READ pressedStateLayerOpacity CONSTANT)
    Q_PROPERTY(qreal draggedStateLayerOpacity READ draggedStateLayerOpacity CONSTANT)

  public:
    static constexpr int rippleFadeInDuration() { return 75; }
    static constexpr int rippleExpandDuration() { return 225; }
    static constexpr int rippleFadeOutDuration() { return 150; }
    static constexpr qreal rippleOpacity() { return pressedStateLayerOpacity(); }
    static constexpr qreal rippleStartRadiusFactor() { return 0.30; }
    static constexpr qreal rippleRadiusPadding() { return 10; }
    static constexpr int hoverStateLayerDuration() { return 15; }
    static constexpr int focusStateLayerDuration() { return 45; }
    static constexpr int pressedStateLayerDuration() { return 15; }
    static constexpr int draggedStateLayerDuration() { return 45; }
    static constexpr int draggedStateLayerFadeOutDuration() { return 150; }
    static constexpr int stateLayerFadeOutDuration() { return 15; }
    static constexpr qreal hoverStateLayerOpacity() { return 0.08; }
    static constexpr qreal focusStateLayerOpacity() { return 0.10; }
    static constexpr qreal pressedStateLayerOpacity() { return 0.10; }
    static constexpr qreal draggedStateLayerOpacity() { return 0.16; }
};

} // namespace md3e
