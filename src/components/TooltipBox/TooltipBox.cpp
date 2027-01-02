#include "TooltipBox.h"
#include "../TooltipAnchorPosition/TooltipAnchorPosition.h"
#include <QScopedValueRollback>
#include <cmath>

namespace md3e {
using namespace message;

TooltipBox::TooltipBox(QQuickItem *parent)
    : QQuickItem(parent), m_anchor(new QQuickItem(this)), m_popup(new Popup(this, QStringLiteral("tooltipBoxPopup"))),
      m_tip(new Slot(m_popup->contentItem())), m_direction(new Direction(this))
{
    setAcceptHoverEvents(true);
    m_show.setSingleShot(true);
    m_hide.setSingleShot(true);
    connect(&m_show, &QTimer::timeout, this, [this] {
        if (m_state && m_enableUserInput && m_hovered && !m_state->isPersistent())
            m_state->show();
    });
    const auto dismiss = [this] { if (m_state) m_state->dismiss(); };
    connect(&m_hide, &QTimer::timeout, this, dismiss);
    connect(m_popup, &Popup::outsidePress, this, [this, dismiss](QPointF position) {
        if (!contains(mapFromScene(position)))
            dismiss();
    });
    connect(m_popup, &Popup::backPress, this, dismiss);
    connect(m_popup, &Popup::hoveredChanged, this, &TooltipBox::updateTimers);
    connect(m_popup, &Popup::reposition, this, &TooltipBox::reposition);
    connect(m_tip, &Slot::measureChanged, this, &TooltipBox::reposition);
    connect(m_anchor, &QQuickItem::childrenChanged, this, &TooltipBox::updateAnchor);
    connect(m_anchor, &QQuickItem::childrenRectChanged, this, [this] {
        const auto s = m_anchor->childrenRect().size();
        setImplicitSize(s.width(), s.height());
    });
    connect(this, &QQuickItem::visibleChanged, this, &TooltipBox::refresh);
    connect(this, &QQuickItem::enabledChanged, this, &TooltipBox::refresh);
    connect(this, &QQuickItem::windowChanged, this, &TooltipBox::refresh);
    connect(m_direction, &Direction::changed, this, &TooltipBox::reposition);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TooltipBox::refresh);
    setState(new TooltipState(this));
}

TooltipBox::~TooltipBox()
{
    // Detaching the anchor can change focus and window during ~QQuickItem.
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_anchor, nullptr, this, nullptr);
    if (m_child)
        disconnect(m_child, nullptr, this, nullptr);
    disconnect(m_popup, nullptr, this, nullptr);
    disconnect(m_tip, nullptr, this, nullptr);
    disconnect(m_direction, nullptr, this, nullptr);
    if (m_state)
        disconnect(m_state, nullptr, this, nullptr);
}

void TooltipBox::componentComplete()
{
    QQuickItem::componentComplete();
    attached(this, "LayoutMirroring.childrenInherit", true);
    m_direction->bind();
    updateAnchor();
    refresh();
}

void TooltipBox::installTooltip(QQuickItem *item)
{
    m_native = true;
    m_tip->install(item);
    refresh();
}

void TooltipBox::setState(TooltipState *state)
{
    if (m_state == state)
        return;
    m_show.stop();
    m_hide.stop();
    if (m_state)
        disconnect(m_state, nullptr, this, nullptr);
    m_state = state;
    if (state) {
        connect(state, &TooltipState::isVisibleChanged, this, &TooltipBox::refresh);
        connect(state, &TooltipState::isPersistentChanged, this, &TooltipBox::refresh);
        connect(state, &QObject::destroyed, this, [this] { refresh(); emit stateChanged(); });
    }
    refresh();
    emit stateChanged();
}

void TooltipBox::updateAnchor()
{
    // Reading childrenRect enables Quick's lazy child-geometry tracking.
    const auto bounds = m_anchor->childrenRect();
    setImplicitSize(bounds.width(), bounds.height());
    auto *child = m_anchor->childItems().value(0);
    if (m_child == child)
        return;
    if (m_child)
        disconnect(m_child, nullptr, this, nullptr);
    m_child = child;
    if (child) {
        connect(child, &QQuickItem::activeFocusChanged, this, &TooltipBox::focusChangedOnAnchor);
        QQmlProperty(child, QStringLiteral("visualFocus")).connectNotifySignal(this, SLOT(focusChangedOnAnchor()));
    }
}

void TooltipBox::focusChangedOnAnchor()
{
    if (!m_child || !isEnabled() || !isVisible() || !m_enableUserInput || !m_state || m_state->isPersistent())
        return;
    if (m_child->property("visualFocus").toBool())
        m_state->show();
    else if (!m_child->hasActiveFocus() && !m_hovered && !m_popup->hasActiveFocus())
        m_state->dismiss();
}

void TooltipBox::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    m_anchor->setSize(size());
}

void TooltipBox::hoverEnterEvent(QHoverEvent *)
{
    m_hovered = true;
    if (m_enableUserInput && m_state && !m_state->isPersistent() && !m_state->isVisible())
        m_show.start(int(metric("tooltip.showDelay")));
    updateTimers();
}

void TooltipBox::hoverLeaveEvent(QHoverEvent *)
{
    m_hovered = false;
    m_show.stop();
    updateTimers();
}

void TooltipBox::updateTimers()
{
    if (!window() || !isVisible() || !isEnabled() || !m_enableUserInput || !m_state || m_state->isPersistent() || m_state->isVisible())
        m_show.stop();
    if (m_popup->isVisible() && m_state && !m_state->isPersistent()
        && !(m_enableUserInput && m_hovered) && !m_popup->hovered()) {
        if (!m_hide.isActive())
            m_hide.start(int(metric("tooltip.dismissDelay")));
    } else {
        m_hide.stop();
    }
}

void TooltipBox::refresh()
{
    if (m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    if (!m_spacingBetweenTooltipAndAnchorSet && m_spacingBetweenTooltipAndAnchor != metric("tooltip.gap")) {
        m_spacingBetweenTooltipAndAnchor = metric("tooltip.gap");
        emit spacingBetweenTooltipAndAnchorChanged();
    }
    if (!isComponentComplete())
        return;
    const bool wanted = window() && isVisible() && isEnabled() && m_state && m_state->isVisible();
    if (!m_native && (wanted || m_tip->item()))
        m_tip->load(m_tooltip);
    if (wanted && m_state && m_state->isVisible()) {
        m_direction->bind();
        m_popup->show(m_focusable || m_hasAction, false);
        reposition();
    } else if (m_popup->isVisible()) {
        m_popup->hide();
        if (m_state && m_state->isVisible())
            m_state->dismiss();
    }
    updateTimers();
}

void TooltipBox::reposition()
{
    auto *root = m_popup->parentItem();
    if (!root || !m_popup->isVisible())
        return;
    m_tip->natural();
    const qreal w = m_tip->width(), h = m_tip->height();
    const qreal gap = m_spacingBetweenTooltipAndAnchor, edge = metric("tooltip.edgePadding");
    const auto anchor = mapToItem(root, QPointF());
    using Side = TooltipAnchorPosition;
    int pos = m_positioning;
    if (pos == Side::Start || pos == Side::End)
        pos = (pos == Side::Start) != m_direction->rtl() ? Side::Left : Side::Right;
    const bool below = pos == Side::Below || (pos == Side::Above && anchor.y() - h - gap < edge);
    m_popup->setBelow(below);
    if (auto *tip = m_tip->item(); tip && tip->property("_caretAtTop").isValid())
        tip->setProperty("_caretAtTop", below);
    const qreal x = pos == Side::Left ? -w - gap : pos == Side::Right ? width() + gap : (width() - w) / 2;
    const qreal y = pos == Side::Above || pos == Side::Below ? (below ? height() + gap : -h - gap) : (height() - h) / 2;
    m_popup->setSize({w, h});
    m_popup->setPosition({qBound(edge, anchor.x() + std::floor(x + .5), qMax(edge, root->width() - w - edge)),
                          qBound(edge, anchor.y() + std::floor(y + .5), qMax(edge, root->height() - h - edge))});
}
} // namespace md3e
