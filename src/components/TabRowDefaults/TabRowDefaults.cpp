#include "TabRowDefaults.h"
#include "../Button/ButtonDrawing.h"
#include <QPainter>
#include <QQmlEngine>

namespace md3e {

// Expose a Component for explicit QML slot assignments. The row itself
// constructs its default indicator directly, including with no QML engine.
QQmlComponent *TabRowDefaults::primaryIndicator()
{
    if (!m_primary && qmlEngine(this)) {
        m_primary = new QQmlComponent(qmlEngine(this), this);
        m_primary->loadFromModule("MD3E.Components", "TabRowPrimaryIndicator");
    }
    return m_primary;
}

QQmlComponent *TabRowDefaults::secondaryIndicator()
{
    if (!m_secondary && qmlEngine(this)) {
        m_secondary = new QQmlComponent(qmlEngine(this), this);
        m_secondary->loadFromModule("MD3E.Components", "TabRowSecondaryIndicator");
    }
    return m_secondary;
}

TabIndicator::TabIndicator(bool primary, QQuickItem *parent) : QQuickPaintedItem(parent), m_primary(primary)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TabIndicator::refresh);
    connect(this, &TabIndicator::colorChanged, this, [this] { update(); });
    connect(this, &TabIndicator::radiusChanged, this, [this] { update(); });
    refresh();
}

void TabIndicator::setColor(QColor color)
{
    if (m_color.assign(color)) emit colorChanged();
}

void TabIndicator::setRadius(qreal value)
{
    if (m_radius.assign(value)) emit radiusChanged();
}

void TabIndicator::refresh()
{
    const auto *spec = Appearance::instance()->tabs();
    if (m_color.followsTheme() && m_color.update(spec->property("indicatorColor").value<QColor>()))
        emit colorChanged();
    if (m_primary && m_radius.followsTheme() && m_radius.update(spec->property("primaryIndicatorRadius").toReal()))
        emit radiusChanged();
    const auto h = spec->property(m_primary ? "primaryIndicatorHeight" : "secondaryIndicatorHeight").toReal();
    const auto w = m_primary ? spec->property("minIndicatorWidth").toReal() : 0;
    if (implicitHeight() == m_defaultHeight) setImplicitHeight(h);
    if (implicitWidth() == m_defaultWidth) setImplicitWidth(w);
    m_defaultHeight = h;
    m_defaultWidth = w;
}

void TabIndicator::paint(QPainter *painter)
{
    painter->setRenderHint(QPainter::Antialiasing);
    painter->fillPath(button::outline(boundingRect(), {radius(), radius(), 0, 0}), color());
}

} // namespace md3e
