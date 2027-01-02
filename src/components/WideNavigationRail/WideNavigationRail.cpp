#include "WideNavigationRail.h"
#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonStyle.h"
#include "../ShortNavigationBar/ShortNavigationBar.h"
#include <QKeyEvent>
#include <QQuickWindow>
#include <QScopedValueRollback>

namespace md3e {
using namespace message;

void RailSpec::observe(QObject *owner)
{
    button::clearConnections(m_links);
    auto *object = get().value<QObject *>();
    if (!object)
        return;
    const auto *meta = object->metaObject();
    const auto slot = owner->metaObject()->method(owner->metaObject()->indexOfSlot("refresh()"));
    for (int i = QObject::staticMetaObject.propertyCount(); i < meta->propertyCount(); ++i) {
        const auto property = meta->property(i);
        if (property.hasNotifySignal())
            m_links << QObject::connect(object, property.notifySignal(), owner, slot);
    }
}

class RailPanel final : public QQuickItem {
  public:
    explicit RailPanel(QQuickItem *parent) : QQuickItem(parent)
    {
        setFlag(ItemIsFocusScope);
        setClip(true);
    }
    Column *column = nullptr;
  protected:
    void keyPressEvent(QKeyEvent *event) override
    {
        if ((event->key() == Qt::Key_Up || event->key() == Qt::Key_Down)
            && moveFocus(column, "_isWideRailItem", event->key() == Qt::Key_Down)) {
            event->accept();
            return;
        }
        QQuickItem::keyPressEvent(event);
    }
};

RailBase::RailBase(QQuickItem *parent)
    : QQuickItem(parent), m_direction(new Direction(this)), m_panel(new RailPanel(this)),
      m_column(new Column(nullptr)), m_surface(new Surface(m_panel, QStringLiteral("wideRailSurface"))),
      m_headerSlot(new ComponentSlot(m_panel)), m_view(new Viewport(m_panel, false)),
      m_state(new WideNavigationRailState(this)), m_colors(this, new WideNavigationRailColors(this))
{
    m_headerSlot->setObjectName(QStringLiteral("wideRailHeader"));
    m_column->setParent(m_view->contentItem());
    m_column->setParentItem(m_view->contentItem());
    static_cast<RailPanel *>(m_panel)->column = m_column;
    connect(this, &RailBase::contentPaddingChanged, this, &RailBase::refresh);
    observe(m_state, this, "refresh()");
    observe(m_colors, this, "refresh()");
    connect(m_direction, &Direction::changed, this, &RailBase::refresh);
    connect(m_column, &Column::invalidated, this, &RailBase::refresh);
    connect(m_headerSlot, &ComponentSlot::itemChanged, this, [this] {
        if (auto *header = m_headerSlot->item())
            connect(header, &QQuickItem::implicitWidthChanged, this, &RailBase::refresh);
        refresh();
    });
    connect(m_headerSlot, &QQuickItem::widthChanged, this, &RailBase::refresh);
    connect(m_headerSlot, &QQuickItem::heightChanged, this, &RailBase::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &RailBase::refresh);
}

RailBase::~RailBase()
{
    // Detaching the panel changes effective visibility throughout the column.
    // Stop layout before QQuickItem starts dismantling the visual hierarchy.
    disconnect(m_column, nullptr, this, nullptr);
    disconnect(m_headerSlot, nullptr, this, nullptr);
    if (auto *header = m_headerSlot->item())
        disconnect(header, nullptr, this, nullptr);
    disconnect(this, nullptr, this, nullptr);
}

void RailBase::componentComplete()
{
    QQuickItem::componentComplete();
    m_direction->bind();
    attached(this, "LayoutMirroring.childrenInherit", true);
    attached(this, "Layout.fillHeight", true);
    attached(m_panel, "Accessible.role", int(QAccessible::ToolBar), this);
    attached(m_panel, "LayoutMirroring.childrenInherit", true, this);
    refresh();
}

void RailBase::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (now.size() != old.size())
        refresh();
}

void RailBase::setState(WideNavigationRailState *state)
{
    if (state == m_state)
        return;
    if (m_state)
        disconnect(m_state, nullptr, this, nullptr);
    m_state = state;
    observe(state, this, "refresh()");
    if (state)
        connect(state, &QObject::destroyed, this, [this] { refresh(); emit stateChanged(); });
    refresh();
    emit stateChanged();
}

void RailBase::setColors(WideNavigationRailColors *colors)
{
    if (colors == m_colors)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, colors);
    observe(colors, this, "refresh()");
    refresh();
    emit colorsChanged();
}

void RailBase::refresh()
{
    if (m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    const QVariantMap padding{{QStringLiteral("start"), 0}, {QStringLiteral("end"), 0},
                              {QStringLiteral("top"), metric("navigationRail.topSpace")}, {QStringLiteral("bottom"), 0}};
    if (m_contentPadding.followsTheme() && m_contentPadding.update(padding))
        emit contentPaddingChanged();
    if (!isComponentComplete() || !m_colors)
        return;
    arrange();
    attached(this, "Layout.preferredWidth", implicitWidth());
}

void RailBase::layoutPanel(const QVariant &shape, PanelMode mode, qreal extra)
{
    const bool modal = mode == PanelMode::Modal;
    const bool rtl = m_direction->rtl();
    attached(m_panel, "LayoutMirroring.enabled", rtl, this);
    m_headerSlot->setContentColor(modal ? m_colors->modalContentColor() : m_colors->contentColor());
    m_headerSlot->setSource(m_header);
    const qreal edge = metric("navigationRail.edgeInset");
    const auto *header = m_headerSlot->item();
    const qreal headerHeight = header ? m_headerSlot->height() + metric("navigationRail.headerSpace") : 0;
    const qreal headerWidth = header && header->implicitWidth() > 0 ? header->implicitWidth() : m_headerSlot->width();
    const qreal spacing = expanded() ? 0 : metric("navigationRail.itemSpacing");
    m_column->arrange(m_view->width(), spacing, true);
    const qreal collapsed = metric("navigationRail.collapsedWidth");
    const qreal natural = qMax(m_column->implicitWidth(), headerWidth + 2 * edge);
    const qreal wide = qBound(metric("navigationRail.minimumWidth"), natural, metric("navigationRail.maximumWidth"));
    const qreal target = qRound(collapsed + progress() * (wide - collapsed));
    const auto padding = contentPadding();
    const auto topPadding = field(padding, "top"), bottomPadding = field(padding, "bottom");
    const qreal top = (topPadding.isValid() ? topPadding.toReal() : metric("navigationRail.topSpace")) + extra;
    const qreal bottom = bottomPadding.isValid() ? bottomPadding.toReal() : 0;
    const qreal implicit = qMax<qreal>(360, top + headerHeight + m_column->implicitHeight() + bottom);
    setImplicitHeight(implicit);
    if (mode == PanelMode::Standard)
        setImplicitWidth(target);
    const qreal w = modal ? target : width();
    const qreal h = modal ? window()->height() : height();
    m_panel->setImplicitWidth(target);
    m_panel->setImplicitHeight(implicit);
    m_panel->setSize({w, h});
    m_surface->setSize({w, h});
    m_surface->setFill(modal ? m_colors->modalContainerColor() : m_colors->containerColor());
    auto radii = corners(shape, rtl);
    const std::array<const char *, 4> absolute{"topLeft", "topRight", "bottomRight", "bottomLeft"};
    const std::array<const char *, 4> logical{"topStart", "topEnd", "bottomEnd", "bottomStart"};
    for (size_t i = 0; i < radii.size(); ++i) {
        if (field(shape, absolute[i]).isValid() && !field(shape, logical[rtl ? i ^ 1 : i]).isValid())
            radii[i] = field(shape, absolute[i]).toReal();
        radii[i] = qBound<qreal>(0, radii[i], qMax<qreal>(0, qMin(w, h) / 2));
    }
    m_surface->setCorners(radii);
    m_headerSlot->setPosition({rtl ? qMax<qreal>(0, w - edge - m_headerSlot->width()) : edge, top + m_windowInsets.y()});
    const qreal base = top + m_windowInsets.y() + headerHeight;
    const qreal extent = qMax<qreal>(0, h - base - bottom - m_windowInsets.height());
    m_view->setY(base);
    m_column->arrange(w, spacing, true);
    m_view->setExtent({w, extent}, qMax(extent, m_column->implicitHeight()), rtl);
    const qreal free = qMax<qreal>(0, extent - m_column->implicitHeight());
    m_column->setY(m_arrangement == Qt::AlignVCenter ? free / 2 : m_arrangement == Qt::AlignBottom ? free : 0);
}

WideNavigationRail::WideNavigationRail(QQuickItem *parent) : RailBase(parent)
{
    m_shape.update(0);
    connect(this, &WideNavigationRail::shapeChanged, this, &WideNavigationRail::refresh);
    refresh();
}
void WideNavigationRail::arrange() { layoutPanel(shape(), PanelMode::Standard); }
} // namespace md3e
