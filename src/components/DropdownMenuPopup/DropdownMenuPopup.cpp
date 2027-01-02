#include "DropdownMenuPopup.h"
#include "../DropdownMenuItem/MenuItemBase.h"
#include <QKeyEvent>
#include <QScopedValueRollback>

namespace md3e {
using namespace message;

MenuPopupBase::MenuPopupBase(bool classic, QQuickItem *parent)
    : QQuickItem(parent), m_popup(new Popup(this, classic ? QStringLiteral("dropdownMenuPopup") : QStringLiteral("dropdownMenuExpressivePopup"))),
      m_view(new Viewport(m_popup->contentItem(), true)),
      m_surface(classic ? new Surface(m_popup->contentItem(), QStringLiteral("dropdownMenuSurface")) : nullptr),
      m_column(new Column(m_view->contentItem())), m_direction(new Direction(this)),
      m_opacity(new QPropertyAnimation(m_popup, "opacity")), m_zoom(new QVariantAnimation)
{
    m_properties.update(QVariantMap{{QStringLiteral("focusable"), true}, {QStringLiteral("dismissOnBackPress"), true},
                                    {QStringLiteral("dismissOnClickOutside"), true}});
    connect(this, &MenuPopupBase::propertiesChanged, this, &MenuPopupBase::refresh);
    m_popup->contentItem()->setObjectName(QStringLiteral("menuPanel"));
    m_view->setObjectName(QStringLiteral("menuViewport"));
    if (m_surface)
        m_surface->setZ(-1);
    m_motion.addAnimation(m_opacity);
    m_motion.addAnimation(m_zoom);
    connect(m_zoom, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
        if (m_provider)
            m_popup->setZoom(value.toReal(), m_provider->transformOrigin());
    });
    connect(&m_motion, &QParallelAnimationGroup::finished, this, [this] {
        if (!m_present)
            m_popup->hide();
        else
            m_popup->setOpened(true);
    });
    connect(m_popup, &Popup::reposition, this, &MenuPopupBase::refresh);
    connect(m_popup, &Popup::keyPressed, this, &MenuPopupBase::navigate);
    connect(m_popup, &Popup::backPress, this, [this] { dismiss("dismissOnBackPress"); });
    connect(m_popup, &Popup::outsidePress, this, [this] { dismiss("dismissOnClickOutside"); });
    connect(m_column, &Column::invalidated, this, &MenuPopupBase::refresh);
    connect(m_direction, &Direction::changed, this, &MenuPopupBase::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &MenuPopupBase::refresh);
    connect(this, &QQuickItem::windowChanged, this, &MenuPopupBase::transition);
    connect(this, &QQuickItem::visibleChanged, this, &MenuPopupBase::transition);
    connect(m_view, &Viewport::contentYChanged, this, [this] {
        if (m_scrollState && m_popup->isVisible() && m_scrollState->property("value").toReal() != m_view->contentY()) {
            QScopedValueRollback guard(m_writing, true);
            m_scrollState->setProperty("value", m_view->contentY());
        }
        focusVisible(false);
    });
    connect(m_view, &Viewport::movingChanged, this, [this] { if (!m_view->moving()) focusVisible(false); });
    useProvider(new DropdownMenuPopupPositionProvider(this));
}

MenuPopupBase::~MenuPopupBase()
{
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_popup, nullptr, this, nullptr);
    disconnect(m_view, nullptr, this, nullptr);
    disconnect(m_column, nullptr, this, nullptr);
    disconnect(m_direction, nullptr, this, nullptr);
}

void MenuPopupBase::componentComplete()
{
    QQuickItem::componentComplete();
    attached(this, "Accessible.ignored", true);
    attached(m_popup->contentItem(), "Accessible.role", int(QAccessible::PopupMenu), this);
    attached(m_popup->contentItem(), "LayoutMirroring.childrenInherit", true, this);
    m_direction->bind();
    refresh();
    transition();
}

void MenuPopupBase::setExpanded(bool value)
{
    if (m_expanded == value)
        return;
    m_expanded = value;
    transition();
    emit expandedChanged();
}

bool MenuPopupBase::option(const char *key) const
{
    const auto value = field(properties(), key);
    return !value.isValid() || value.toBool();
}

void MenuPopupBase::dismiss(const char *key)
{
    if (m_expanded && option(key) && m_onDismissRequest.isCallable())
        m_onDismissRequest.call();
}

void MenuPopupBase::useProvider(DropdownMenuPopupPositionProvider *provider)
{
    if (m_provider)
        disconnect(m_provider, nullptr, this, nullptr);
    m_provider.set(this, provider);
    if (provider) {
        connect(provider, &DropdownMenuPopupPositionProvider::changed, this, &MenuPopupBase::refresh);
        if (m_busy)
            QMetaObject::invokeMethod(this, &MenuPopupBase::refresh, Qt::QueuedConnection);
    }
}

void MenuPopupBase::useScrollState(QObject *state)
{
    if (m_scrollState)
        disconnect(m_scrollState, nullptr, this, nullptr);
    m_scrollState = state;
    if (state)
        QQmlProperty(state, QStringLiteral("value")).connectNotifySignal(this, SLOT(restoreScroll()));
    restoreScroll();
}

void MenuPopupBase::restoreScroll()
{
    if (m_writing || !m_popup->isVisible() || m_view->moving())
        return;
    m_view->setContentY(m_scrollState ? m_scrollState->property("value").toReal() : 0);
}

void MenuPopupBase::transition()
{
    if (!isComponentComplete())
        return;
    if (!window() || !isVisible()) {
        m_present = false;
        m_motion.stop();
        m_view->cancel();
        m_popup->hide();
        return;
    }
    const bool show = m_expanded;
    if (m_present == show)
        return;
    m_present = show;
    m_motion.stop();
    m_popup->contentItem()->setEnabled(show);
    const qreal closed = metric("menu.closedScale");
    if (show) {
        if (!m_popup->isVisible()) {
            m_popup->setOpacity(0);
            m_popup->setZoom(closed, {});
        }
        const bool focus = option("focusable");
        // Visibility propagates one descendant at a time. Do not publish a
        // partially measured scroll range while the subtree is being shown.
        {
            QScopedValueRollback guard(m_busy, true);
            m_popup->show(focus, false);
        }
        refresh();
        restoreScroll();
        focusVisible(true);
    } else {
        m_popup->setOpened(false);
        m_view->cancel();
    }
    motion(*m_opacity, "menu.effectsMotion", m_popup->opacity(), show ? 1. : 0.);
    motion(*m_zoom, "menu.motion", m_popup->zoom(), show ? 1. : closed);
    m_motion.start();
}

void MenuPopupBase::refresh()
{
    if (m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    styleSurface();
    const auto provider = m_provider;
    if (!m_popup->isVisible() || !provider || !parentItem() || !window())
        return;
    bool nested = false;
    for (auto *i = parentItem(); i; i = i->parentItem()) {
        auto *popup = qobject_cast<Popup *>(i);
        if (popup && qobject_cast<MenuPopupBase *>(popup->owner())) {
            nested = true;
            break;
        }
    }
    const bool focus = option("focusable");
    m_popup->setPolicy(focus, focus && !nested);
    attached(m_popup->contentItem(), "LayoutMirroring.enabled", m_direction->rtl(), this);
    auto *root = window()->contentItem();
    const qreal margin = provider->horizontalMargin();
    const qreal pad = m_surface ? metric("menu.verticalPadding") : 0;
    const qreal maxWidth = qMax<qreal>(0, root->width() - 2 * margin);
    m_column->arrange(m_column->width());
    const qreal w = qMin<qreal>(maxWidth, qCeil(m_column->implicitWidth()));
    m_column->arrange(w);
    m_column->setY(pad);
    const qreal extent = m_column->implicitHeight() + 2 * pad;
    const qreal h = qMin(extent, qMax<qreal>(0, root->height() - 2 * metric("menu.verticalMargin")));
    m_popup->setSize({w, h});
    if (m_surface)
        m_surface->setSize({w, h});
    m_view->setExtent({w, h}, extent, m_direction->rtl());
    const auto rect = parentItem()->mapRectToItem(root, parentItem()->boundingRect());
    const auto direction = m_direction->rtl() ? Qt::RightToLeft : Qt::LeftToRight;
    const auto active = [&] { return provider && m_provider == provider && m_popup->isVisible(); };
    if (!active())
        return;
    const QPointer<QObject> anchor = provider->position().value<QObject *>();
    const auto position = provider->calculate(rect, root->size(), direction, {w, h}, active);
    if (!active())
        return;
    if (provider->position().value<QObject *>() != anchor) {
        QMetaObject::invokeMethod(this, &MenuPopupBase::refresh, Qt::QueuedConnection);
        return;
    }
    m_popup->setPosition(position);
    if (!active())
        return;
    m_popup->setZoom(m_popup->zoom(), provider->transformOrigin());
    focusVisible(false);
}

QList<MenuItemBase *> MenuPopupBase::items() const
{
    QList<MenuItemBase *> found;
    auto visit = [&](auto &&self, QQuickItem *parent) -> void {
        const auto children = parent->childItems();
        for (auto *child : children) {
            if (!child->isVisible() || !child->isEnabled())
                continue;
            if (auto *item = qobject_cast<MenuItemBase *>(child))
                found << item;
            else
                self(self, child);
        }
    };
    visit(visit, m_column);
    return found;
}

void MenuPopupBase::focusVisible(bool initial)
{
    if (!m_present || !m_popup->focusable() || m_navigating || (!initial && !m_popup->hasActiveFocus()))
        return;
    MenuItemBase *first = nullptr;
    const auto list = items();
    for (auto *item : list) {
        const auto y = item->mapToItem(m_view, QPointF()).y();
        const bool shown = item->height() > 0 && y >= 0 && y + item->height() <= m_view->height();
        if (!initial && item->hasActiveFocus() && shown)
            return;
        if (shown && !first)
            first = item;
    }
    if (first && !m_view->moving())
        first->input()->forceActiveFocus(Qt::PopupFocusReason);
    else
        m_view->forceActiveFocus(Qt::PopupFocusReason);
}

void MenuPopupBase::navigate(QKeyEvent *event)
{
    if (!m_present)
        return;
    const auto key = event->key();
    const bool back = key == Qt::Key_Up || key == Qt::Key_Backtab || (key == Qt::Key_Tab && event->modifiers().testFlag(Qt::ShiftModifier));
    const bool forward = key == Qt::Key_Down || (key == Qt::Key_Tab && !back);
    const auto list = items();
    const int count = list.size();
    if (!count)
        return;
    int current = -1, next = -1;
    for (int i = 0; i < count; ++i) {
        if (list[i]->hasActiveFocus())
            current = i;
    }
    if (forward)
        next = (current + 1) % count;
    else if (back)
        next = (current <= 0 ? count : current) - 1;
    else if (key == Qt::Key_Home || key == Qt::Key_End)
        next = key == Qt::Key_Home ? 0 : count - 1;
    else if (!event->text().trimmed().isEmpty() && !(event->modifiers() & (Qt::ControlModifier | Qt::AltModifier | Qt::MetaModifier))) {
        for (int i = 1; i <= count; ++i) {
            int candidate = (current + i) % count;
            if (list[candidate]->accessibleName().startsWith(event->text(), Qt::CaseInsensitive)) {
                next = candidate;
                break;
            }
        }
    }
    if (next < 0)
        return;
    QScopedValueRollback guard(m_navigating, true);
    m_view->cancel();
    auto *item = list[next];
    item->input()->forceActiveFocus(back ? Qt::BacktabFocusReason : Qt::TabFocusReason);
    const qreal y = item->mapToItem(m_view->contentItem(), QPointF()).y();
    m_view->setContentY(qMin(y, qMax(m_view->contentY(), y + item->height() - m_view->height())));
    event->accept();
}

DropdownMenuPopup::DropdownMenuPopup(QQuickItem *parent) : MenuPopupBase(false, parent) {}

void DropdownMenuPopup::setPopupPositionProvider(DropdownMenuPopupPositionProvider *provider)
{
    if (m_provider == provider)
        return;
    useProvider(provider);
    refresh();
    emit popupPositionProviderChanged();
}
} // namespace md3e
