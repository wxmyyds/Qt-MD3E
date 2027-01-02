#include "SearchBar.h"

#include "../Badge/ComponentSlot.h"
#include "../SearchBarDefaults/SearchBarDefaults.h"
#include "../TooltipBox/MessageItems.h"
#include <QQmlContext>
#include <QQuickWindow>

namespace md3e {

SearchHost::SearchHost(bool contained, QQuickItem *parent) : QQuickItem(parent)
{
    auto *palette = contained ? SearchBarDefaults::containedColors() : SearchBarDefaults::colors();
    palette->setParent(this);
    setColors(palette);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SearchHost::appearanceChanged);
}

void SearchHost::setSearchState(SearchBarState *state)
{
    if (m_state == state)
        return;
    if (m_state)
        disconnect(m_state, nullptr, this, nullptr);
    m_state.set(this, state);
    if (state)
        connect(state, &QObject::destroyed, this, &SearchHost::searchStateChanged);
    emit searchStateChanged();
}

void SearchHost::setInputField(QQmlComponent *component)
{
    if (m_input == component)
        return;
    if (m_input)
        disconnect(m_input, &QObject::destroyed, this, &SearchHost::inputFieldChanged);
    m_input = component;
    if (component)
        connect(component, &QObject::destroyed, this, &SearchHost::inputFieldChanged);
    emit inputFieldChanged();
}

void SearchHost::setColors(SearchBarColors *colors)
{
    if (m_colors == colors)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, colors);
    if (colors) {
        connect(colors, &SearchBarColors::containerColorChanged, this, &SearchHost::appearanceChanged);
        connect(colors, &SearchBarColors::dividerColorChanged, this, &SearchHost::appearanceChanged);
        connect(colors, &QObject::destroyed, this, [this] { emit colorsChanged(); emit appearanceChanged(); });
    }
    emit colorsChanged();
    emit appearanceChanged();
}

void SearchHost::setTonalElevation(qreal value)
{
    if (m_tone == value)
        return;
    m_tone = value;
    emit tonalElevationChanged();
    emit appearanceChanged();
}

void SearchHost::setShadowElevation(qreal value)
{
    if (m_shadow == value)
        return;
    m_shadow = value;
    emit shadowElevationChanged();
    emit appearanceChanged();
}

SearchBar::SearchBar(QQuickItem *parent)
    : SearchHost(false, parent), m_surface(new message::Surface(this, {})), m_field(new ComponentSlot(m_surface))
{
    connect(this, &SearchHost::appearanceChanged, this, &SearchBar::refresh);
    connect(this, &SearchHost::searchStateChanged, this, &SearchBar::bindState);
    connect(this, &SearchHost::inputFieldChanged, this, &SearchBar::updateInput);
    connect(this, &QQuickItem::visibleChanged, this, &SearchBar::updateAvailable);
    connect(this, &QQuickItem::enabledChanged, this, &SearchBar::updateAvailable);
    connect(this, &QQuickItem::windowChanged, this, &SearchBar::updateAvailable);
    connect(m_field, &ComponentSlot::itemChanged, this, [this] {
        disconnect(m_enabledConnection);
        if (m_field->item())
            m_enabledConnection = connect(m_field->item(), &QQuickItem::enabledChanged, this, &SearchBar::updateAvailable);
        updateAvailable();
    });
    refresh();
}

SearchBar::~SearchBar()
{
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_enabledConnection);
    disconnect(m_field, nullptr, this, nullptr);
    if (m_bound && m_bound->bar() == this)
        m_bound->setBar(nullptr);
}

void SearchBar::componentComplete()
{
    QQuickItem::componentComplete();
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlProperty maximum(this, QStringLiteral("Layout.maximumWidth"), context);
        if (maximum.isValid()) {
            const auto initial = maximum.read().toReal();
            if (qIsFinite(initial) && initial >= 0)
                setMaximumWidth(initial);
            else
                maximum.write(m_maximum);
            maximum.connectNotifySignal(this, SLOT(maximumWidthChanged()));
        }
    }
    refresh();
    updateInput();
    bindState();
}

void SearchBar::setShape(qreal value)
{
    m_customShape = true;
    if (value == m_shape)
        return;
    m_shape = value;
    m_surface->setRadius(value);
    emit shapeChanged();
}

void SearchBar::resetShape()
{
    m_customShape = false;
    refresh();
}

void SearchBar::setMaximumWidth(qreal value)
{
    m_customMaximum = true;
    if (m_maximum == value)
        return;
    m_maximum = value;
    layout();
}

void SearchBar::maximumWidthChanged()
{
    auto *context = qmlContext(this);
    if (!context || !context->isValid())
        return;
    const auto value = QQmlProperty::read(this, QStringLiteral("Layout.maximumWidth"), context).toReal();
    if (value != m_maximum && value >= 0)
        setMaximumWidth(value);
}

void SearchBar::refresh()
{
    const qreal height = message::metric("search.barHeight");
    if (!m_customMaximum && m_maximum != message::metric("search.maxWidth")) {
        m_maximum = message::metric("search.maxWidth");
        message::attached(this, "Layout.maximumWidth", m_maximum);
    }
    if (!m_customShape && m_shape != height / 2) {
        m_shape = height / 2;
        emit shapeChanged();
    }
    setImplicitSize(message::metric("search.minWidth"), height);
    m_surface->setRadius(m_shape);
    m_surface->setFill(m_colors ? m_colors->containerColor() : QColor(Qt::transparent), m_tone, m_shadow);
    m_surface->setVisible(!m_state || !m_state->present());
    layout();
}

void SearchBar::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        layout();
}

void SearchBar::layout()
{
    const qreal span = qMax(0., qMin(m_maximum, width()));
    m_surface->setX((width() - span) / 2);
    m_surface->setSize({span, height()});
    m_field->fit(m_surface->size());
}

void SearchBar::bindState()
{
    if (!isComponentComplete())
        return;
    if (m_bound != searchState()) {
        if (m_bound && m_bound->bar() == this)
            m_bound->setBar(nullptr);
        m_bound = searchState();
        if (m_state) {
            connect(m_state, &SearchBarState::_presentChanged, this, &SearchBar::refresh);
            m_state->setBar(this);
        }
    }
    refresh();
}

void SearchBar::updateInput()
{
    if (isComponentComplete())
        m_field->setSource(m_input);
}

void SearchBar::updateAvailable()
{
    const bool available = isEnabled() && isVisible() && window() && m_field->item() && m_field->item()->isEnabled();
    if (available == m_available)
        return;
    m_available = available;
    emit availableChanged();
    if (!available && m_state && m_state->present())
        m_state->snapTo(0);
}

void SearchBar::_restoreFocus()
{
    if (!m_available || !m_field->item() || !m_state || m_state->present())
        return;
    // The overlay can observe the end of the animation before this bar's
    // visibility binding, depending on component creation order.
    m_surface->setVisible(true);
    m_field->item()->forceActiveFocus(Qt::OtherFocusReason);
}

} // namespace md3e
