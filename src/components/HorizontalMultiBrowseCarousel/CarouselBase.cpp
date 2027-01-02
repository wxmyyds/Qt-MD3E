#include "CarouselBase.h"

#include "Appearance.h"

#include <QAccessible>
#include <QGuiApplication>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlInfo>
#include <QQmlProperty>
#include <QQuickWindow>
#include <QScopedValueRollback>
#include <utility>

namespace md3e {

// The slot clips the interpolated slice; the delegate continues to lay out at
// its full width. Its parent is also the public per-item drawing context.
class CarouselSlot : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(int itemIndex READ itemIndex CONSTANT)
    Q_PROPERTY(QObject *carouselItemDrawInfo READ info CONSTANT)
    Q_PROPERTY(qreal size READ visibleWidth NOTIFY metricsChanged)
    Q_PROPERTY(qreal minSize READ minimum NOTIFY metricsChanged)
    Q_PROPERTY(qreal maxSize READ width NOTIFY metricsChanged)
    Q_PROPERTY(QRectF maskRect READ maskRect NOTIFY metricsChanged)
  public:
    static QQuickItem *makeClip(QQuickItem *view)
    {
        auto *clip = new QQuickItem(view);
        clip->setClip(true);
        clip->setFlag(ItemIsFocusScope);
        return clip;
    }
    explicit CarouselSlot(int index, QQuickItem *view)
        : QQuickItem(makeClip(view)), m_index(index) {}
    // Destroy the content before Qt detaches it from its binding context.
    ~CarouselSlot() override { delete m_delegate.data(); }
    int itemIndex() const { return m_index; }
    QObject *info() { return this; }
    qreal visibleWidth() const { return parentItem()->width(); }
    qreal minimum() const { return m_minimum; }
    QRectF maskRect() const { return {-x(), 0, visibleWidth(), height()}; }
    void populate(QQmlComponent *component)
    {
        auto *context = component->creationContext();
        QObject *object = component->beginCreate(context ? context : component->engine()->rootContext());
        if (!object) {
            qmlWarning(component) << component->errorString();
            return;
        }
        object->setParent(this);
        m_delegate = qobject_cast<QQuickItem *>(object);
        if (m_delegate) {
            m_delegate->setParentItem(this);
            m_delegate->setSize(size());
        } else {
            qmlWarning(component) << "Carousel content must create a visual item";
        }
        component->completeCreate();
        if (component->isError())
            qmlWarning(component) << component->errorString();
    }
    void place(const QRectF &rect, qreal full, qreal minimum, bool visible)
    {
        auto *clip = parentItem();
        const bool changed = rect.size() != clip->size() || width() != full || m_minimum != minimum;
        clip->setPosition(rect.topLeft());
        clip->setSize(rect.size());
        clip->setVisible(visible);
        clip->setEnabled(visible);
        if (!changed)
            return;
        m_minimum = minimum;
        setX((rect.width() - full) / 2);
        setSize({full, rect.height()});
        if (m_delegate)
            m_delegate->setSize(size());
        emit metricsChanged();
    }
  signals:
    void metricsChanged();
  private:
    const int m_index;
    qreal m_minimum = 0;
    QPointer<QQuickItem> m_delegate;
};

CarouselBase::CarouselBase(Mode mode, QQuickItem *parent)
    : QQuickItem(parent), m_mode(mode), m_view(new QQuickItem(this)),
      m_fling(mode == Uncontained ? QStringLiteral("noSnap") : QStringLiteral("singleAdvance")),
      m_padding(QVariantMap{{"start", 0}, {"end", 0}, {"top", 0}, {"bottom", 0}}),
      m_rtl(QGuiApplication::isRightToLeft())
{
    setFlag(ItemIsFocusScope);
    setFocusPolicy(Qt::TabFocus);
    setClip(true);
    m_view->setClip(true);
    setAcceptedMouseButtons(Qt::LeftButton);
    setFiltersChildMouseEvents(true);
    m_wheelEnd.setSingleShot(true);
    connect(&m_wheelEnd, &QTimer::timeout, this, [this] {
        if (m_fling == QLatin1String("noSnap"))
            sync();
        else
            settle(offsetAt(qRound(m_page)), 0);
    });
    connect(this, &QQuickItem::enabledChanged, this, &CarouselBase::handleDisabled);
    connect(this, &QQuickItem::windowChanged, this, &CarouselBase::observeProvider);
    connect(this, &QQuickItem::activeFocusChanged, this, [this] {
        if (m_state && !m_state->isScrollInProgress() && hasActiveFocus()) {
            if (!m_pressed)
                m_focusReason = Qt::TabFocusReason;
            focusCurrent();
        }
    });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &CarouselBase::refreshTokens);
    refreshTokens();
}

CarouselBase::~CarouselBase()
{
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_frameConnection);
    if (m_state)
        disconnect(m_state, nullptr, this, nullptr);
    if (m_content)
        disconnect(m_content, nullptr, this, nullptr);
    if (m_state && m_state->isScrollInProgress())
        m_state->setScrolling(false);
}

void CarouselBase::componentComplete()
{
    QQuickItem::componentComplete();
    auto *context = qmlContext(this);
    QQmlProperty::write(this, QStringLiteral("Accessible.role"), int(QAccessible::List), context);
    QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
    QQmlProperty mirror(this, QStringLiteral("LayoutMirroring.enabled"), context);
    if (mirror.connectNotifySignal(this, SLOT(updateMirror())))
        m_rtl = mirror.read().toBool();
    layout();
}

void CarouselBase::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        layout();
}

void CarouselBase::updateMirror()
{
    const bool mirrored = QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), qmlContext(this)).toBool();
    if (m_rtl != mirrored) {
        m_rtl = mirrored;
        layout();
    }
}

void CarouselBase::refreshTokens()
{
    const auto update = [](qreal &value, const char *path) {
        const qreal next = Appearance::token(path).toReal();
        if (value == next)
            return false;
        value = next;
        return true;
    };
    bool changed = update(m_defaultHeight, "carousel.itemHeight");
    changed |= update(m_defaultWidth, "carousel.preferredItemWidth");
    changed |= update(m_anchor, "carousel.anchorSize");
    if (!m_spacingOverride && update(m_spacing, "carousel.spacing")) {
        changed = true;
        emit itemSpacingChanged();
    }
    if (!m_minOverride && update(m_minSmall, "carousel.minimumSmallWidth")) {
        changed = true;
        emit minSmallItemWidthChanged();
    }
    if (!m_maxOverride && update(m_maxSmall, "carousel.maximumSmallWidth")) {
        changed = true;
        emit maxSmallItemWidthChanged();
    }
    if (changed)
        layout();
}

void CarouselBase::observeProvider()
{
    disconnect(m_frameConnection);
    // A count closure can read arbitrary model properties without changing
    // its own identity. Recheck on actual scene frames, never drive idle frames.
    if (window() && m_state && m_state->itemCount().isCallable()) {
        m_frameConnection = connect(window(), &QQuickWindow::afterAnimating, this, [this] {
            if (m_state && m_state->count() != m_count)
                layout();
        });
    }
}

void CarouselBase::setCarouselState(CarouselState *state)
{
    if (m_state == state)
        return;
    auto *previous = m_state.data();
    if (previous)
        disconnect(previous, nullptr, this, nullptr);
    interrupt();
    m_requested = -1;
    m_state = state;
    if (state) {
        connect(state, &CarouselState::_jumpRequested, this, [this, state](int item, bool animated) {
            // A closure can change its count before the next scene frame.
            if (state->itemCount().isCallable() && state->count() != m_count)
                layout();
            if (state == m_state)
                positionAt(item, animated);
        });
        connect(state, &CarouselState::_countChanged, this, &CarouselBase::layout);
        connect(state, &CarouselState::itemCountChanged, this, &CarouselBase::observeProvider);
        connect(state, &QObject::destroyed, this, [this] {
            observeProvider();
            layout();
            emit carouselStateChanged();
        });
    }
    if (previous)
        previous->setScrolling(false);
    if (m_state != state)
        return;
    observeProvider();
    layout();
    emit carouselStateChanged();
}

void CarouselBase::setContent(QQmlComponent *content)
{
    if (m_content == content)
        return;
    if (m_content)
        disconnect(m_content, nullptr, this, nullptr);
    m_content = content;
    m_resetDelegates = true;
    if (content) {
        connect(content, &QQmlComponent::statusChanged, this, &CarouselBase::updateDelegates);
        connect(content, &QObject::destroyed, this, [this] {
            updateDelegates();
            emit contentChanged();
        });
    }
    if (isComponentComplete())
        updateDelegates();
    emit contentChanged();
}

void CarouselBase::setContentPadding(const QVariant &value)
{
    if (m_padding == value)
        return;
    if (auto *old = m_padding.value<QObject *>())
        disconnect(old, nullptr, this, SLOT(updatePadding()));
    disconnect(m_paddingDestroyed);
    m_padding = value;
    if (auto *object = value.value<QObject *>()) {
        m_paddingDestroyed = connect(object, &QObject::destroyed, this, [this] {
            m_padding.clear();
            updatePadding();
            emit contentPaddingChanged();
        });
        for (const auto *side : {"start", "top", "end", "bottom"})
            QQmlProperty(object, QString::fromLatin1(side)).connectNotifySignal(this, SLOT(updatePadding()));
    }
    updatePadding();
    emit contentPaddingChanged();
}

void CarouselBase::updatePadding()
{
    auto *object = m_padding.value<QObject *>();
    const auto map = m_padding.toMap();
    const auto side = [&](const char *name) { return (object ? object->property(name) : map.value(QString::fromLatin1(name))).toReal(); };
    const QMarginsF insets(side("start"), side("top"), side("end"), side("bottom"));
    if (insets == m_insets)
        return;
    m_insets = insets;
    layout();
}

void CarouselBase::setPreferredItemWidth(qreal value)
{
    if (m_preferred == value)
        return;
    m_preferred = value;
    layout();
    emit preferredItemWidthChanged();
}

void CarouselBase::setItemSpacing(qreal value)
{
    m_spacingOverride = true;
    if (m_spacing == value)
        return;
    m_spacing = value;
    layout();
    emit itemSpacingChanged();
}

void CarouselBase::resetItemSpacing()
{
    m_spacingOverride = false;
    refreshTokens();
}

void CarouselBase::setMinSmallItemWidth(qreal value)
{
    m_minOverride = true;
    if (m_minSmall == value)
        return;
    m_minSmall = value;
    layout();
    emit minSmallItemWidthChanged();
}

void CarouselBase::resetMinSmallItemWidth()
{
    m_minOverride = false;
    refreshTokens();
}

void CarouselBase::setMaxSmallItemWidth(qreal value)
{
    m_maxOverride = true;
    if (m_maxSmall == value)
        return;
    m_maxSmall = value;
    layout();
    emit maxSmallItemWidthChanged();
}

void CarouselBase::resetMaxSmallItemWidth()
{
    m_maxOverride = false;
    refreshTokens();
}

void CarouselBase::setFlingBehavior(const QString &value)
{
    if (m_fling == value)
        return;
    m_fling = value;
    emit flingBehaviorChanged();
}

void CarouselBase::setUserScrollEnabled(bool value)
{
    if (m_scrollEnabled == value)
        return;
    m_scrollEnabled = value;
    handleDisabled();
    emit userScrollEnabledChanged();
}

void CarouselBase::updateDelegates()
{
    m_delegatesDirty = true;
    if (m_updatingDelegates)
        return;
    QScopedValueRollback guard(m_updatingDelegates, true);
    while (m_delegatesDirty) {
        m_delegatesDirty = false;
        updateWindow();
    }
}

void CarouselBase::updateWindow()
{
    const bool reset = std::exchange(m_resetDelegates, false);
    const auto &a = m_arrangement;
    const int first = qBound(0, int(m_page) - m_center, m_run);
    const int count = m_content && m_content->isReady()
        ? int(qMin<qint64>(m_count, qint64(a.largeCount) + a.mediumCount + a.smallCount + 4)) : 0;
    const int start = qBound(0, first - 2, m_count - count);
    for (auto it = m_slots.begin(); it != m_slots.end();) {
        if (reset || it.key() < start || it.key() >= start + count) {
            auto *clip = it.value()->parentItem();
            it = m_slots.erase(it);
            // The delegate itself may have requested this jump or replacement.
            clip->setParentItem(nullptr);
            clip->deleteLater();
        } else {
            ++it;
        }
    }
    const qreal minimum = a.small ? a.small : a.medium ? a.medium : a.large;
    for (int i = start; !m_delegatesDirty && i < start + count; ++i) {
        auto *slot = static_cast<CarouselSlot *>(m_slots.value(i));
        const bool create = !slot;
        if (create) {
            slot = new CarouselSlot(i, m_view);
            m_slots.insert(i, slot);
            if (auto *next = m_slots.value(i + 1))
                slot->parentItem()->stackBefore(next->parentItem());
        }
        const auto bounds = metrics(i);
        const qreal x = m_rtl ? m_view->width() - bounds.x - bounds.size : bounds.x;
        const bool visible = m_view->height() > 0 && qMin(x + bounds.size, m_view->width()) > qMax(x, 0.);
        slot->place({x, 0, bounds.size, m_view->height()}, a.large, minimum, visible);
        if (create && m_content)
            slot->populate(m_content);
    }
}

void CarouselBase::focusCurrent()
{
    if (!m_state || !hasActiveFocus() || !window() || window()->activeFocusItem() != this)
        return;
    auto *slot = m_slots.value(m_state->currentItem());
    if (!slot || !slot->isEnabled())
        return;
    auto *target = slot->parentItem()->nextItemInFocusChain();
    if (target && slot->isAncestorOf(target))
        target->forceActiveFocus(m_focusReason);
}

void CarouselBase::sync()
{
    if (!m_state)
        return;
    const int stop = qRound(m_page);
    auto *state = m_state.data();
    state->setCurrentItem(m_count ? itemAt(stop) : 0);
    if (state != m_state || stop != qRound(m_page))
        return;
    state->setOffsetFraction(m_page - stop);
    if (state != m_state)
        return;
    state->setScrolling(m_dragging || m_animation.state() == QAbstractAnimation::Running || m_wheelEnd.isActive());
    if (state == m_state && !state->isScrollInProgress()) {
        focusCurrent();
        m_focusReason = Qt::OtherFocusReason;
    }
}

} // namespace md3e

#include "CarouselBase.moc"
