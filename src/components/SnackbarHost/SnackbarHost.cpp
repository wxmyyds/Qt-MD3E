#include "SnackbarHost.h"
#include "../Style/StateMotion.h"

#include "../Snackbar/Snackbar.h"
#include "../SnackbarDuration/SnackbarDuration.h"
#include "Appearance.h"

#include <QAccessible>
#include <QKeyEvent>
#include <QParallelAnimationGroup>
#include <QProperty>
#include <QPropertyAnimation>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlInfo>
#include <QQmlProperty>
#include <QQuickWindow>
#include <QTimer>

namespace md3e {

class SnackbarTimeout final : public QTimer {
    Q_OBJECT
    Q_PROPERTY(bool running READ isActive BINDABLE bindableActive)

  public:
    using QTimer::QTimer;
};

class SnackbarFrame final : public QQuickItem {
  public:
    using QQuickItem::QQuickItem;

  protected:
    // Only enabled for pointer input while the outgoing delegate is disabled.
    void mousePressEvent(QMouseEvent *event) override { event->accept(); }
};

SnackbarHost::SnackbarHost(QQuickItem *parent)
    : QQuickItem(parent), m_frame(new SnackbarFrame(this)), m_timeout(new SnackbarTimeout(this)),
      m_transition(new QParallelAnimationGroup(this)), m_fade(new QPropertyAnimation(m_frame, "opacity")),
      m_scale(new QPropertyAnimation(m_frame, "scale"))
{
    m_frame->setObjectName(QStringLiteral("snackbarFrame"));
    m_frame->setOpacity(0);
    m_timeout->setObjectName(QStringLiteral("snackbarTimeout"));
    m_timeout->setSingleShot(true);
    m_timeout->setTimerType(Qt::PreciseTimer);
    m_transition->addAnimation(m_fade);
    m_transition->addAnimation(m_scale);
    connect(m_transition, &QParallelAnimationGroup::finished, this, &SnackbarHost::finishTransition);
    connect(m_timeout, &QTimer::timeout, this, [this] {
        if (m_state && m_presented && m_state->currentRequest() == m_presented && m_presented->data)
            m_presented->data->dismiss();
    });
    connect(this, &QQuickItem::visibleChanged, this, &SnackbarHost::refresh);
    connect(this, &QQuickItem::windowChanged, this, [this](QQuickWindow *window) {
        disconnect(m_focusConnection);
        disconnect(m_visibilityConnection);
        m_opener = nullptr;
        if (window) {
            m_visibilityConnection = connect(window, &QWindow::visibleChanged, this, &SnackbarHost::refresh);
            m_focusConnection = connect(window, &QQuickWindow::activeFocusItemChanged, this, [this] {
                if (m_item && !m_closing)
                    rememberFocus();
            });
            rememberFocus();
        }
        refresh();
    });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SnackbarHost::updateMetrics);
    updateMetrics();
}

SnackbarHost::~SnackbarHost()
{
    // ~QQuickItem detaches from the window after the connection handles and
    // focus pointers have been destroyed.
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_focusConnection);
    disconnect(m_visibilityConnection);
    if (m_item)
        disconnect(m_item, nullptr, this, nullptr);
    if (m_state)
        disconnect(m_state, nullptr, this, nullptr);
    if (m_delegate)
        disconnect(m_delegate, nullptr, this, nullptr);
}

void SnackbarHost::componentComplete()
{
    QQuickItem::componentComplete();
    auto *context = qmlContext(this);
    QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
    QQmlProperty::write(m_frame, QStringLiteral("Accessible.role"), int(QAccessible::StatusBar), context);
    updateAccessibility();
    refresh();
}

void SnackbarHost::setHostState(SnackbarHostState *state)
{
    if (m_state == state)
        return;
    if (m_state)
        disconnect(m_state, nullptr, this, nullptr);
    m_state = state;
    if (state) {
        connect(state, &SnackbarHostState::currentSnackbarDataChanged, this, &SnackbarHost::refresh);
        connect(state, &QObject::destroyed, this, [this] {
            emit hostStateChanged();
            refresh();
        });
    }
    emit hostStateChanged();
    refresh();
}

QQmlComponent *SnackbarHost::snackbar()
{
    if (!m_default)
        return m_delegate;
    // Expose the native element as the default Component to QML readers. The
    // host itself constructs Snackbar directly and needs no engine or resource.
    if (!m_defaultComponent && qmlEngine(this)) {
        m_defaultComponent = new QQmlComponent(qmlEngine(this), QLatin1StringView("MD3E.Components"),
                                              QLatin1StringView("Snackbar"), this);
    }
    return m_defaultComponent;
}

void SnackbarHost::setSnackbar(QQmlComponent *delegate)
{
    const bool useDefault = delegate && delegate == m_defaultComponent;
    if (m_default == useDefault && (useDefault || m_delegate == delegate))
        return;
    if (m_delegate)
        disconnect(m_delegate, nullptr, this, nullptr);
    m_delegateChanged = true;
    m_default = useDefault;
    m_delegate = useDefault ? nullptr : delegate;
    if (m_delegate) {
        connect(m_delegate, &QObject::destroyed, this, [this] {
            m_delegateChanged = true;
            emit snackbarChanged();
            refresh();
        });
        connect(m_delegate, &QQmlComponent::statusChanged, this, &SnackbarHost::refresh);
    }
    emit snackbarChanged();
    refresh();
}

void SnackbarHost::updateMetrics()
{
    m_margin = Appearance::token("snackbar.margin").toReal();
    m_maximumWidth = Appearance::token("snackbar.maximumWidth").toReal();
    m_hiddenScale = Appearance::token("snackbar.hiddenScale").toReal();
    if (!m_item)
        m_frame->setScale(m_hiddenScale);
    setImplicitWidth(m_maximumWidth + 2 * m_margin);
    layoutFrame();
}

void SnackbarHost::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickItem::geometryChange(geometry, previous);
    if (geometry.size() != previous.size())
        layoutFrame();
}

void SnackbarHost::layoutFrame()
{
    const qreal w = qMax<qreal>(0, qMin(m_maximumWidth, width() - 2 * m_margin));
    m_frame->setWidth(w);
    if (m_item)
        m_item->setWidth(w);
    const qreal h = m_item ? m_item->height() : 0;
    setImplicitHeight(m_item ? h + 2 * m_margin : 0);
    m_frame->setHeight(h);
    m_frame->setPosition({(width() - w) / 2, height() - h - m_margin});
}

void SnackbarHost::rememberFocus()
{
    auto *focused = window() ? window()->activeFocusItem() : nullptr;
    if (focused && focused != this && !isAncestorOf(focused))
        m_opener = focused;
}

void SnackbarHost::keyPressEvent(QKeyEvent *event)
{
    if (event->key() == Qt::Key_Escape && m_presented && m_presented->data && !m_closing) {
        event->accept();
        m_presented->data->dismiss();
        return;
    }
    QQuickItem::keyPressEvent(event);
}

bool SnackbarHost::canPresent() const
{
    return isVisible() && window() && window()->isVisible();
}

void SnackbarHost::refresh()
{
    if (!isComponentComplete() || m_closing)
        return;
    const auto current = m_state ? m_state->currentRequest() : nullptr;
    if (m_item) {
        if (!m_delegateChanged && m_presented == current && canPresent())
            return;
        m_timeout->stop();
        m_closing = true;
        auto *focus = window() ? window()->activeFocusItem() : nullptr;
        if (focus && (focus == this || isAncestorOf(focus)) && m_opener && m_opener->isEnabled()
            && m_opener->isVisible() && m_opener->window() == window()) {
            m_opener->forceActiveFocus(focus->property("visualFocus").toBool() ? Qt::TabFocusReason : Qt::OtherFocusReason);
        }
        m_item->setEnabled(false);
        m_frame->setAcceptedMouseButtons(Qt::LeftButton);
        updateAccessibility();
        animate(false);
    } else if (current && canPresent() && !m_scheduled) {
        // A delegate may finish the request in Component.onCompleted. Never
        // construct its successor on that stack or during a queue notification.
        m_scheduled = true;
        QMetaObject::invokeMethod(this, &SnackbarHost::present, Qt::QueuedConnection);
    }
}

QQuickItem *SnackbarHost::createDelegate(SnackbarData *data)
{
    if (m_default) {
        auto *item = new Snackbar(m_frame);
        if (auto *context = qmlContext(this))
            QQmlEngine::setContextForObject(item, context);
        item->setWidth(m_frame->width());
        item->setSnackbarData(data);
        return item;
    }
    auto *component = m_delegate.data();
    if (!component || !component->isReady())
        return nullptr;
    auto *context = component->creationContext();
    QPointer<QObject> object = component->beginCreate(context ? context : component->engine()->rootContext());
    if (!object)
        return nullptr;
    auto *item = qobject_cast<QQuickItem *>(object.data());
    const bool acceptsData = item && item->metaObject()->indexOfProperty("snackbarData") >= 0;
    if (acceptsData) {
        item->setParent(m_frame);
        item->setParentItem(m_frame);
        component->setInitialProperties(item, {{QStringLiteral("snackbarData"), QVariant::fromValue(data)},
                                               {QStringLiteral("width"), m_frame->width()}});
    }
    component->completeCreate();
    if (!object)
        return nullptr;
    if (!acceptsData || component->isError()) {
        qmlWarning(this) << "SnackbarHost.snackbar must accept snackbarData: " << component->errorString();
        object->deleteLater();
        return nullptr;
    }
    return item;
}

void SnackbarHost::present()
{
    m_scheduled = false;
    if (m_item || m_closing || !m_state || !m_state->currentSnackbarData() || !canPresent())
        return;
    rememberFocus();
    const auto request = m_state->currentRequest();
    m_delegateChanged = false;
    auto *item = createDelegate(request->data);
    if (!item)
        return;
    if (m_delegateChanged || !m_state || m_state->currentRequest() != request || !canPresent()) {
        item->setVisible(false);
        item->deleteLater();
        return;
    }
    m_presented = request;
    m_item = item;
    connect(item, &QQuickItem::heightChanged, this, &SnackbarHost::layoutFrame);
    layoutFrame();
    updateAccessibility();
    auto *visuals = request->data->visuals();
    if (visuals && !m_closing) {
        QAccessibleAnnouncementEvent announcement(m_frame, visuals->message());
        QAccessible::updateAccessibility(&announcement);
        if (visuals->duration() != SnackbarDuration::Indefinite)
            m_timeout->start(visuals->duration() == SnackbarDuration::Long ? 10000 : 4000);
    }
    if (!m_closing)
        animate(true);
}

void SnackbarHost::updateAccessibility()
{
    if (auto *context = qmlContext(this); context && context->isValid())
        QQmlProperty::write(m_frame, QStringLiteral("Accessible.ignored"), !m_item || m_closing, context);
}

static void configureMotion(QPropertyAnimation *animation, const char *path, qreal from, qreal to)
{
    const auto *motion = Appearance::token(path).value<QObject *>();
    animation->setDuration(motion->property("duration").toInt());
    const auto type = QEasingCurve::Type(motion->property("type").toInt());
    animation->setEasingCurve(detail::stateMotionCurve(type, motion->property("bezierCurve")));
    animation->setStartValue(from);
    animation->setEndValue(to);
}

void SnackbarHost::animate(bool entering)
{
    m_transition->stop();
    configureMotion(m_fade, "snackbar.fade", m_frame->opacity(), entering ? 1 : 0);
    configureMotion(m_scale, "snackbar.scale", m_frame->scale(), entering ? 1 : m_hiddenScale);
    m_transition->start();
}

void SnackbarHost::finishTransition()
{
    if (!m_closing)
        return;
    if (m_item) {
        disconnect(m_item, nullptr, this, nullptr);
        m_item->setVisible(false);
        m_item->deleteLater();
        m_item = nullptr;
    }
    m_presented.reset();
    m_closing = false;
    m_frame->setAcceptedMouseButtons(Qt::NoButton);
    layoutFrame();
    refresh();
}

} // namespace md3e

#include "SnackbarHost.moc"
