#include "DropdownMenuGroup.h"
#include "../Button/ButtonStyle.h"
#include <QScopedValueRollback>

namespace md3e {
using namespace message;

DropdownMenuGroup::DropdownMenuGroup(QQuickItem *parent)
    : QQuickItem(parent), m_surface(new Surface(this, QStringLiteral("dropdownMenuGroupSurface"))),
      m_column(new Column(this)), m_direction(new Direction(this))
{
    m_surface->setZ(-1);
    m_border.update({});
    connect(this, &DropdownMenuGroup::borderChanged, this, &DropdownMenuGroup::refresh);
    connect(this, &DropdownMenuGroup::contentPaddingChanged, this, &DropdownMenuGroup::refresh);
    setAcceptHoverEvents(true);
    connect(m_column, &Column::invalidated, this, &DropdownMenuGroup::refresh);
    connect(this, &QQuickItem::visibleChanged, this, [this] {
        if (!isVisible())
            m_visited = m_hovered = false;
        refresh();
    });
    connect(this, &QQuickItem::parentChanged, this, &DropdownMenuGroup::refresh);
    connect(m_direction, &Direction::changed, this, &DropdownMenuGroup::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &DropdownMenuGroup::refresh);
    refresh();
}

DropdownMenuGroup::~DropdownMenuGroup()
{
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_column, nullptr, this, nullptr);
}

void DropdownMenuGroup::setShapes(MenuGroupShapes *shapes)
{
    if (m_shapes == shapes)
        return;
    if (m_shapes)
        disconnect(m_shapes, nullptr, this, nullptr);
    m_shapes.set(this, shapes);
    observe(shapes, this, "refresh()");
    refresh();
    emit shapesChanged();
}

void DropdownMenuGroup::setInteractionSource(QObject *source)
{
    if (m_interactionSource == source)
        return;
    if (m_interactionSource)
        m_interactionSource->setProperty("hovered", false);
    m_interactionSource = source;
    refresh();
    emit interactionSourceChanged();
}

void DropdownMenuGroup::componentComplete()
{
    QQuickItem::componentComplete();
    m_direction->bind();
    attached(this, "Layout.fillWidth", true);
    refresh();
}

void DropdownMenuGroup::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (now.size() != old.size())
        refresh();
}

void DropdownMenuGroup::hoverEnterEvent(QHoverEvent *) { m_hovered = m_visited = true; refresh(); }
void DropdownMenuGroup::hoverLeaveEvent(QHoverEvent *) { m_hovered = false; refresh(); }

void DropdownMenuGroup::refresh()
{
    if (m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    const auto pad = metric("menu.groupPadding");
    const QVariantMap padding{{QStringLiteral("top"), pad}, {QStringLiteral("bottom"), pad},
                              {QStringLiteral("start"), 0}, {QStringLiteral("end"), 0}};
    if (m_contentPadding.followsTheme() && m_contentPadding.update(padding))
        emit contentPaddingChanged();
    if (!m_containerColorSet && m_containerColor != palette()->surfaceContainerLow()) {
        m_containerColor = palette()->surfaceContainerLow();
        emit containerColorChanged();
    }
    if (!m_tonalElevationSet && m_tonalElevation != metric("elevation.level0")) {
        m_tonalElevation = metric("elevation.level0");
        emit tonalElevationChanged();
    }
    if (!m_shadowElevationSet && m_shadowElevation != metric("elevation.level2")) {
        m_shadowElevation = metric("elevation.level2");
        emit shadowElevationChanged();
    }
    if (!isComponentComplete())
        return;
    Viewport *view = nullptr;
    for (auto *node = parentItem(); node && !view; node = node->parentItem())
        view = qobject_cast<Viewport *>(node);
    if (m_view != view) {
        if (m_view)
            disconnect(m_view, nullptr, this, nullptr);
        m_view = view;
        if (view)
            connect(view, &Viewport::extentChanged, this, &DropdownMenuGroup::refresh);
    }
    if (m_interactionSource)
        m_interactionSource->setProperty("hovered", m_hovered);
    const auto margins = button::padding(button::value(contentPadding()));
    const auto horizontal = margins.left() + margins.right();
    m_column->setPosition({m_direction->rtl() ? margins.right() : margins.left(), margins.top()});
    m_column->arrange(qMax<qreal>(0, width() - horizontal));
    setImplicitSize(m_column->implicitWidth() + horizontal, m_column->implicitHeight() + margins.top() + margins.bottom());
    const bool fixed = view && view->interactive() && height() == view->contentHeight();
    m_surface->setParentItem(fixed ? view->parentItem() : this);
    m_surface->setSize(fixed ? view->size() : size());
    m_surface->setFill(m_containerColor, m_tonalElevation, m_shadowElevation, palette()->shadow());
    m_surface->setBorder(border());
    if (m_shapes) {
        const auto shape = m_shapes->property(m_visited && !m_hovered ? "inactiveShape" : "shape");
        auto radii = corners(shape, m_direction->rtl());
        for (auto &radius : radii)
            radius = qBound<qreal>(0, radius, qMax<qreal>(0, qMin(width(), height()) / 2));
        m_surface->setCorners(radii, m_visited);
    }
}
} // namespace md3e
