#include "SearchOverlay.h"

#include "../Badge/ComponentSlot.h"
#include "../HorizontalDivider/HorizontalDivider.h"
#include "../Style/StateMotion.h"
#include "../TooltipBox/MessagePopup.h"

#include <QMouseEvent>
#include <QPainter>
#include <QQmlContext>
#include <QScopedValueRollback>
#include <QSGImageNode>

namespace md3e {

// The spring can rebound through positive subpixel heights. QQuickPaintedItem
// rounds the logical size before applying DPR, so even a visible device pixel
// can get a zero-height paint device. Rasterize the same surface in device
// pixels and keep the exact logical rectangle for layout and compositing.
class SearchResultsPanel final : public message::Surface {
  public:
    using Surface::Surface;

  protected:
    QSGNode *updatePaintNode(QSGNode *old, UpdatePaintNodeData *) override
    {
        auto *texture = panelTexture();
        if (!texture) {
            delete old;
            return nullptr;
        }
        auto *node = static_cast<QSGImageNode *>(old);
        if (!node) {
            node = window()->createImageNode();
            node->setOwnsTexture(true);
            node->setFiltering(QSGTexture::Linear);
        }
        node->setTexture(texture);
        node->setRect(boundingRect());
        return node;
    }

  private:
    QSGTexture *panelTexture()
    {
        if (size().isEmpty() || !color().alpha())
            return nullptr;
        const auto pixels = (size() * window()->effectiveDevicePixelRatio()).toSize().expandedTo({1, 1});
        QImage image(pixels, QImage::Format_ARGB32_Premultiplied);
        if (image.isNull())
            return nullptr;
        image.fill(Qt::transparent);
        QPainter painter(&image);
        painter.scale(pixels.width() / width(), pixels.height() / height());
        paint(&painter);
        painter.end();
        return window()->createTextureFromImage(image);
    }
};

class SearchDismissPolicy final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool dismissOnBackPress MEMBER back NOTIFY backChanged)
    Q_PROPERTY(bool dismissOnClickOutside MEMBER outside NOTIFY outsideChanged)
  public:
    using QObject::QObject;
    bool back = true, outside = true;
  signals:
    void backChanged();
    void outsideChanged();
};

SearchOverlay::SearchOverlay(Variant variant, QQuickItem *parent)
    : SearchHost(variant == Contained, parent), m_variant(variant),
      m_popup(new message::Popup(this, QStringLiteral("searchPopup"))),
      m_backdrop(new message::Surface(m_popup->contentItem(), {})), m_card(new message::Surface(m_popup->contentItem(), {})),
      m_header(new message::Surface(m_popup->contentItem(), QStringLiteral("searchHeader"))),
      m_panel(new SearchResultsPanel(m_popup->contentItem(), QStringLiteral("searchResultsPanel"))),
      m_field(new ComponentSlot(m_header)), m_results(new ComponentSlot(m_panel)), m_divider(new HorizontalDivider(m_header))
{
    setProperties(new SearchDismissPolicy(this));
    m_card->setVisible(variant == Connected);
    m_results->setClip(true);
    m_divider->setVisible(variant == FullScreen || variant == Connected);
    m_popup->installEventFilter(this);
    m_delay.setSingleShot(true);
    connect(&m_delay, &QTimer::timeout, this, &SearchOverlay::animateOpacity);
    connect(&m_fade, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
        m_results->setOpacity(value.toReal());
    });
    connect(m_popup, &message::Popup::backPress, this, [this] {
        if (m_state && m_properties && m_properties->property("dismissOnBackPress").toBool())
            m_state->animateToCollapsed();
    });
    connect(m_popup, &message::Popup::reposition, this, &SearchOverlay::layout);
    m_focus.setSingleShot(true);
    connect(&m_focus, &QTimer::timeout, this, &SearchOverlay::focusInput);
    connect(m_field, &ComponentSlot::itemChanged, this, [this] {
        if (m_field->item())
            m_focus.start(0);
        else
            m_focus.stop();
    });
    connect(m_results, &QQuickItem::implicitHeightChanged, this, &SearchOverlay::layout);
    connect(this, &SearchHost::inputFieldChanged, this, &SearchOverlay::loadSlots);
    connect(this, &SearchOverlay::contentChanged, this, &SearchOverlay::loadSlots);
    connect(this, &SearchHost::searchStateChanged, this, &SearchOverlay::bindState);
    connect(this, &SearchHost::appearanceChanged, this, &SearchOverlay::refreshTokens);
    connect(this, &QQuickItem::visibleChanged, this, &SearchOverlay::syncVisibility);
    connect(this, &QQuickItem::enabledChanged, this, &SearchOverlay::syncVisibility);
    connect(this, &QQuickItem::windowChanged, this, &SearchOverlay::syncVisibility);
    refreshTokens();
}

SearchOverlay::~SearchOverlay()
{
    disconnect(this, nullptr, this, nullptr);
    for (const auto &connection : std::as_const(m_tracking))
        disconnect(connection);
    m_popup->removeEventFilter(this);
    m_popup->hide();
}

void SearchOverlay::componentComplete()
{
    QQuickItem::componentComplete();
    bindState();
}

void SearchOverlay::bindState()
{
    if (!isComponentComplete())
        return;
    if (m_state) {
        connect(m_state, &SearchBarState::_barChanged, this, &SearchOverlay::bindBar);
        connect(m_state, &SearchBarState::_presentChanged, this, &SearchOverlay::syncVisibility);
        connect(m_state, &SearchBarState::progressChanged, this, &SearchOverlay::layout);
        connect(m_state, &SearchBarState::targetValueChanged, this, &SearchOverlay::fadeResults);
        connect(m_state, &SearchBarState::_focusResults, this, &SearchOverlay::focusResults);
    }
    const bool wasOpen = m_popup->opened();
    bindBar();
    if (wasOpen && m_popup->opened())
        fadeResults();
}

void SearchOverlay::bindBar()
{
    for (const auto &connection : std::as_const(m_tracking))
        disconnect(connection);
    m_tracking.clear();
    auto *context = qmlContext(this);
    if (context && !context->isValid())
        return;
    m_bar = m_state ? qobject_cast<SearchBar *>(m_state->bar()) : nullptr;
    if (m_bar) {
        m_tracking << connect(m_bar, &SearchBar::availableChanged, this, &SearchOverlay::syncVisibility);
        for (QQuickItem *item = m_bar; item; item = item->parentItem()) {
            for (const auto signal : {&QQuickItem::xChanged, &QQuickItem::yChanged, &QQuickItem::widthChanged,
                                      &QQuickItem::heightChanged, &QQuickItem::rotationChanged, &QQuickItem::scaleChanged})
                m_tracking << connect(item, signal, this, &SearchOverlay::layout);
            m_tracking << connect(item, &QQuickItem::parentChanged, this, &SearchOverlay::bindBar);
        }
        const auto mirror = context ? QQmlProperty(m_bar, QStringLiteral("LayoutMirroring.enabled"), context) : QQmlProperty();
        if (mirror.isValid()) {
            const auto property = mirror.property();
            if (property.hasNotifySignal())
                m_tracking << connect(mirror.object(), property.notifySignal(), this, metaObject()->method(metaObject()->indexOfSlot("layout()")));
        }
    }
    syncVisibility();
}

void SearchOverlay::syncVisibility()
{
    const bool show = isComponentComplete() && window() && isEnabled() && isVisible()
        && m_bar && m_bar->available() && m_state && m_state->present();
    if (show) {
        if (!m_popup->opened()) {
            m_popup->show(true, true);
            m_popup->setOpened(true);
            m_results->setOpacity(m_state->progress() >= 1 ? 1 : 0);
            layout();
            loadSlots();
            fadeResults();
        } else {
            layout();
        }
    } else if (m_popup->opened() || m_popup->isVisible()) {
        m_downOutside = false;
        m_delay.stop();
        m_fade.stop();
        m_popup->hide();
        m_field->setSource(nullptr);
        m_results->setSource(nullptr);
        if (m_bar && m_state && !m_state->present())
            m_bar->_restoreFocus();
    }
}

void SearchOverlay::loadSlots()
{
    if (!m_popup->opened())
        return;
    m_field->setSource(m_input);
    m_results->setSource(m_content);
    layout();
}

void SearchOverlay::setContent(QQmlComponent *component)
{
    if (m_content == component)
        return;
    if (m_content)
        disconnect(m_content, &QObject::destroyed, this, &SearchOverlay::contentChanged);
    m_content = component;
    if (component)
        connect(component, &QObject::destroyed, this, &SearchOverlay::contentChanged);
    emit contentChanged();
}

void SearchOverlay::setProperties(QObject *properties)
{
    if (m_properties == properties)
        return;
    if (m_properties)
        disconnect(m_properties, &QObject::destroyed, this, &SearchOverlay::propertiesChanged);
    m_properties.set(this, properties);
    if (properties)
        connect(properties, &QObject::destroyed, this, &SearchOverlay::propertiesChanged);
    emit propertiesChanged();
}

void SearchOverlay::focusInput()
{
    // A result or action can take focus before the deferred slot load finishes.
    if (m_popup->opened() && m_field->item() && window() && window()->activeFocusItem() == m_popup)
        m_field->item()->forceActiveFocus(Qt::OtherFocusReason);
}

void SearchOverlay::focusResults()
{
    if (!m_popup->opened())
        return;
    auto *first = m_results->nextItemInFocusChain();
    auto *target = first && m_results->isAncestorOf(first) ? first : m_results;
    target->forceActiveFocus(Qt::TabFocusReason);
}

bool SearchOverlay::eventFilter(QObject *watched, QEvent *event)
{
    if (watched == m_popup && !full() && m_popup->opened()
        && (event->type() == QEvent::MouseButtonPress || event->type() == QEvent::MouseButtonRelease)) {
        auto *mouse = static_cast<QMouseEvent *>(event);
        const bool outside = !m_header->contains(m_header->mapFromScene(mouse->scenePosition()))
                          && !m_panel->contains(m_panel->mapFromScene(mouse->scenePosition()));
        if (event->type() == QEvent::MouseButtonPress) {
            m_downOutside = outside && mouse->button() == Qt::LeftButton;
        } else {
            if (m_downOutside && outside && m_properties && m_properties->property("dismissOnClickOutside").toBool() && m_state)
                m_state->animateToCollapsed();
            m_downOutside = false;
        }
    }
    return SearchHost::eventFilter(watched, event);
}

void SearchOverlay::fadeResults()
{
    m_delay.stop();
    m_fade.stop();
    if (!m_state || !m_popup->opened())
        return;
    if (m_state->targetValue() == SearchBarState::Expanded)
        m_delay.start(Appearance::token("search.contentFadeDelay").toInt());
    else
        animateOpacity();
}

void SearchOverlay::animateOpacity()
{
    if (!m_state)
        return;
    const bool show = m_state->targetValue() == SearchBarState::Expanded;
    const auto curve = Appearance::token(show ? "curves.standardAccel" : "curves.standardDecel");
    {
        const QSignalBlocker guard(&m_fade);
        m_fade.setStartValue(m_results->opacity());
        m_fade.setEndValue(show ? 1. : 0.);
        m_fade.setDuration(Appearance::token("search.contentFadeDuration").toInt());
        m_fade.setEasingCurve(detail::stateMotionCurve(QEasingCurve::BezierSpline, curve));
        m_fade.setCurrentTime(0);
    }
    m_fade.start();
}

void SearchOverlay::refreshTokens()
{
    const qreal shape = m_variant == Connected ? message::metric("search.dockedShape") : message::metric("search.barHeight") / 2;
    const qreal dropdown = m_variant == WithGap ? message::metric("search.resultsRadius") : 0;
    const qreal gap = m_variant == WithGap ? message::metric("search.resultsGap") : 0;
    const QColor scrim = m_variant == WithGap
        ? ColorPalette::applyAlpha(message::ink("search.scrimColor"), message::metric("search.scrimOpacity")) : QColor(Qt::transparent);
    if (!m_customShape && m_shape != shape) {
        m_shape = shape;
        emit shapeChanged();
    }
    if (!m_customDropdown && m_dropdown != dropdown) {
        m_dropdown = dropdown;
        emit dropdownShapeChanged();
    }
    if (!m_customGap && m_gap != gap) {
        m_gap = gap;
        emit dropdownGapSizeChanged();
    }
    if (!m_customScrim && m_scrim != scrim) {
        m_scrim = scrim;
        emit dropdownScrimColorChanged();
    }
    layout();
}

void SearchOverlay::setShape(qreal value)
{
    m_customShape = true;
    if (value == m_shape)
        return;
    m_shape = value;
    layout();
    emit shapeChanged();
}

void SearchOverlay::resetShape() { m_customShape = false; refreshTokens(); }

void SearchOverlay::setDropdownShape(qreal value)
{
    m_customDropdown = true;
    if (value == m_dropdown)
        return;
    m_dropdown = value;
    layout();
    emit dropdownShapeChanged();
}

void SearchOverlay::resetDropdownShape() { m_customDropdown = false; refreshTokens(); }

void SearchOverlay::setDropdownGapSize(qreal value)
{
    m_customGap = true;
    if (value == m_gap)
        return;
    m_gap = value;
    layout();
    emit dropdownGapSizeChanged();
}

void SearchOverlay::resetDropdownGapSize() { m_customGap = false; refreshTokens(); }

void SearchOverlay::setDropdownScrimColor(const QColor &value)
{
    m_customScrim = true;
    if (value == m_scrim)
        return;
    m_scrim = value;
    layout();
    emit dropdownScrimColorChanged();
}

void SearchOverlay::resetDropdownScrimColor() { m_customScrim = false; refreshTokens(); }

void SearchOverlay::setWindowInsets(const QRectF &value)
{
    if (value == m_insets)
        return;
    m_insets = value;
    layout();
    emit windowInsetsChanged();
}

void SearchOverlay::layout()
{
    if (m_layoutActive || !m_bar || !m_state || !m_popup->opened() || !window())
        return;
    auto *context = qmlContext(this);
    if (context && !context->isValid())
        return;
    QScopedValueRollback<bool> guard(m_layoutActive, true);
    const auto bounds = window()->contentItem()->size();
    m_popup->setSize(bounds);
    const bool rtl = context && QQmlProperty::read(m_bar, QStringLiteral("LayoutMirroring.enabled"), context).toBool();
    for (auto *slot : {m_field, m_results}) {
        message::attached(slot, "LayoutMirroring.enabled", rtl, this);
        message::attached(slot, "LayoutMirroring.childrenInherit", true, this);
    }
    const bool connected = m_variant == Connected, contained = m_variant == Contained;
    const QColor color = m_colors ? m_colors->containerColor() : QColor(Qt::transparent);
    const qreal p = m_state->progress();
    const auto lerp = [p](qreal start, qreal end) { return start + (end - start) * p; };
    const qreal barHeight = message::metric("search.barHeight");
    const qreal minResults = message::metric("search.minResultsHeight");
    const qreal margin = message::metric("search.expandedMargin");
    const qreal vertical = message::metric("search.verticalPadding");
    const qreal maximum = message::metric("search.maxWidth");
    const auto center = m_bar->mapToItem(m_popup, m_bar->boundingRect().center());
    const qreal startWidth = qMin(m_bar->width(), maximum);
    const qreal startY = center.y() - barHeight / 2;
    const qreal side = full() && !contained ? 0 : margin;
    const qreal available = qMax(0., bounds.width() - 2 * side);
    const qreal desired = qMax(message::metric("search.minWidth"), startWidth + 2 * (message::metric("search.margin") - margin));
    const qreal finalWidth = full() ? qMax(0., available - m_insets.x() - m_insets.width()) : qMin(available, qMin(maximum, desired));
    const qreal finalX = full() ? side + m_insets.x()
        : qMax(margin, qMin(center.x() - finalWidth / 2, bounds.width() - finalWidth - margin));
    const qreal finalY = full() ? m_insets.y() + (contained ? vertical : 0)
        : qMax(vertical, qMin(startY, bounds.height() - minResults - barHeight - m_gap - vertical));
    m_backdrop->setSize(bounds);
    m_backdrop->setFill(full() ? color : m_scrim);
    m_backdrop->setOpacity(p);
    m_header->setPosition({lerp(center.x() - startWidth / 2, finalX), lerp(startY, finalY)});
    m_header->setSize({lerp(startWidth, finalWidth), m_variant == FullScreen ? qMax(barHeight, lerp(barHeight, 72)) : barHeight});
    m_header->setRadius(connected ? 0 : m_variant == FullScreen ? m_shape * (1 - p) : m_shape);
    m_header->setFill(connected ? QColor(Qt::transparent) : contained ? message::ink("search.containerColor") : color,
                      connected ? 0 : m_tone, connected ? 0 : m_shadow);
    m_field->fit(m_header->size());
    m_divider->setColor(m_colors ? m_colors->dividerColor() : QColor(Qt::transparent));
    m_divider->setOpacity(p);
    m_divider->setWidth(m_header->width());
    m_divider->setY(m_header->height() - m_divider->height());
    const qreal y = m_header->y() + m_header->height() + (contained ? vertical : m_gap);
    const qreal space = qMax(0., bounds.height() - y - m_insets.height() - (full() ? 0 : vertical));
    const qreal preferred = qMax(minResults, m_results->implicitHeight());
    const qreal ratio = connected ? 2. / 3 : message::metric("search.withGapMaxResultsRatio");
    m_panel->setPosition({full() ? m_insets.x() : m_header->x(), y});
    m_panel->setSize({full() ? qMax(0., bounds.width() - m_insets.x() - m_insets.width()) : m_header->width(),
                      full() ? space : qMin(space, qMin(preferred, bounds.height() * ratio)) * p});
    m_panel->setRadius(connected ? 0 : m_dropdown);
    m_panel->setFill(connected ? QColor(Qt::transparent) : color, connected ? 0 : m_tone, full() || connected ? 0 : m_shadow);
    m_panel->setOpacity(p);
    m_results->fit(m_panel->size());
    if (connected) {
        m_card->setPosition(m_header->position());
        m_card->setSize({m_header->width(), m_header->height() + m_panel->height()});
        m_card->setRadius(lerp(barHeight / 2, m_shape));
        m_card->setFill(color, m_tone, m_shadow);
    }
}

} // namespace md3e

#include "SearchOverlay.moc"
