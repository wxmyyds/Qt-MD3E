#include "DividerLine.h"
#include "../Badge/BarSurface.h"
#include "Appearance.h"

#include <QQmlContext>
#include <QQmlProperty>

namespace md3e {

DividerLine::DividerLine(Qt::Orientation orientation, QQuickItem *parent)
    : QQuickItem(parent), m_line(new BarSurface(this)), m_horizontal(orientation == Qt::Horizontal)
{
    connect(m_line, &BarSurface::colorChanged, this, &DividerLine::colorChanged);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &DividerLine::refresh);
    connect(this, &QQuickItem::parentChanged, this, &DividerLine::updateParent);
    updateParent(parent);
    refresh();
}

void DividerLine::setThickness(qreal thickness)
{
    m_customThickness = true;
    if (m_thickness == thickness)
        return;
    m_thickness = thickness;
    measure();
    emit thicknessChanged();
}

QColor DividerLine::color() const { return m_line->color(); }

void DividerLine::setColor(const QColor &color)
{
    m_customColor = true;
    m_line->setColor(color);
}

void DividerLine::refresh()
{
    if (!m_customColor)
        m_line->setColor(Appearance::token("divider.color").value<QColor>());
    const auto weight = Appearance::token("divider.thickness").toReal();
    if (!m_customThickness && m_thickness != weight) {
        m_thickness = weight;
        measure();
        emit thicknessChanged();
    }
}

void DividerLine::componentComplete()
{
    QQuickItem::componentComplete();
    auto *context = qmlContext(this);
    if (m_horizontal)
        QQmlProperty::write(this, QStringLiteral("Layout.preferredWidth"), 0, context);
    QQmlProperty::write(this, m_horizontal ? QStringLiteral("Layout.fillWidth") : QStringLiteral("Layout.fillHeight"), true, context);
    QQmlProperty::write(this, QStringLiteral("Accessible.ignored"), true, context);
    measure();
}

void DividerLine::updateParent(QQuickItem *parent)
{
    disconnect(m_parentSize);
    if (parent)
        m_parentSize = connect(parent, m_horizontal ? &QQuickItem::widthChanged : &QQuickItem::heightChanged,
                               this, &DividerLine::measure);
    measure();
}

void DividerLine::measure()
{
    const auto weight = qIsFinite(m_thickness) ? qMax<qreal>(0, m_thickness) : 0;
    const auto parentSize = parentItem() ? parentItem()->size() : QSizeF(0, 0);
    setImplicitSize(m_horizontal ? parentSize.width() : weight, m_horizontal ? weight : parentSize.height());
    layout();
}

void DividerLine::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        layout();
}

void DividerLine::layout()
{
    const auto w = m_horizontal ? qMax<qreal>(0, width()) : implicitWidth();
    const auto h = m_horizontal ? implicitHeight() : qMax<qreal>(0, height());
    m_line->setVisible(w > 0 && h > 0);
    m_line->setSize({w, h});
    m_line->setPosition({(width() - w) / 2, (height() - h) / 2});
}

} // namespace md3e
