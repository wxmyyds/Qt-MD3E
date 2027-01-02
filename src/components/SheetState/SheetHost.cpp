#include "SheetHost.h"

#include "SheetPopup.h"
#include "SheetScroll.h"
#include "SheetSurface.h"
#include "Appearance.h"
#include "ColorPalette.h"

#include <QKeyEvent>
#include <QQmlContext>
#include <QQmlProperty>
#include <QQuickWindow>
#include <QScopedValueRollback>
#include <QSet>

namespace md3e {

SheetHost::SheetHost(bool side, bool modal, QQuickItem *parent)
    : QQuickItem(parent), m_panel(new SheetSurface(this)), m_side(side), m_modal(modal),
      m_spec(side ? Appearance::instance()->sideSheet() : Appearance::instance()->bottomSheet()),
      m_view(new SheetPopup(this, modal)), m_state(new SheetState(this)),
      m_properties(modal ? new ModalBottomSheetProperties(this) : nullptr)
{
    m_panel->setParentItem(m_view);
    m_panel->setObjectName(side ? QStringLiteral("sideSheetPanel") : QStringLiteral("sheetPanel"));
    if (side) m_state->setEnabledValues({int(SheetValue::Hidden), int(SheetValue::Expanded)});
}

SheetHost::~SheetHost()
{
    if (m_window) {
        m_window->removeEventFilter(this);
        disconnect(m_window, nullptr, this, nullptr);
    }
    m_complete = false;
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_scroll, nullptr, this, nullptr);
    if (m_presented) present(false);
    releaseState();
    m_view->setParentItem(nullptr);
}

void SheetHost::initialize(SheetScroll *scroll)
{
    m_scroll = scroll;
    m_scroll->setObjectName(m_side ? QStringLiteral("sideSheetScroll") : QStringLiteral("sheetScroll"));
    m_panel->setScroll(scroll);
    connect(scroll, &SheetScroll::contentHeightChanged, this, [this] {
        layout();
        QMetaObject::invokeMethod(this, &SheetHost::focusChanged, Qt::QueuedConnection);
    });
    connect(this, &QQuickItem::visibleChanged, this, &SheetHost::syncAvailability);
    connect(this, &QQuickItem::enabledChanged, this, &SheetHost::syncAvailability);
    connect(this, &QQuickItem::windowChanged, this, &SheetHost::setupWindow);
    connect(this, &QQuickItem::parentChanged, this, &SheetHost::setupParent);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SheetHost::refresh);
    m_complete = true;
    connectState();
    setupParent();
    refresh();
    if (window()) {
        // A QML instance calls classBegin before the event loop returns.
        // A directly constructed item may also set its slots immediately.
        QMetaObject::invokeMethod(this, [this] {
            if (m_complete && !m_window) setupWindow(window());
        }, Qt::QueuedConnection);
    }
}

void SheetHost::classBegin()
{
    QQuickItem::classBegin();
    m_complete = false;
}

void SheetHost::componentComplete()
{
    QQuickItem::componentComplete();
    m_complete = true;
    if (auto *context = qmlContext(this)) {
        QQmlProperty(this, QStringLiteral("LayoutMirroring.enabled"), context).connectNotifySignal(this, SLOT(mirror()));
        QQmlProperty::write(m_view, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
        if (m_side && !m_modal)
            QQmlProperty::write(this, QStringLiteral("Layout.fillHeight"), true, context);
        mirror();
    }
    if (m_state) m_state->attach(this, m_side);
    completeSlots();
    refresh();
    setupWindow(window());
}

void SheetHost::mirror()
{
    auto *context = qmlContext(this);
    const bool rtl = QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), context).toBool();
    QQmlProperty::write(m_view, QStringLiteral("LayoutMirroring.enabled"), rtl, context);
    if (m_rtl == rtl) return;
    m_rtl = rtl;
    layout();
    emit mirroringChanged();
}

void SheetHost::setupParent()
{
    disconnect(m_roomChange);
    if (m_side && !m_modal && parentItem())
        m_roomChange = connect(parentItem(), &QQuickItem::widthChanged, this, &SheetHost::layout);
    layout();
}

void SheetHost::setupWindow(QQuickWindow *window)
{
    if (!m_complete) return;
    if (m_window) {
        m_window->removeEventFilter(this);
        disconnect(m_window, nullptr, this, nullptr);
        if (m_presented) present(false);
    }
    m_window = window;
    m_available = false;
    if (window) {
        window->installEventFilter(this);
        connect(window, &QQuickWindow::activeFocusItemChanged, this, &SheetHost::focusChanged);
        if (m_modal) {
            connect(window, &QWindow::widthChanged, this, &SheetHost::layout);
            connect(window, &QWindow::heightChanged, this, &SheetHost::layout);
            // Qt Quick Controls supplies Overlay as an attached public QML
            // property. Plain QQuickWindows have a scene root instead.
            QQuickItem *overlay = nullptr;
            if (auto *context = qmlContext(this))
                overlay = QQmlProperty::read(this, QStringLiteral("Overlay.overlay"), context).value<QQuickItem *>();
            m_view->attach(overlay ? overlay : window->contentItem());
        }
    } else if (m_modal) {
        m_view->attach(nullptr);
    }
    syncAvailability();
}

void SheetHost::connectState()
{
    if (!m_state) return;
    connect(m_state, &SheetState::frameChanged, this, &SheetHost::layout);
    connect(m_state, &SheetState::dismissed, this, &SheetHost::dismissRequest);
    connect(m_state, &SheetState::targetValueChanged, this, [this] {
        if (!m_side && m_state && m_state->targetValue() != SheetValue::Expanded)
            m_scroll->moveTo(0);
        layout();
    });
    connect(m_state, &QObject::destroyed, this, [this] {
        m_state.clear();
        syncAvailability();
        emit sheetStateChanged();
    });
    if (m_complete) m_state->attach(this, m_side);
}

void SheetHost::releaseState()
{
    if (!m_state) return;
    disconnect(m_state, nullptr, this, nullptr);
    m_panel->cancel();
    m_state->detach(this);
}

void SheetHost::setSheetState(SheetState *state)
{
    if (m_state == state) return;
    releaseState();
    m_state = state;
    connectState();
    syncAvailability();
    emit sheetStateChanged();
}

void SheetHost::setContent(QQmlComponent *component)
{
    if (component == m_content) return;
    m_content = component;
    layout();
    emit contentChanged();
}

QQuickItem *SheetHost::panelItem() const { return m_panel; }
void SheetHost::setShape(qreal value) { m_shapeOverride = value; refresh(); }
void SheetHost::setContainerColor(QColor value) { m_containerOverride = value; refresh(); }
void SheetHost::setContentColor(QColor value) { m_inkOverride = value; refresh(); }
void SheetHost::setTonalElevation(qreal value) { m_toneOverride = value; refresh(); }
void SheetHost::setScrimColor(QColor value) { m_scrimOverride = value; refresh(); }

bool SheetHost::backHandlerEnabled() const
{
    return m_modal ? !m_properties || m_properties->shouldDismissOnBackPress() : m_back;
}

void SheetHost::setBackHandlerEnabled(bool enabled)
{
    if (m_back == enabled) return;
    m_back = enabled;
    emit backHandlerEnabledChanged();
}

void SheetHost::setProperties(ModalBottomSheetProperties *value)
{
    if (m_properties == value) return;
    m_properties = value;
    emit propertiesChanged();
}

void SheetHost::refresh()
{
    const auto assign = [this](auto &field, const auto &next, auto changed) {
        if (field == next) return;
        field = next;
        emit (this->*changed)();
    };
    assign(m_shape, m_shapeOverride.value_or(!m_side || m_modal || detachedPanel() ? metric("corner") : 0),
           &SheetHost::shapeChanged);
    assign(m_container, m_containerOverride.value_or(ink(!m_side ? "containerColor" : m_modal ? "modalColor" : "standardColor")),
           &SheetHost::containerColorChanged);
    assign(m_ink, m_inkOverride.value_or(ink("contentColor")), &SheetHost::contentColorChanged);
    assign(m_tone, m_toneOverride.value_or(!m_side && !m_modal ? metric("tonalElevation") : 0),
           &SheetHost::tonalElevationChanged);
    if (m_modal)
        assign(m_scrim, m_scrimOverride.value_or(ColorPalette::applyAlpha(ink("scrimColor"), metric("scrimOpacity"))),
               &SheetHost::scrimColorChanged);
    resolveVariant();
    layout();
}

void SheetHost::geometryChange(const QRectF &geometry, const QRectF &old)
{
    QQuickItem::geometryChange(geometry, old);
    if (geometry.size() != old.size()) layout();
}

void SheetHost::syncAvailability()
{
    if (!m_complete) return;
    const bool available = isEnabled() && isVisible() && m_window && m_state;
    const bool opening = !m_available && available && m_modal && !m_state->present();
    m_available = available;
    if (!available) m_panel->cancel();
    layout();
    if (opening && m_state && m_state->targetValue() == SheetValue::Hidden) m_state->show();
}

void SheetHost::layout()
{
    if (!m_complete) return;
    if (m_inLayout) {
        m_pending = true;
        return;
    }
    QScopedValueRollback<bool> guard(m_inLayout, true);
    do {
        m_pending = false;
        layoutOnce();
    } while (m_pending);
}

void SheetHost::layoutOnce()
{
    const QSizeF size = m_modal && m_window ? QSizeF(m_window->size()) : this->size();
    const auto *state = m_state.data();
    const bool show = state && state->present() && (!m_modal || m_available);
    const bool leaving = show && !state->dragging() && state->targetValue() == SheetValue::Hidden;
    m_view->configure(size, m_scrim, show && !leaving);
    if (leaving && containsFocus()) {
        if (m_modal) m_view->forceActiveFocus(Qt::OtherFocusReason);
        else forceActiveFocus(Qt::OtherFocusReason);
    }
    m_panel->setEnabled(isEnabled() && !leaving);
    const auto previous = m_scroll->size();
    layoutPanel(size.width(), size.height());
    // Measuring anchors can synchronously rebind sheetState. The pending
    // layout pass will compute visibility for the replacement state.
    if (state != m_state.data()) return;
    if (show != m_presented) present(show);
    if (show && !leaving && previous != m_scroll->size())
        focusChanged();
}

void SheetHost::present(bool show)
{
    m_presented = show;
    if (show) {
        m_opener = m_window ? m_window->activeFocusItem() : nullptr;
        m_keyboard = m_opener && m_opener->property("visualFocus").toBool();
        m_panel->setVisible(true);
        if (m_modal) {
            m_view->raise();
            m_view->forceActiveFocus(Qt::OtherFocusReason);
            QMetaObject::invokeMethod(this, &SheetHost::focusFirst, Qt::QueuedConnection);
        }
    } else {
        restoreFocus();
        m_panel->setVisible(false);
        if (m_modal) m_view->setVisible(false);
        m_opener.clear();
    }
}

void SheetHost::restoreFocus()
{
    if (!m_opener || !m_opener->isVisible() || !m_opener->isEnabled() || m_opener->window() != window()) return;
    if (containsFocus() || (m_modal ? m_view->hasActiveFocus() : hasActiveFocus())) {
        QScopedValueRollback<bool> guard(m_restoring, true);
        m_opener->forceActiveFocus(m_keyboard ? Qt::TabFocusReason : Qt::OtherFocusReason);
    }
}

bool SheetHost::containsFocus() const
{
    if (!m_window) return false;
    auto *item = m_window->activeFocusItem();
    return item && (item == m_panel || m_panel->isAncestorOf(item));
}

bool SheetHost::topmost() const
{
    if (!m_window || !isVisible() || !isEnabled() || !m_presented) return false;
    if (m_modal) return m_view->topmost();
    for (auto *item = m_window->activeFocusItem(); item; item = item->parentItem()) {
        if (item == m_view) return true;
        if (qobject_cast<SheetPopup *>(item)) return false;
    }
    return true;
}

void SheetHost::focusFirst()
{
    if (topmost() && m_state && m_state->targetValue() != SheetValue::Hidden)
        m_panel->focusFirst(m_keyboard ? Qt::TabFocusReason : Qt::OtherFocusReason);
}

void SheetHost::focusChanged()
{
    if (!m_complete || !m_presented || m_restoring || !m_window || !m_state || m_state->dragging()) return;
    auto *item = m_window->activeFocusItem();
    if (!m_scroll->containsItem(item)) return;
    if (m_scroll->height() <= 0) m_panel->focusFirst(Qt::TabFocusReason);
    else m_scroll->reveal(item);
}

bool SheetHost::eventFilter(QObject *watched, QEvent *event)
{
    if (watched != m_window || (event->type() != QEvent::KeyPress && event->type() != QEvent::ShortcutOverride)
        || !m_state || !topmost()) return false;
    auto *key = static_cast<QKeyEvent *>(event);
    const bool escape = key->key() == Qt::Key_Escape || key->key() == Qt::Key_Back;
    const bool page = key->key() == Qt::Key_PageDown || key->key() == Qt::Key_PageUp;
    const bool tab = key->key() == Qt::Key_Tab || key->key() == Qt::Key_Backtab;
    if (!(escape && (m_modal || backHandlerEnabled())) && !(page && containsFocus()) && !(m_modal && tab)) return false;
    event->accept();
    if (event->type() == QEvent::ShortcutOverride || !m_panel->isEnabled()) return true;
    if (escape) {
        if (backHandlerEnabled() && !key->isAutoRepeat()) m_state->back();
    } else if (page) {
        m_scroll->moveTo(m_scroll->contentY() + (key->key() == Qt::Key_PageDown ? 1 : -1) * m_scroll->height());
    } else {
        const bool forward = key->key() == Qt::Key_Tab && !key->modifiers().testFlag(Qt::ShiftModifier);
        auto *first = m_window->activeFocusItem();
        if (!first) first = m_panel;
        auto *next = first;
        // The focused panel need not itself be a Tab stop. Without a
        // focusable child the chain can cycle entirely outside the sheet.
        QSet<QQuickItem *> visited;
        while (next && !visited.contains(next)) {
            visited.insert(next);
            next = next->nextItemInFocusChain(forward);
            if (next && m_panel->isAncestorOf(next)) {
                next->forceActiveFocus(forward ? Qt::TabFocusReason : Qt::BacktabFocusReason);
                break;
            }
        }
    }
    return true;
}

} // namespace md3e
