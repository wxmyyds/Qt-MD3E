#include "ToolbarFab.h"
#include "../Button/ButtonSurface.h"
#include "../Button/SurfaceShadow.h"
#include "Appearance.h"

#include <QQmlContext>
#include <QQmlInfo>
#include <QQmlProperty>

namespace md3e {

void ToolbarFabHost::setProgress(qreal progress)
{
    if (m_progress == progress)
        return;
    m_progress = progress;
    emit progressChanged();
}

void ToolbarFabIcon::setIconSize(qreal size)
{
    if (m_iconSize == size)
        return;
    m_iconSize = size;
    emit iconSizeChanged();
}

ToolbarFab::ToolbarFab(bool vibrant, QQuickItem *parent)
    : ButtonInput(parent), m_icon(new ToolbarFabIcon(this)), m_shadow(new SurfaceShadow(background())),
      m_vibrant(vibrant)
{
    background()->setObjectName(QStringLiteral("toolbarFabSurface"));
    background()->setTokens(Appearance::instance()->toolbar());
    background()->setAnimateSurface(false);
    m_shadow->setObjectName(QStringLiteral("toolbarFabShadow"));
    connect(m_shadow, &SurfaceShadow::targetElevationChanged, this, &ToolbarFab::elevationChanged);
    connect(this, &ButtonInput::clicked, this, [this] {
        if (!m_onClick.isCallable())
            return;
        const auto result = m_onClick.call();
        if (result.isError())
            qmlWarning(this) << result.toString();
    });
    connect(this, &QQuickItem::parentChanged, this, &ToolbarFab::attachHost);
    connect(this, &QQuickItem::enabledChanged, this, &ToolbarFab::refresh);
    connect(this, &ButtonInput::hoveredChanged, this, &ToolbarFab::refresh);
    connect(this, &ButtonInput::downChanged, this, &ToolbarFab::refresh);
    connect(this, &ButtonInput::visualFocusChanged, this, &ToolbarFab::refresh);
    connect(m_icon, &ComponentSlot::itemChanged, this, &ToolbarFab::styleIcon);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ToolbarFab::refresh);
    attachHost();
}

void ToolbarFab::attachHost()
{
    disconnect(m_progressConnection);
    if (auto *host = qobject_cast<ToolbarFabHost *>(parentItem()))
        m_progressConnection = connect(host, &ToolbarFabHost::progressChanged, this, &ToolbarFab::refresh);
    refresh();
}

void ToolbarFab::componentComplete()
{
    ButtonInput::componentComplete();
    m_icon->setSource(m_content);
    refresh();
}

void ToolbarFab::geometryChange(const QRectF &rect, const QRectF &previous)
{
    ButtonInput::geometryChange(rect, previous);
    if (rect.size() != previous.size())
        m_icon->fit(rect.size());
}

void ToolbarFab::setOnClick(const QJSValue &callback)
{
    if (m_onClick.strictlyEquals(callback))
        return;
    m_onClick = callback;
    emit onClickChanged();
}

void ToolbarFab::setContent(QQmlComponent *component)
{
    if (m_content == component)
        return;
    m_content = component;
    if (isComponentComplete())
        m_icon->setSource(component);
    emit contentChanged();
}

void ToolbarFab::setShape(qreal radius)
{
    m_customShape = true;
    if (m_shape == radius)
        return;
    m_shape = radius;
    refresh();
    emit shapeChanged();
}

void ToolbarFab::setContainerColor(const QColor &color)
{
    m_customContainer = true;
    if (m_container == color)
        return;
    m_container = color;
    refresh();
    emit containerColorChanged();
}

void ToolbarFab::setContentColor(const QColor &color)
{
    m_customContent = true;
    if (m_contentColor == color)
        return;
    m_contentColor = color;
    refresh();
    emit contentColorChanged();
}

qreal ToolbarFab::elevation() const { return m_shadow->targetElevation(); }

void ToolbarFab::refresh()
{
    auto *spec = Appearance::instance()->toolbar();
    // QQuickItem can detach children after the host's derived destructor ran.
    const auto *host = qobject_cast<ToolbarFabHost *>(parentItem());
    const qreal fraction = host ? host->progress() : 1;
    const auto interpolate = [spec, fraction](const char *normal, const char *medium) {
        const qreal start = spec->property(normal).toReal();
        return start + (1 - fraction) * (spec->property(medium).toReal() - start);
    };
    const qreal side = interpolate("fabSize", "mediumFabSize");
    setImplicitSize(side, side);
    const auto radius = interpolate("fabRadius", "mediumFabRadius");
    if (!m_customShape && m_shape != radius) {
        m_shape = radius;
        emit shapeChanged();
    }
    const auto container = spec->property(m_vibrant ? "vibrantFabContainerColor" : "standardFabContainerColor").value<QColor>();
    const auto content = spec->property(m_vibrant ? "vibrantFabContentColor" : "standardFabContentColor").value<QColor>();
    if (!m_customContainer && m_container != container) {
        m_container = container;
        emit containerColorChanged();
    }
    if (!m_customContent && m_contentColor != content) {
        m_contentColor = content;
        emit contentColorChanged();
    }
    auto fill = m_container, ink = m_contentColor;
    if (!isEnabled()) {
        fill = ink = spec->property("disabledColor").value<QColor>();
        fill.setAlphaF(fill.alphaF() * spec->property("disabledContainerOpacity").toReal());
        ink.setAlphaF(ink.alphaF() * spec->property("disabledOpacity").toReal());
    }
    background()->setTargetShape(m_shape);
    background()->setColor(fill);
    background()->setStateLayerColor(ink);
    background()->setRippleColor(ink);
    background()->setFocusIndicatorColor(spec->property("focusColor").value<QColor>());
    const auto elevation = hovered() && !down() && !visualFocus()
        ? interpolate("fabHoverElevation", "mediumFabHoverElevation") : interpolate("fabElevation", "mediumFabElevation");
    m_shadow->setTint(spec->property("shadowColor").value<QColor>());
    m_shadow->setTargetElevation(isEnabled() ? elevation : 0);
    m_icon->setContentColor(ink);
    m_icon->setIconSize(interpolate("fabIcon", "mediumFabIcon"));
    styleIcon();
}

void ToolbarFab::styleIcon()
{
    auto *item = m_icon->item();
    if (!item)
        return;
    if (item->property("opticalSize").isValid() && item->property("iconSize").isValid()) {
        item->setProperty("color", m_icon->contentColor());
        item->setProperty("iconSize", m_icon->iconSize());
    }
    if (auto *context = qmlContext(item); context && context->isValid())
        QQmlProperty::write(item, QStringLiteral("Accessible.ignored"), true, context);
}

} // namespace md3e
