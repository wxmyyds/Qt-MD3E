#include "FloatingToolbarVerticalNestedScroll.h"
#include "Appearance.h"

#include <QQmlInfo>
#include <QQmlProperty>

namespace md3e {

FloatingToolbarVerticalNestedScroll::FloatingToolbarVerticalNestedScroll(QObject *parent) : QObject(parent)
{
    refresh();
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &FloatingToolbarVerticalNestedScroll::refresh);
}

void FloatingToolbarVerticalNestedScroll::refresh()
{
    const auto threshold = Appearance::token("toolbar.scrollThreshold").toReal();
    if (!m_customExpand && m_expandThreshold != threshold) {
        m_expandThreshold = threshold;
        m_distance = 0;
        emit expandScrollDistanceThresholdChanged();
    }
    if (!m_customCollapse && m_collapseThreshold != threshold) {
        m_collapseThreshold = threshold;
        m_distance = 0;
        emit collapseScrollDistanceThresholdChanged();
    }
}

void FloatingToolbarVerticalNestedScroll::componentComplete()
{
    reset();
    m_ready = true;
}

void FloatingToolbarVerticalNestedScroll::setFlickable(QQuickItem *view)
{
    if (view == m_view)
        return;
    if (view && !view->property("contentY").isValid()) {
        qmlWarning(this) << "flickable must be a Flickable";
        return;
    }
    if (m_view)
        disconnect(m_view, nullptr, this, nullptr);
    m_view = view;
    if (view) {
        QQmlProperty(view, QStringLiteral("contentY")).connectNotifySignal(this, SLOT(scroll()));
        connect(view, &QObject::destroyed, this, [this] {
            m_view.clear();
            reset();
            emit flickableChanged();
        });
    }
    reset();
    emit flickableChanged();
}

void FloatingToolbarVerticalNestedScroll::setExpanded(bool value)
{
    if (m_expanded == value)
        return;
    m_expanded = value;
    m_distance = 0;
    emit expandedChanged();
}

void FloatingToolbarVerticalNestedScroll::setReverseLayout(bool value)
{
    if (m_reverse == value)
        return;
    m_reverse = value;
    reset();
    emit reverseLayoutChanged();
}

void FloatingToolbarVerticalNestedScroll::setExpandScrollDistanceThreshold(qreal threshold)
{
    m_customExpand = true;
    if (threshold == m_expandThreshold)
        return;
    m_expandThreshold = threshold;
    m_distance = 0;
    emit expandScrollDistanceThresholdChanged();
}

void FloatingToolbarVerticalNestedScroll::setCollapseScrollDistanceThreshold(qreal threshold)
{
    m_customCollapse = true;
    if (threshold == m_collapseThreshold)
        return;
    m_collapseThreshold = threshold;
    m_distance = 0;
    emit collapseScrollDistanceThresholdChanged();
}

void FloatingToolbarVerticalNestedScroll::reset()
{
    m_previous = m_view ? m_view->property("contentY").toReal() : 0;
    m_distance = 0;
}

void FloatingToolbarVerticalNestedScroll::scroll()
{
    if (!m_ready || !m_view)
        return;
    // The view may have re-estimated its origin and range since the last
    // sample. Clamp both positions to today's bounds before subtracting.
    const qreal origin = m_view->property("originY").toReal();
    const qreal top = origin - m_view->property("topMargin").toReal();
    const qreal bottom = qMax(top, origin + m_view->property("contentHeight").toReal()
                                       + m_view->property("bottomMargin").toReal() - m_view->height());
    const qreal y = m_view->property("contentY").toReal();
    const qreal delta = qBound(top, y, bottom) - qBound(top, m_previous, bottom);
    m_previous = y;
    const qreal travel = m_expanded != m_reverse ? delta : -delta;
    m_distance = qMax<qreal>(0, m_distance + travel);
    if (travel <= 0 || m_distance < (m_expanded ? m_collapseThreshold : m_expandThreshold))
        return;
    m_distance = 0;
    if (m_expanded)
        emit collapse();
    else
        emit expand();
}

} // namespace md3e
