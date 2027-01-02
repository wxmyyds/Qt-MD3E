#include "ButtonGroup.h"
#include "ButtonGroupMenu.h"
#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonStyle.h"
#include "../ButtonGroupDefaults/ButtonGroupDefaults.h"
#include "../ButtonGroupDefaults/ButtonGroupOverflowIndicator.h"
#include "../TooltipBox/MessageItems.h"

#include <QQmlContext>
#include <QScopedValueRollback>

namespace md3e {

ButtonGroup::ButtonGroup(QQuickItem *parent)
    : QQuickItem(parent), m_host(new QQuickItem(this)), m_overflow(new ComponentSlot(this)),
      m_direction(new message::Direction(this))
{
    // ButtonBase and ButtonToggle suppress standalone shadows in this host.
    m_host->setProperty("_isButtonGroup", true);
    m_overflow->setVisible(false);
    connect(m_host, &QQuickItem::childrenChanged, this, [this] {
        syncItems();
        // Repeater can stack a delegate after adding it to the visual parent.
        polish();
    });
    connect(m_overflow, &ComponentSlot::itemChanged, this, &ButtonGroup::layout);
    connect(m_overflow, &QQuickItem::implicitWidthChanged, this, &ButtonGroup::layout);
    connect(m_overflow, &QQuickItem::implicitHeightChanged, this, &ButtonGroup::layout);
    connect(m_direction, &message::Direction::changed, this, [this] {
        emit rtlChanged();
        layout();
    });
    connect(this, &QQuickItem::visibleChanged, this, &ButtonGroup::updateMenu);
    connect(this, &QQuickItem::enabledChanged, this, &ButtonGroup::updateMenu);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ButtonGroup::refreshDefaults);
    m_release.setSingleShot(true);
    connect(&m_release, &QTimer::timeout, this, &ButtonGroup::release);
    connect(&m_animation, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
        m_progress = value.toReal();
        positionItems();
        // Finish a quick tap only after the widening has become visible. Start
        // the return on the next turn, outside QVariantAnimation's own tick.
        if (m_release.isActive() && m_progress >= 0.75)
            m_release.start(0);
    });
    setMenuState(new ButtonGroupMenuState(this));
    refreshDefaults();
    updateIndicator();
}

ButtonGroup::~ButtonGroup()
{
    button::clearConnections(m_watches);
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_host, nullptr, this, nullptr);
    disconnect(m_overflow, nullptr, this, nullptr);
    if (m_defaultIndicator)
        disconnect(m_defaultIndicator, nullptr, this, nullptr);
}

QQmlListProperty<QObject> ButtonGroup::content() { return message::data(m_host); }
bool ButtonGroup::rtl() const { return m_direction->rtl(); }

QVariantList ButtonGroup::items() const
{
    QVariantList result;
    result.reserve(m_items.size());
    for (const auto &item : m_items)
        result.append(QVariant::fromValue(item.data()));
    return result;
}

void ButtonGroup::componentComplete()
{
    QQuickItem::componentComplete();
    message::attached(this, "LayoutMirroring.childrenInherit", true);
    m_direction->bind();
    updateIndicator();
    syncItems();
}

void ButtonGroup::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size()) {
        m_host->setSize(geometry.size());
        if (!m_busy)
            layout();
    }
}

void ButtonGroup::updatePolish() { syncItems(); }

void ButtonGroup::setOverflowIndicator(QQmlComponent *component)
{
    if (!m_useDefaultIndicator && m_component == component)
        return;
    disconnect(m_componentDestroyed);
    m_useDefaultIndicator = false;
    m_component.set(this, component);
    if (component) {
        m_componentDestroyed = connect(component, &QObject::destroyed, this, [this] {
            m_component.set(this, nullptr);
            layout();
            emit overflowIndicatorChanged();
        });
    }
    updateIndicator();
    emit overflowIndicatorChanged();
}

void ButtonGroup::resetOverflowIndicator()
{
    if (m_useDefaultIndicator)
        return;
    disconnect(m_componentDestroyed);
    m_useDefaultIndicator = true;
    m_component.set(this, nullptr);
    updateIndicator();
    emit overflowIndicatorChanged();
}

void ButtonGroup::updateIndicator()
{
    if (!isComponentComplete())
        return;
    if (m_useDefaultIndicator) {
        m_overflow->setSource(nullptr);
        if (!m_defaultIndicator) {
            m_defaultIndicator = new ButtonGroupOverflowIndicator(m_overflow);
            m_defaultIndicator->setMenuState(m_state);
            connect(m_defaultIndicator, &QQuickItem::widthChanged, this, &ButtonGroup::layout);
            connect(m_defaultIndicator, &QQuickItem::heightChanged, this, &ButtonGroup::layout);
        }
        if (auto *context = qmlContext(this); context && context->isValid() && !qmlContext(m_defaultIndicator)) {
            QQmlEngine::setContextForObject(m_defaultIndicator, context);
            static_cast<QQmlParserStatus *>(m_defaultIndicator)->componentComplete();
        }
    } else {
        if (m_defaultIndicator) {
            disconnect(m_defaultIndicator, nullptr, this, nullptr);
            m_defaultIndicator->setParentItem(nullptr);
            m_defaultIndicator->deleteLater();
            m_defaultIndicator = nullptr;
        }
        m_overflow->setSource(m_component);
    }
    layout();
}

void ButtonGroup::setMenuState(ButtonGroupMenuState *state)
{
    if (m_state == state)
        return;
    disconnect(m_stateChanged);
    disconnect(m_stateDestroyed);
    m_state.set(this, state);
    if (state) {
        m_stateChanged = connect(state, &ButtonGroupMenuState::isExpandedChanged, this, &ButtonGroup::updateMenu);
        m_stateDestroyed = connect(state, &QObject::destroyed, this, [this] {
            m_state.set(this, nullptr);
            updateMenu();
            emit menuStateChanged();
        });
    }
    if (m_defaultIndicator)
        m_defaultIndicator->setMenuState(state);
    updateMenu();
    emit menuStateChanged();
}

void ButtonGroup::updateMenu()
{
    if (!m_menu)
        return;
    const bool enabled = isEnabled() && isVisible();
    if (!enabled && m_state && m_state->isExpanded())
        m_state->dismiss();
    m_menu->setExpanded(enabled && m_overflowing && m_state && m_state->isExpanded());
}

void ButtonGroup::refreshDefaults()
{
    auto *defaults = ButtonGroupDefaults::instance();
    if (!m_customRatio && m_ratio != defaults->expandedRatio()) {
        m_ratio = defaults->expandedRatio();
        emit expandedRatioChanged();
        positionItems();
    }
    if (!m_customArrangement && m_arrangement.get() != defaults->horizontalArrangement()) {
        m_arrangement.set(this, defaults->horizontalArrangement());
        emit horizontalArrangementChanged();
    }
    updateSpacing();
}

void ButtonGroup::setExpandedRatio(qreal ratio)
{
    m_customRatio = true;
    if (m_ratio == ratio)
        return;
    m_ratio = ratio;
    emit expandedRatioChanged();
    positionItems();
}

void ButtonGroup::setHorizontalArrangement(const QVariant &arrangement)
{
    m_customArrangement = true;
    const auto value = button::value(arrangement);
    if (m_arrangement.get() == value)
        return;
    button::observe(m_arrangement.object(), value.value<QObject *>(), {"spacing"}, this, SLOT(updateSpacing()));
    m_arrangement.set(this, value);
    updateSpacing();
    emit horizontalArrangementChanged();
}

void ButtonGroup::updateSpacing()
{
    const auto arrangement = horizontalArrangement();
    bool numeric = false;
    auto spacing = arrangement.toReal(&numeric);
    if (!numeric) {
        const auto field = button::field(arrangement, "spacing");
        spacing = field.isNull() ? ButtonGroupDefaults::instance()->betweenSpace() : qMax<qreal>(0, field.toReal());
    }
    if (m_spacing == spacing)
        return;
    m_spacing = spacing;
    emit spacingChanged();
    layout();
}

void ButtonGroup::setVerticalAlignment(int alignment)
{
    if (m_alignment == alignment)
        return;
    m_alignment = alignment;
    emit verticalAlignmentChanged();
    positionItems();
}

void ButtonGroup::syncItems()
{
    if (!isComponentComplete() || m_busy)
        return;
    QList<QPointer<QQuickItem>> items;
    const auto children = m_host->childItems();
    for (auto *child : children) {
        if (!child->inherits("QQuickRepeater"))
            items.append(child);
    }
    if (items != m_items) {
        button::clearConnections(m_watches);
        m_items = std::move(items);
        if (!m_items.contains(m_active)) {
            m_active.clear();
            m_release.stop();
            m_animation.stop();
            m_progress = 0;
        }
        const auto watch = [this](const QQmlProperty &property, const char *slot) {
            if (property.hasNotifySignal()) {
                const auto method = metaObject()->method(metaObject()->indexOfSlot(slot));
                m_watches << connect(property.object(), property.property().notifySignal(), this, method);
            }
        };
        for (auto &child : m_items) {
            m_watches << connect(child, &QQuickItem::implicitWidthChanged, this, &ButtonGroup::layout);
            m_watches << connect(child, &QQuickItem::implicitHeightChanged, this, &ButtonGroup::layout);
            m_watches << connect(child, &QQuickItem::heightChanged, this, &ButtonGroup::layout);
            watch(QQmlProperty(child, QStringLiteral("down")), "downChanged()");
            watch(QQmlProperty(child, QStringLiteral("weight")), "layout()");
            if (auto *context = qmlContext(child); context && context->isValid())
                watch(QQmlProperty(child, QStringLiteral("Layout.horizontalStretchFactor"), context), "layout()");
        }
        emit itemsChanged();
    }
    layout();
}

int ButtonGroup::fitCount(qreal naturalWidth) const
{
    if (width() <= 0 || naturalWidth <= width() || (!m_useDefaultIndicator && !m_component))
        return m_items.size();
    const qreal limit = qMax<qreal>(0, width() - m_overflow->width() - m_spacing);
    qreal sum = 0;
    int count = 0;
    for (const auto w : m_widths) {
        sum += w + (count ? m_spacing : 0);
        if (sum > limit)
            break;
        ++count;
    }
    return count;
}

void ButtonGroup::layout()
{
    if (!isComponentComplete() || m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    qreal total = 0, tallest = 0;
    m_widths.clear();
    for (const auto &item : std::as_const(m_items)) {
        if (!item) {
            polish();
            return;
        }
        const qreal w = qCeil(item->implicitWidth());
        total += w + (m_widths.isEmpty() ? 0 : m_spacing);
        m_widths.append(w);
        tallest = qMax(tallest, item->implicitHeight());
    }
    setImplicitSize(total, tallest);
    message::attached(this, "Layout.minimumHeight", tallest);
    const auto *indicator = m_defaultIndicator ? static_cast<QQuickItem *>(m_defaultIndicator) : m_overflow->item();
    m_overflow->setSize(indicator ? indicator->size() : QSizeF(0, 0));
    const int visible = fitCount(total);
    const bool overflowing = visible < m_items.size();
    const bool countChanged = visible != m_visible;
    const bool overflowChanged = overflowing != m_overflowing;
    m_visible = visible;
    m_overflowing = overflowing;
    for (int i = 0; i < m_items.size(); ++i)
        m_items.at(i)->setVisible(i < visible);
    m_overflow->setVisible(overflowing);
    positionItems();
    if (overflowing && !m_menu)
        m_menu = new ButtonGroupMenu(this, m_overflow);
    if (m_menu) {
        if (!overflowing && m_state && m_state->isExpanded())
            m_state->dismiss();
        m_menu->setSources(m_items.mid(visible));
        updateMenu();
    }
    if (countChanged)
        emit visibleCountChanged();
    if (overflowChanged)
        emit hasOverflowChanged();
}

qreal ButtonGroup::weight(QQuickItem *item) const
{
    const qreal value = item->property("weight").toReal();
    if (qIsFinite(value) && value > 0)
        return value;
    if (auto *context = qmlContext(item); context && context->isValid())
        return qMax<qreal>(0, QQmlProperty::read(item, QStringLiteral("Layout.horizontalStretchFactor"), context).toReal());
    return 0;
}

qreal ButtonGroup::alignedY(qreal itemHeight) const
{
    if (m_alignment == Qt::AlignVCenter)
        return (height() - itemHeight) / 2;
    if (m_alignment == Qt::AlignBottom)
        return height() - itemHeight;
    return 0;
}

void ButtonGroup::positionItems()
{
    if (!isComponentComplete() || m_visible > m_widths.size())
        return;
    const qreal available = width() > 0 ? width() : implicitWidth();
    const qreal overflow = m_overflowing ? m_overflow->width() + (m_visible ? m_spacing : 0) : 0;
    qreal fixed = overflow + qMax(0, m_visible - 1) * m_spacing;
    qreal totalWeight = 0;
    auto widths = m_widths.mid(0, m_visible);
    QList<qreal> weights;
    weights.reserve(m_visible);
    for (int i = 0; i < m_visible; ++i) {
        if (!m_items.at(i))
            return;
        const auto w = weight(m_items.at(i));
        weights.append(w);
        totalWeight += w;
        if (w == 0)
            fixed += widths.at(i);
    }
    if (totalWeight > 0) {
        // Reserve the natural width of constrained items before dividing the
        // remainder. Clamping each share independently can overrun the group.
        qreal remaining = qMax<qreal>(0, available - fixed);
        while (totalWeight > 0) {
            const qreal unit = remaining / totalWeight;
            bool constrained = false;
            for (int i = 0; i < m_visible; ++i) {
                if (weights[i] > 0 && unit * weights[i] < widths[i]) {
                    remaining -= widths[i];
                    totalWeight -= weights[i];
                    weights[i] = 0;
                    constrained = true;
                }
            }
            if (!constrained) {
                for (int i = 0; i < m_visible; ++i)
                    if (weights[i] > 0)
                        widths[i] = unit * weights[i];
                break;
            }
        }
    }

    const int active = m_items.indexOf(m_active);
    if (active >= 0 && active < m_visible && m_progress > 0 && m_ratio > 0) {
        const qreal amount = m_progress * widths.at(active) * m_ratio;
        const qreal share = active == 0 || active == m_visible - 1 ? amount : amount / 2;
        for (int j : {active - 1, active + 1}) {
            if (j < 0 || j >= m_visible)
                continue;
            auto *content = m_items.at(j)->property("contentItem").value<QQuickItem *>();
            const qreal minimum = qMax<qreal>(32, (content ? content->implicitWidth() : 24) + 16);
            const qreal transfer = qMin(share, qMax<qreal>(0, widths.at(j) - minimum));
            widths[j] -= transfer;
            widths[active] += transfer;
        }
    }
    qreal offset = 0;
    auto place = [this, available, &offset](QQuickItem *item, qreal w) {
        item->setPosition({rtl() ? available - offset - w : offset, alignedY(item->height())});
        offset += w + m_spacing;
    };
    for (int i = 0; i < m_visible; ++i) {
        auto *item = m_items.at(i).data();
        item->setWidth(widths.at(i));
        place(item, widths.at(i));
    }
    if (m_overflowing)
        place(m_overflow, m_overflow->width());
}

void ButtonGroup::downChanged()
{
    auto *item = qobject_cast<QQuickItem *>(sender());
    if (!item)
        return;
    if (item->isEnabled() && item->property("down").toBool()) {
        m_release.stop();
        m_active = item;
        positionItems();
        animateTo(1);
    } else if (m_active == item) {
        if (m_progress >= 0.75)
            release();
        else
            m_release.start(260);
    }
}

void ButtonGroup::animateTo(qreal target)
{
    message::motion(m_animation, "animation.expressiveFastSpatial", m_progress, target);
    m_animation.start();
}

void ButtonGroup::release()
{
    m_release.stop();
    animateTo(0);
}

} // namespace md3e
