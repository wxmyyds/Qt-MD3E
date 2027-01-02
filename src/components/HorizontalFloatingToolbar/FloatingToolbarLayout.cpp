#include "FloatingToolbarLayout.h"
#include "../Badge/BarSurface.h"
#include "../Button/ButtonDrawing.h"
#include "../Button/ButtonStyle.h"
#include "../Button/SurfaceShadow.h"
#include "../FlexibleBottomAppBar/ToolbarItems.h"
#include "../FloatingToolbarDefaults/ToolbarFab.h"
#include "../FloatingToolbarExitDirection/FloatingToolbarExitDirection.h"
#include "../FloatingToolbarHorizontalFabPosition/FloatingToolbarHorizontalFabPosition.h"
#include "../FloatingToolbarVerticalFabPosition/FloatingToolbarVerticalFabPosition.h"

#include <QMatrix4x4>

namespace md3e {

// The exit transform must not change the position used to measure travel.
class ToolbarTranslation final : public QQuickTransform {
  public:
    explicit ToolbarTranslation(QQuickItem *item) : QQuickTransform(item) { appendToItem(item); }
    void applyTo(QMatrix4x4 *matrix) const override { matrix->translate(m_delta.x(), m_delta.y()); }
    void move(const QPointF &delta)
    {
        if (m_delta == delta)
            return;
        m_delta = delta;
        update();
    }

  private:
    QPointF m_delta;
};

FloatingToolbarLayout::FloatingToolbarLayout(bool vertical, QQuickItem *parent)
    : ToolbarNavigation(parent, vertical), m_vertical(vertical), m_surface(new BarSurface(this)),
      m_shadow(new SurfaceShadow(m_surface)), m_viewport(new QQuickItem(this)),
      m_leading(createEdge(QStringLiteral("toolbarLeading"))), m_items(new ToolbarItems(m_viewport, vertical)),
      m_trailing(createEdge(QStringLiteral("toolbarTrailing"))), m_fab(new ToolbarFabHost(this)),
      m_translation(new ToolbarTranslation(this)), m_spec(Appearance::token("animation.expressiveFastSpatial").value<QObject *>()),
      m_position(vertical ? int(FloatingToolbarVerticalFabPosition::Bottom) : int(FloatingToolbarHorizontalFabPosition::End))
{
    m_surface->setObjectName(QStringLiteral("toolbarSurface"));
    m_shadow->setObjectName(QStringLiteral("toolbarShadow"));
    m_viewport->setObjectName(QStringLiteral("toolbarViewport"));
    m_fab->setObjectName(QStringLiteral("toolbarFab"));
    connect(this, &FloatingToolbarLayout::contentPaddingChanged, this, &FloatingToolbarLayout::relayout);
    connect(this, &QQuickItem::parentChanged, this, &FloatingToolbarLayout::watchParent);
    connect(this, &QQuickItem::xChanged, this, &FloatingToolbarLayout::relayout);
    connect(this, &QQuickItem::yChanged, this, &FloatingToolbarLayout::relayout);
    connect(m_items, &QQuickItem::implicitWidthChanged, this, &FloatingToolbarLayout::relayout);
    connect(m_items, &QQuickItem::implicitHeightChanged, this, &FloatingToolbarLayout::relayout);
    connect(m_fab, &ComponentSlot::itemChanged, this, &FloatingToolbarLayout::relayout);
    connect(&m_animation, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) { updateProgress(value.toReal()); });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &FloatingToolbarLayout::refresh);
    setColors(new FloatingToolbarColors(this));
    watchParent(parent);
}

FloatingToolbarLayout::Edge FloatingToolbarLayout::createEdge(const QString &name)
{
    auto *mask = new QQuickItem(m_viewport);
    mask->setObjectName(name);
    auto *slot = new ComponentSlot(mask);
    connect(slot, &ComponentSlot::itemChanged, this, &FloatingToolbarLayout::relayout);
    connect(slot, &QQuickItem::implicitWidthChanged, this, &FloatingToolbarLayout::relayout);
    connect(slot, &QQuickItem::implicitHeightChanged, this, &FloatingToolbarLayout::relayout);
    return {mask, slot};
}

void FloatingToolbarLayout::watchParent(QQuickItem *item)
{
    disconnect(m_parentWidth);
    disconnect(m_parentHeight);
    if (item) {
        m_parentWidth = connect(item, &QQuickItem::widthChanged, this, &FloatingToolbarLayout::relayout);
        m_parentHeight = connect(item, &QQuickItem::heightChanged, this, &FloatingToolbarLayout::relayout);
    }
    relayout();
}

void FloatingToolbarLayout::componentComplete()
{
    ToolbarNavigation::componentComplete();
    m_initial = false;
    refresh();
}

void FloatingToolbarLayout::setExpanded(bool value)
{
    if (m_expanded == value)
        return;
    m_expanded = value;
    m_animation.stop();
    const qreal target = value ? 1 : 0;
    if (!m_initial && isVisible() && isEnabled() && motion() && m_progress != target)
        button::animate(m_animation, motion(), m_progress, target);
    else
        updateProgress(target);
    relayout();
    emit expandedChanged();
}

void FloatingToolbarLayout::updateProgress(qreal value)
{
    if (m_progress == value)
        return;
    m_progress = value;
    relayout();
    emit progressChanged();
}

QQmlListProperty<QObject> FloatingToolbarLayout::content() { return m_items->content(); }

void FloatingToolbarLayout::setLeadingContent(QQmlComponent *component)
{
    if (m_leadingSource == component)
        return;
    m_leadingSource = component;
    relayout();
    emit leadingContentChanged();
}

void FloatingToolbarLayout::setTrailingContent(QQmlComponent *component)
{
    if (m_trailingSource == component)
        return;
    m_trailingSource = component;
    relayout();
    emit trailingContentChanged();
}

void FloatingToolbarLayout::setFloatingActionButton(QQmlComponent *component)
{
    if (m_fabSource == component)
        return;
    auto *previous = motion();
    m_fabSource = component;
    refresh();
    emit floatingActionButtonChanged();
    if (motion() != previous)
        emit motionChanged();
}

void FloatingToolbarLayout::setFloatingActionButtonPosition(int value)
{
    if (m_position == value)
        return;
    m_position = value;
    if (m_position == 0)
        m_fab->stackBefore(m_viewport);
    else
        m_fab->stackAfter(m_viewport);
    relayout();
    emit floatingActionButtonPositionChanged();
}

void FloatingToolbarLayout::setColors(FloatingToolbarColors *colors)
{
    if (m_colors == colors)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, colors);
    if (colors) {
        connect(colors, &FloatingToolbarColors::toolbarContainerColorChanged, this, &FloatingToolbarLayout::refresh);
        connect(colors, &FloatingToolbarColors::toolbarContentColorChanged, this, &FloatingToolbarLayout::refresh);
        connect(colors, &FloatingToolbarColors::_vibrantChanged, this, &FloatingToolbarLayout::refresh);
        connect(colors, &QObject::destroyed, this, [this] {
            m_colors.set(this, nullptr);
            refresh();
            emit colorsChanged();
        });
    }
    refresh();
    emit colorsChanged();
}

void FloatingToolbarLayout::setContentPadding(const QVariant &value)
{
    if (m_padding.assign(this, button::value(value), &FloatingToolbarLayout::contentPaddingChanged))
        emit contentPaddingChanged();
}

void FloatingToolbarLayout::setScrollBehavior(FloatingToolbarScrollBehavior *value)
{
    if (value == behavior())
        return;
    if (value)
        connect(value, &FloatingToolbarScrollBehavior::exitDirectionChanged, this, &FloatingToolbarLayout::relayout);
    setBehavior(value);
}

void FloatingToolbarLayout::setShape(qreal value)
{
    if (!m_shape.assign(value))
        return;
    relayout();
    emit shapeChanged();
}

void FloatingToolbarLayout::setAnimationSpec(QObject *spec)
{
    if (m_spec == spec)
        return;
    m_spec = spec;
    emit animationSpecChanged();
    if (m_fabSource)
        emit motionChanged();
}

QObject *FloatingToolbarLayout::motion() const
{
    return m_fabSource ? m_spec.data() : Appearance::token("animation.expressiveFastSpatial").value<QObject *>();
}

void FloatingToolbarLayout::setExpandedShadowElevation(qreal value)
{
    if (!m_expandedElevation.assign(value))
        return;
    relayout();
    emit expandedShadowElevationChanged();
}

void FloatingToolbarLayout::setCollapsedShadowElevation(qreal value)
{
    if (!m_collapsedElevation.assign(value))
        return;
    relayout();
    emit collapsedShadowElevationChanged();
}

void FloatingToolbarLayout::refresh()
{
    auto *spec = Appearance::instance()->toolbar();
    const auto padding = spec->property("floatingPadding").toReal();
    if (m_padding.followsTheme() && m_padding.update(ToolbarItems::padding(padding, padding)))
        emit contentPaddingChanged();
    if (m_shape.followsTheme() && m_shape.update(spec->property("floatingShape").toReal()))
        emit shapeChanged();
    const auto elevation = spec->property(m_fabSource ? "floatingWithFabElevation" : "floatingElevation").toReal();
    if (m_expandedElevation.followsTheme() && m_expandedElevation.update(elevation))
        emit expandedShadowElevationChanged();
    if (m_collapsedElevation.followsTheme() && m_collapsedElevation.update(m_fabSource ? 0 : elevation))
        emit collapsedShadowElevationChanged();
    const auto ink = m_colors ? m_colors->toolbarContentColor() : QColor();
    m_items->setPalette(ink, m_colors && m_colors->_vibrant());
    m_leading.slot->setContentColor(ink);
    m_trailing.slot->setContentColor(ink);
    m_surface->setColor(m_colors ? m_colors->toolbarContainerColor() : QColor());
    m_shadow->setTint(spec->property("shadowColor").value<QColor>());
    relayout();
}

bool FloatingToolbarLayout::updateTranslation()
{
    using Exit = FloatingToolbarExitDirection;
    auto *scroll = scrollBehavior();
    const int direction = scroll ? scroll->exitDirection() : Exit::Bottom;
    const bool horizontal = direction == Exit::Start || direction == Exit::End;
    const bool negative = direction == Exit::Top || direction == (mirrored() ? Exit::End : Exit::Start);
    setDragAxis(horizontal, negative);
    qreal travel = 0;
    if (auto *parent = parentItem()) {
        if (horizontal)
            travel = negative ? x() + width() : parent->width() - x();
        else
            travel = negative ? y() + height() : parent->height() - y();
    }
    if (scroll)
        scroll->setLimit(-qMax<qreal>(0, travel));
    const qreal offset = scroll ? scroll->offset() : 0;
    const qreal delta = negative ? offset : -offset;
    m_translation->move(horizontal ? QPointF(delta, 0) : QPointF(0, delta));
    return isEnabled() && isVisible() && (offset == 0 || travel + offset >= (horizontal ? width() : height()));
}

void FloatingToolbarLayout::layout()
{
    const bool fab = m_fabSource != nullptr;
    const bool first = m_position == 0;
    const bool startSide = !m_vertical && mirrored() ? !first : first;
    const qreal fraction = qBound<qreal>(0, m_progress, 1);
    const qreal spatial = qMax<qreal>(0, m_progress);
    m_items->arrange(mirrored());
    m_leading.slot->setSource(fab ? nullptr : m_leadingSource.data());
    m_trailing.slot->setSource(fab ? nullptr : m_trailingSource.data());
    m_fab->setProgress(fraction);
    m_fab->setSource(m_fabSource);
    const auto *spec = Appearance::instance()->toolbar();
    const qreal gap = spec->property("itemSpacing").toReal();
    const qreal fabGap = spec->property("fabGap").toReal();
    const qreal normal = spec->property("fabSize").toReal();
    const qreal medium = spec->property("mediumFabSize").toReal();
    const qreal side = fab ? normal + (1 - fraction) * (medium - normal) : 0;
    const auto padding = button::padding(contentPadding());
    const qreal head = m_vertical ? padding.top() : padding.left();
    const qreal tail = m_vertical ? padding.bottom() : padding.right();
    const qreal crossStart = !m_vertical ? padding.top() : mirrored() ? padding.right() : padding.left();
    const qreal crossEnd = !m_vertical ? padding.bottom() : mirrored() ? padding.left() : padding.right();
    const auto main = [this](QQuickItem *item) { return m_vertical ? item->implicitHeight() : item->implicitWidth(); };
    const auto cross = [this](QQuickItem *item) { return m_vertical ? item->implicitWidth() : item->implicitHeight(); };
    const auto extent = [&](const Edge &edge) { return edge.slot->item() ? main(edge.slot) + gap : 0; };
    const qreal leading = extent(m_leading), trailing = extent(m_trailing);
    const qreal fixed = main(m_items) + head + tail;
    const qreal natural = fixed + leading + trailing;
    const qreal length = fab ? natural * spatial : fixed + (leading + trailing) * spatial;
    const qreal crossSize = qMax(spec->property("containerSize").toReal(), crossStart + crossEnd
                                  + qMax(cross(m_items), fraction * qMax(cross(m_leading.slot), cross(m_trailing.slot))));
    const auto crossPosition = [&](qreal size) { return crossStart + (crossSize - crossStart - crossEnd - size) / 2; };
    // With a FAB the outer footprint stays fixed. Only the inner bar shrinks,
    // so anchors and scroll travel do not jump while the FAB grows.
    const qreal outerLength = fab ? qMax(medium, natural + fabGap + normal) : length;
    const qreal outerCross = fab ? qMax(crossSize, medium) : crossSize;
    const qreal barStart = !fab ? 0 : startSide ? normal + fabGap : natural - length;
    setImplicitSize(m_vertical ? outerCross : outerLength, m_vertical ? outerLength : outerCross);
    const bool exposed = updateTranslation();
    const bool fullyOpen = exposed && m_expanded && fraction == 1;
    m_surface->setSize(m_vertical ? QSizeF(crossSize, length) : QSizeF(length, crossSize));
    m_surface->setPosition(m_vertical ? QPointF((width() - crossSize) / 2, barStart)
                                      : QPointF(barStart, (height() - crossSize) / 2));
    const qreal radius = qBound<qreal>(0, shape(), qMax<qreal>(0, qMin(length, crossSize) / 2));
    m_surface->setRadius(radius);
    m_surface->setOpacity(fab && fraction == 0 ? 0 : 1);
    m_shadow->setCorners({radius, radius, radius, radius});
    m_shadow->setTargetElevation(qMax<qreal>(0, collapsedShadowElevation()
                                                + fraction * (expandedShadowElevation() - collapsedShadowElevation())));
    m_viewport->setPosition(m_surface->position());
    m_viewport->setSize(m_surface->size());
    m_viewport->setClip(fraction < 1);
    const auto placeEdge = [&](const Edge &edge, bool isLeading) {
        const qreal span = main(edge.slot) * fraction, breadth = cross(edge.slot);
        const qreal inset = isLeading ? head : tail;
        const bool atStart = m_vertical ? isLeading : isLeading != mirrored();
        const qreal pos = atStart ? inset : length - inset - span;
        edge.mask->setSize(m_vertical ? QSizeF(breadth, span) : QSizeF(span, breadth));
        edge.mask->setPosition(m_vertical ? QPointF(crossPosition(breadth), pos) : QPointF(pos, crossPosition(breadth)));
        edge.mask->setOpacity(fraction);
        edge.mask->setClip(fraction < 1);
        const qreal shift = atStart ? span - main(edge.slot) : 0;
        edge.slot->setPosition(m_vertical ? QPointF(0, shift) : QPointF(shift, 0));
    };
    placeEdge(m_leading, true);
    placeEdge(m_trailing, false);
    const qreal start = head + leading * spatial;
    const qreal transverse = crossPosition(cross(m_items));
    m_items->setPosition(m_vertical ? QPointF(transverse, start)
                                    : QPointF(mirrored() ? length - start - main(m_items) : start, transverse));
    m_fab->fit({side, side});
    m_fab->setPosition({m_vertical ? (width() - side) / 2 : startSide ? 0 : width() - side,
                        m_vertical ? (startSide ? 0 : height() - side) : (height() - side) / 2});
    if (!fab)
        setTargets({m_leading.mask, m_items, m_trailing.mask}, m_items);
    else if (first)
        setTargets({m_fab, m_items}, m_fab);
    else
        setTargets({m_items, m_fab}, m_fab);
    expose(m_leading.mask, fullyOpen);
    expose(m_trailing.mask, fullyOpen);
    expose(m_items, fab ? fullyOpen : exposed);
    expose(m_fab, exposed);
}

} // namespace md3e
