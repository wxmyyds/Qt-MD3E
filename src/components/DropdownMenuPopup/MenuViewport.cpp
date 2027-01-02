#include "MenuViewport.h"
#include "../HorizontalDivider/HorizontalDivider.h"

#include <QGuiApplication>
#include <QPointerEvent>
#include <QStyleHints>
#include <QWheelEvent>

namespace md3e::message {

Column::Column(QQuickItem *parent) : QQuickItem(parent)
{
    connect(this, &QQuickItem::childrenChanged, this, &Column::watch);
}

Column::~Column()
{
    disconnect(this, nullptr, this, nullptr);
    unwatch();
}

void Column::unwatch()
{
    for (auto &child : m_children) {
        if (child)
            disconnect(child, nullptr, this, nullptr);
    }
    m_children.clear();
}

void Column::watch()
{
    unwatch();
    const auto children = childItems();
    for (auto *child : children) {
        m_children << child;
        connect(child, &QQuickItem::visibleChanged, this, &Column::invalidated);
        connect(child, &QQuickItem::implicitWidthChanged, this, &Column::invalidated);
        connect(child, &QQuickItem::implicitHeightChanged, this, &Column::invalidated);
        connect(child, &QQuickItem::heightChanged, this, &Column::invalidated);
    }
    emit invalidated();
}

void Column::arrange(qreal width, qreal spacing, bool rail)
{
    qreal w = 0, h = 0;
    const auto children = childItems();
    for (auto *child : children) {
        if (!child->isVisible() || (child->property("delegate").isValid() && child->property("model").isValid()))
            continue;
        if (!rail || child->property("_isWideRailItem").toBool())
            child->setWidth(width);
        // A horizontal divider fills the column; it has no intrinsic row width.
        if (!qobject_cast<HorizontalDivider *>(child))
            w = qMax(w, child->implicitWidth());
        if (h > 0 && child->height() > 0)
            h += spacing;
        child->setY(h);
        h += child->height();
    }
    setImplicitSize(w, h);
    setSize({width, h});
}

class ScrollThumb final : public Surface {
    Q_OBJECT
    Q_PROPERTY(qreal size MEMBER proportion NOTIFY metricsChanged)
    Q_PROPERTY(qreal position MEMBER fraction NOTIFY metricsChanged)
  public:
    explicit ScrollThumb(Viewport *view) : Surface(view, QStringLiteral("menuScrollBar")), m_view(view)
    {
        setAcceptedMouseButtons(Qt::LeftButton);
        setZ(1);
    }
    qreal proportion = 1, fraction = 0;
  signals:
    void metricsChanged();
  protected:
    void mousePressEvent(QMouseEvent *e) override
    {
        m_offset = e->position().y();
        setKeepMouseGrab(true);
    }
    void mouseMoveEvent(QMouseEvent *e) override
    {
        const auto pad = metric("menu.verticalPadding");
        const auto travel = m_view->height() - 2 * pad - height();
        if (travel > 0)
            m_view->setContentY((y() + e->position().y() - m_offset - pad) * m_view->range() / travel);
    }
  private:
    Viewport *const m_view;
    qreal m_offset = 0;
};

Viewport::Viewport(QQuickItem *parent, bool menu)
    : QQuickItem(parent), m_content(new QQuickItem(this)), m_thumb(menu ? new ScrollThumb(this) : nullptr)
{
    setClip(true);
    setAcceptedMouseButtons(Qt::LeftButton);
    setAcceptTouchEvents(true);
    setFiltersChildMouseEvents(true);
    m_flick.setEasingCurve(QEasingCurve::OutQuad);
    connect(&m_flick, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { setContentY(v.toReal()); });
    connect(&m_flick, &QVariantAnimation::finished, this, [this] { setMoving(false); });
}

void Viewport::setExtent(QSizeF size, qreal extent, bool rtl)
{
    const bool changed = this->size() != size || extent != contentHeight();
    setSize(size);
    m_content->setSize({size.width(), extent});
    m_rtl = rtl;
    setClip(!m_thumb || interactive());
    if (!interactive())
        cancel();
    setContentY(contentY());
    updateThumb();
    if (changed)
        emit extentChanged();
}

void Viewport::setContentY(qreal value)
{
    value = qBound<qreal>(0, value, range());
    if (contentY() == value)
        return;
    m_content->setY(-value);
    updateThumb();
    emit contentYChanged();
}

void Viewport::updateThumb()
{
    if (!m_thumb)
        return;
    m_thumb->setVisible(interactive());
    if (!interactive())
        return;
    const qreal pad = metric("menu.verticalPadding"), w = metric("menu.scrollWidth");
    const qreal length = qMax<qreal>(0, height() - 2 * pad);
    const qreal ratio = height() / contentHeight();
    const qreal h = qMin(length, qMax(metric("menu.iconSize"), length * ratio));
    m_thumb->setSize({w, h});
    m_thumb->setPosition({m_rtl ? 0 : width() - w, pad + (length - h) * contentY() / range()});
    m_thumb->setRadius(w / 2);
    m_thumb->setFill(ink("menu.scrollColor"));
    if (m_thumb->proportion != ratio || m_thumb->fraction != contentY() / contentHeight()) {
        m_thumb->proportion = ratio;
        m_thumb->fraction = contentY() / contentHeight();
        emit m_thumb->metricsChanged();
    }
}

void Viewport::setMoving(bool moving)
{
    if (moving == m_moving)
        return;
    m_moving = moving;
    emit movingChanged();
}

void Viewport::cancel()
{
    m_flick.stop();
    m_timer.invalidate();
    m_dragging = false;
    setMoving(false);
}

void Viewport::wheelEvent(QWheelEvent *event)
{
    if (!interactive()) {
        event->ignore();
        return;
    }
    cancel();
    const qreal delta = event->pixelDelta().isNull() ? event->angleDelta().y() * metric("menu.targetHeight") / 120 : event->pixelDelta().y();
    setMoving(true);
    setContentY(contentY() - delta);
    setMoving(false);
    event->accept();
}

bool Viewport::drag(QPointerEvent *event)
{
    if (!interactive() || !event->pointCount())
        return false;
    const auto &point = event->point(0);
    const qreal y = point.scenePosition().y();
    if (event->isBeginEvent()) {
        cancel();
        m_start = m_last = y;
        m_velocity = 0;
        m_timer.start();
    } else if (!m_timer.isValid()) {
        return false;
    } else if (event->isEndEvent()) {
        const bool dragged = std::exchange(m_dragging, false);
        if (dragged && m_timer.elapsed() < 120 && qAbs(m_velocity) > .1) {
            const int duration = qBound(100, int(qAbs(m_velocity) * 200), 640);
            m_flick.setDuration(duration);
            m_flick.setStartValue(contentY());
            m_flick.setEndValue(qBound<qreal>(0, contentY() + m_velocity * duration / 2, range()));
            m_flick.start();
        } else {
            setMoving(false);
        }
        m_timer.invalidate();
        return dragged;
    } else {
        if (!m_dragging && qAbs(y - m_start) > QGuiApplication::styleHints()->startDragDistance()) {
            m_dragging = true;
            event->setExclusiveGrabber(point, this);
            setMoving(true);
        }
        if (m_dragging) {
            m_velocity = (m_last - y) / qMax<qint64>(1, m_timer.restart());
            setContentY(contentY() + m_last - y);
            m_last = y;
        }
    }
    return m_dragging;
}

bool Viewport::childMouseEventFilter(QQuickItem *item, QEvent *event)
{
    if (item == m_thumb || item->keepMouseGrab() || item->keepTouchGrab())
        return false;
    switch (event->type()) {
    case QEvent::TouchBegin:
    case QEvent::TouchUpdate:
    case QEvent::TouchEnd:
    case QEvent::MouseButtonPress:
    case QEvent::MouseMove:
    case QEvent::MouseButtonRelease:
        return drag(static_cast<QPointerEvent *>(event));
    default:
        return false;
    }
}
void Viewport::mousePressEvent(QMouseEvent *e) { drag(e); e->setAccepted(interactive()); }
void Viewport::mouseMoveEvent(QMouseEvent *e) { drag(e); }
void Viewport::mouseReleaseEvent(QMouseEvent *e) { drag(e); }
void Viewport::mouseUngrabEvent() { if (m_dragging) cancel(); }
void Viewport::touchEvent(QTouchEvent *e) { drag(e); e->setAccepted(interactive()); }
void Viewport::touchUngrabEvent() { if (m_dragging) cancel(); }
} // namespace md3e::message

#include "MenuViewport.moc"
