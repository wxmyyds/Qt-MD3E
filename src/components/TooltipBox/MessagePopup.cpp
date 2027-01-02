#include "MessagePopup.h"

#include <QKeyEvent>
#include <QPointerEvent>
#include <QQmlContext>
#include <QScopedValueRollback>

namespace md3e::message {

Popup::Popup(QQuickItem *owner, const QString &name)
    : m_owner(owner), m_content(new QQuickItem(this)), m_scrim(new Surface(nullptr, {}))
{
    setParent(owner);
    setObjectName(name);
    setVisible(false);
    setFlag(ItemIsFocusScope);
    setAcceptHoverEvents(true);
    setAcceptedMouseButtons(Qt::AllButtons);
    m_scrim->setParent(this);
    // Modality blocks input; only hosts that set a scrim color dim the window.
    m_scrim->setFill(Qt::transparent);
    m_scrim->setVisible(false);
    m_scrim->setAcceptHoverEvents(true);
    m_content->setTransformOrigin(TopLeft);
    connect(owner, &QQuickItem::windowChanged, this, [this](QQuickWindow *w) {
        if (m_window && m_window != w)
            hide();
    });
}

Popup::~Popup()
{
    if (m_window)
        m_window->removeEventFilter(this);
}

void Popup::trackAnchor()
{
    for (const auto &connection : std::as_const(m_tracking))
        disconnect(connection);
    m_tracking.clear();
    for (auto *node = m_owner; node; node = node->parentItem()) {
        for (const auto signal : {&QQuickItem::xChanged, &QQuickItem::yChanged, &QQuickItem::widthChanged,
                                  &QQuickItem::heightChanged, &QQuickItem::scaleChanged, &QQuickItem::rotationChanged})
            m_tracking << connect(node, signal, this, &Popup::reposition);
        m_tracking << connect(node, &QQuickItem::parentChanged, this, [this] {
            trackAnchor();
            emit reposition();
        });
    }
}

void Popup::setPolicy(bool focus, bool modal)
{
    if (m_focusable == focus && modal == m_modal)
        return;
    m_focusable = focus;
    m_modal = modal;
    m_scrim->setVisible(modal && m_window);
    emit policyChanged();
}

void Popup::setOpened(bool value)
{
    if (m_opened != value) {
        m_opened = value;
        emit openedChanged();
    }
}

void Popup::show(bool focus, bool modal)
{
    if (!m_owner->window())
        return;
    if (m_window) {
        setPolicy(focus, modal);
        return;
    }
    m_window = m_owner->window();
    auto *root = m_window->contentItem();
    if (auto *context = qmlContext(m_owner); context && context->isValid()) {
        const auto overlay = QQmlProperty::read(m_owner, QStringLiteral("Overlay.overlay"), context);
        if (auto *item = overlay.value<QQuickItem *>())
            root = item;
    }
    qreal level = 100000;
    for (auto *sibling : root->childItems()) {
        if (sibling->isVisible())
            level = qMax(level, sibling->z() + 1);
    }
    m_scrim->setZ(level);
    setZ(level + 1);
    m_scrim->setParentItem(root);
    m_scrim->setSize(root->size());
    setParentItem(root);
    setPolicy(focus, modal);
    m_scrim->setVisible(modal);
    trackAnchor();
    connect(root, &QQuickItem::widthChanged, m_scrim, [this, root] { m_scrim->setWidth(root->width()); });
    connect(root, &QQuickItem::heightChanged, m_scrim, [this, root] { m_scrim->setHeight(root->height()); });
    m_window->installEventFilter(this);
    m_previous = m_window->activeFocusItem();
    if (m_previous) {
        const auto reason = m_previous->property("focusReason");
        m_reason = reason.isValid() ? Qt::FocusReason(reason.toInt()) : Qt::OtherFocusReason;
    }
    setVisible(true);
    emit reposition();
    if (focus && m_window)
        forceActiveFocus(Qt::PopupFocusReason);
}

void Popup::hide()
{
    if (!m_window)
        return;
    setOpened(false);
    if (!m_window)
        return;
    auto *w = m_window.data();
    w->removeEventFilter(this);
    if (auto *root = parentItem())
        disconnect(root, nullptr, m_scrim, nullptr);
    for (const auto &connection : std::as_const(m_tracking))
        disconnect(connection);
    m_tracking.clear();
    const bool restore = hasActiveFocus();
    m_window = nullptr;
    m_scrim->setVisible(false);
    m_hovered = false;
    setVisible(false);
    // A visibleChanged handler may synchronously show this popup again.
    if (m_window)
        return;
    if (restore && m_previous && m_previous->window() == w && m_previous->isEnabled() && m_previous->isVisible())
        m_previous->forceActiveFocus(m_reason);
    if (m_window)
        return;
    m_previous = nullptr;
    m_scrim->setParentItem(nullptr);
    setParentItem(nullptr);
}

void Popup::setBelow(bool below)
{
    if (m_below != below) {
        m_below = below;
        emit placedBelowChanged();
    }
}

void Popup::setZoom(qreal value, QPointF origin)
{
    m_content->setScale(value);
    m_content->setPosition({(1 - value) * width() * origin.x(), (1 - value) * height() * origin.y()});
    if (value != m_zoom) {
        m_zoom = value;
        emit zoomChanged();
    }
}

bool Popup::inside(QPointF point) const
{
    if (contains(mapFromScene(point)))
        return true;
    for (auto *item : parentItem()->childItems()) {
        auto *popup = qobject_cast<Popup *>(item);
        if (popup && popup != this && popup->isVisible() && isAncestorOf(popup->owner()) && popup->inside(point))
            return true;
    }
    return false;
}

void Popup::focusNext(bool forward)
{
    auto *current = m_window->activeFocusItem();
    if (!current)
        return;
    auto *next = current->nextItemInFocusChain(forward);
    QSet<QQuickItem *> visited;
    while (next && next != current && !isAncestorOf(next)) {
        if (visited.contains(next))
            return;
        visited.insert(next);
        auto *candidate = next->nextItemInFocusChain(forward);
        if (candidate == next)
            return;
        next = candidate;
    }
    if (next && isAncestorOf(next))
        next->forceActiveFocus(forward ? Qt::TabFocusReason : Qt::BacktabFocusReason);
}

bool Popup::eventFilter(QObject *watched, QEvent *event)
{
    if (watched != m_window || !isVisible())
        return false;
    if (event->type() == QEvent::KeyPress && (!m_focusable || hasActiveFocus())) {
        auto *key = static_cast<QKeyEvent *>(event);
        if (key->key() == Qt::Key_Escape || key->key() == Qt::Key_Back) {
            emit backPress();
            return true;
        }
        if (m_focusable) {
            key->ignore();
            emit keyPressed(key);
            if (key->isAccepted())
                return true;
            if (m_modal && (key->key() == Qt::Key_Tab || key->key() == Qt::Key_Backtab)) {
                focusNext(key->key() == Qt::Key_Tab && !key->modifiers().testFlag(Qt::ShiftModifier));
                return true;
            }
        }
    }
    const auto type = event->type();
    const bool press = type == QEvent::MouseButtonPress || type == QEvent::TouchBegin || type == QEvent::TabletPress;
    if (press || (m_modal && (type == QEvent::Wheel || type == QEvent::MouseButtonDblClick))) {
        const auto point = static_cast<QPointerEvent *>(event)->point(0).position();
        if (!inside(point)) {
            const bool consume = m_modal;
            if (press)
                emit outsidePress(point);
            return consume;
        }
    }
    return false;
}

void Popup::hoverEnterEvent(QHoverEvent *) { m_hovered = true; emit hoveredChanged(); }
void Popup::hoverLeaveEvent(QHoverEvent *) { m_hovered = false; emit hoveredChanged(); }
void Popup::mousePressEvent(QMouseEvent *event) { event->accept(); }
void Popup::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (now.size() != old.size())
        m_content->setSize(now.size());
}
} // namespace md3e::message
