#include "FabSurfaceBase.h"

#include "../Button/ButtonRow.h"
#include "../Button/ButtonStyle.h"
#include "../Button/ButtonSurface.h"
#include "../Button/SurfaceShadow.h"
#include "../FloatingActionButtonDefaults/FloatingActionButtonDefaults.h"

namespace md3e {

FabSurfaceBase::FabSurfaceBase(const char *tokenPath, QQuickItem *parent, bool extended)
    : ButtonInput(parent), m_tokenPath(tokenPath),
      m_content(extended ? new QQuickItem(this) : new ButtonRow(this, ButtonRow::Layout::Centered)),
      m_row(extended ? new ButtonRow(m_content) : static_cast<ButtonRow *>(m_content)),
      m_shadow(new SurfaceShadow(background()))
{
    background()->setReady(false);
    background()->setAnimateSurface(false);
    background()->setTokens(Appearance::instance()->fab());
    background()->setObjectName(extended ? QStringLiteral("extendedFabSurface") : QStringLiteral("fabSurface"));
    m_shadow->setObjectName(extended ? QStringLiteral("extendedFabShadow") : QStringLiteral("fabShadow"));
    connect(this, &ButtonInput::clicked, this, [this] { button::invoke(this, m_callback); });
    connect(this, &ButtonInput::hoveredChanged, this, &FabSurfaceBase::updateElevation);
    connect(this, &ButtonInput::visualFocusChanged, this, &FabSurfaceBase::updateElevation);
    connect(this, &ButtonInput::downChanged, this, &FabSurfaceBase::updateElevation);
    connect(this, &ButtonInput::mirroredChanged, this, [this] { m_row->setMirrored(mirrored()); });
    connect(background(), &ButtonSurface::targetShapeChanged, this, &FabSurfaceBase::shapeChanged);
    connect(background(), &ButtonSurface::colorChanged, this, &FabSurfaceBase::updateContentColor);
    connect(background(), &ButtonSurface::colorChanged, this, &FabSurfaceBase::containerColorChanged);
    connect(m_row, &ButtonRow::contentColorChanged, this, &FabSurfaceBase::contentColorChanged);
    connect(m_row, &ButtonRow::styledItemsChanged, this, &FabSurfaceBase::styledItemsChanged);
    connect(m_shadow, &SurfaceShadow::targetElevationChanged, this, &FabSurfaceBase::targetElevationChanged);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &FabSurfaceBase::refresh);
    setElevation(button::adopt(FloatingActionButtonDefaults::instance()->elevation(), this));
    refresh();
    background()->setReady(true);
}

void FabSurfaceBase::classBegin()
{
    ButtonInput::classBegin();
    m_row->setReady(false);
}

void FabSurfaceBase::componentComplete()
{
    m_row->setReady(true);
    ButtonInput::componentComplete();
}

void FabSurfaceBase::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    ButtonInput::geometryChange(geometry, previous);
    if (geometry.size() != previous.size())
        m_content->setSize(size());
}

QQmlListProperty<QObject> FabSurfaceBase::content() { return m_row->content(); }
QVariantList FabSurfaceBase::styledItems() const { return m_row->styledItems(); }
QVariant FabSurfaceBase::shape() const { return background()->targetShape(); }
QColor FabSurfaceBase::containerColor() const { return background()->color(); }
QColor FabSurfaceBase::contentColor() const { return m_row->contentColor(); }
qreal FabSurfaceBase::targetElevation() const { return m_shadow->targetElevation(); }

void FabSurfaceBase::setOnClick(const QJSValue &callback)
{
    if (m_callback.strictlyEquals(callback))
        return;
    m_callback = callback;
    emit onClickChanged();
}

void FabSurfaceBase::setShape(const QVariant &shape)
{
    m_customShape = true;
    background()->setTargetShape(shape);
}

void FabSurfaceBase::setContainerColor(const QColor &color)
{
    m_customContainer = true;
    background()->setColor(color);
}

void FabSurfaceBase::setContentColor(const QColor &color)
{
    m_customContent = true;
    applyContentColor(color);
}

void FabSurfaceBase::updateContentColor()
{
    if (!m_customContent)
        applyContentColor(FloatingActionButtonDefaults::instance()->contentColorFor(containerColor()));
}

void FabSurfaceBase::applyContentColor(const QColor &color)
{
    if (contentColor() == color)
        return;
    background()->setStateLayerColor(color);
    background()->setRippleColor(color);
    m_row->setContentColor(color);
}

void FabSurfaceBase::setElevation(FloatingActionButtonElevation *value)
{
    if (m_elevation == value)
        return;
    disconnect(m_elevationDestroyed);
    button::observe(m_elevation, value, {"defaultElevation", "pressedElevation", "focusedElevation", "hoveredElevation"},
                    this, SLOT(updateElevation()));
    m_elevation.set(this, value);
    if (value) {
        m_elevationDestroyed = connect(value, &QObject::destroyed, this, [this] {
            m_elevation.set(this, nullptr);
            updateElevation();
            emit elevationChanged();
        });
    }
    updateElevation();
    emit elevationChanged();
}

void FabSurfaceBase::updateElevation()
{
    m_shadow->setTargetElevation(m_elevation ? m_elevation->resolve(hovered(), visualFocus(), down()) : 0);
}

void FabSurfaceBase::refresh()
{
    m_token = Appearance::token(m_tokenPath).toMap();
    if (!m_customShape)
        background()->setTargetShape(m_token.value(QStringLiteral("radius")));
    if (!m_customContainer)
        background()->setColor(FloatingActionButtonDefaults::instance()->containerColor());
    updateContentColor();
    m_shadow->setTint(ThemeController::instance()->colors()->shadow());
    m_row->setMetrics(m_token.value(QStringLiteral("font")).value<QObject *>(),
                      m_token.value(QStringLiteral("icon")).toReal(), m_token.value(QStringLiteral("gap")).toReal());
    if (m_content == m_row) {
        const qreal side = m_token.value(QStringLiteral("height")).toReal();
        setImplicitSize(side, side);
        setLayoutMinimum({side, side});
    }
}

} // namespace md3e
