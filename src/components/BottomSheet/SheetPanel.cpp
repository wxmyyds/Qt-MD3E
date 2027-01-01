#include "SheetPanel.h"

#include "../Badge/ComponentSlot.h"
#include "../BottomSheetDefaults/BottomSheetDragHandle.h"
#include "../SheetState/SheetScroll.h"
#include "../SheetState/SheetSurface.h"
#include "../StateLayer/StateLayer.h"

#include <QAccessible>
#include <QKeyEvent>
#include <QPainter>
#include <QQmlContext>
#include <QQmlProperty>

namespace md3e {

class SheetFocus final : public QQuickPaintedItem {
  public:
    explicit SheetFocus(QQuickItem *parent) : QQuickPaintedItem(parent)
    {
        setObjectName(QStringLiteral("sheetFocus"));
        setAntialiasing(true);
        setVisible(false);
    }
    void paint(QPainter *painter) override
    {
        painter->setRenderHint(QPainter::Antialiasing);
        painter->setPen(QPen(ink, thickness));
        const auto d = thickness / 2;
        const auto box = boundingRect().adjusted(d, d, -d, -d);
        painter->drawRoundedRect(box, box.height() / 2, box.height() / 2);
    }
    QColor ink;
    qreal thickness = 0;
};

class SheetMarker final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QQuickItem *item READ item NOTIFY itemChanged)
  public:
    explicit SheetMarker(QQuickItem *parent) : QQuickItem(parent) { setObjectName(QStringLiteral("sheetMarker")); }
    QQuickItem *item() const { return m_slot ? m_slot->item() : m_default; }
    void setMarker(bool custom, QQmlComponent *source)
    {
        if (custom && m_slot && m_slot->source() == source) return;
        if (!custom && !m_default) {
            m_default = new BottomSheetDragHandle(this);
            connect(m_default, &QQuickItem::widthChanged, this, &SheetMarker::measure);
            connect(m_default, &QQuickItem::heightChanged, this, &SheetMarker::measure);
            measure();
        } else if (custom) {
            delete m_default;
            m_default = nullptr;
            if (!m_slot) {
                m_slot = new ComponentSlot(this);
                connect(m_slot, &ComponentSlot::itemChanged, this, &SheetMarker::measure);
                connect(m_slot, &QQuickItem::widthChanged, this, &SheetMarker::measure);
                connect(m_slot, &QQuickItem::heightChanged, this, &SheetMarker::measure);
            }
            m_slot->setSource(source);
            measure();
        }
    }
  signals:
    void itemChanged();
  private:
    void measure()
    {
        setSize(item() ? item()->size() : QSizeF(0, 0));
        emit itemChanged();
    }
    BottomSheetDragHandle *m_default = nullptr;
    ComponentSlot *m_slot = nullptr;
};

class SheetHandle final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(bool visualFocus READ visualFocus NOTIFY visualFocusChanged)
  public:
    SheetHandle(SheetPanel *owner, QQuickItem *parent)
        : QQuickItem(parent), m_owner(owner), m_marker(new SheetMarker(this)),
          m_layer(new StateLayer(this)), m_ring(new SheetFocus(this))
    {
        setObjectName(QStringLiteral("sheetHandle"));
        setFocusPolicy(Qt::StrongFocus);
        setAcceptedMouseButtons(Qt::LeftButton);
        setAcceptHoverEvents(true);
        connect(m_marker, &SheetMarker::itemChanged, this, &SheetHandle::markerChanged);
        connect(this, &QQuickItem::enabledChanged, this, [this] { if (!isEnabled()) m_layer->setPressed(false); });
    }
    void setup(QQmlContext *context)
    {
        if (!context) return;
        QQmlProperty role(this, QStringLiteral("Accessible.role"), context);
        if (role.write(int(QAccessible::Button)))
            connect(role.object(), SIGNAL(pressAction()), this, SLOT(click()));
        QQmlProperty::write(this, QStringLiteral("Accessible.name"), tr("拖动手柄"), context);
    }
    bool visualFocus() const { return m_ring->isVisible(); }
    void configure(qreal width, bool custom, QQmlComponent *component)
    {
        m_marker->setMarker(custom, component);
        const bool visible = !custom || component;
        setVisible(visible);
        const qreal padding = m_owner->metric("handlePadding");
        const qreal h = visible ? qMax(m_owner->metric("handleTarget"), m_marker->height() + 2 * padding) : 0;
        setSize({width, h});
        m_marker->setPosition({(width - m_marker->width()) / 2, padding});
        m_layer->setSize(m_marker->size() + QSizeF(padding, padding));
        m_layer->setPosition(m_marker->position() - QPointF(padding / 2, padding / 2));
        m_layer->setLayerRadius(m_layer->height() / 2);
        m_layer->setColor(m_owner->ink("handleColor"));
        m_layer->setDragged(m_owner->sheetState() && m_owner->sheetState()->dragging());
        m_ring->ink = m_owner->ink("focusColor");
        m_ring->thickness = m_owner->metric("focusThickness");
        const qreal margin = m_owner->metric("focusOffset") + m_ring->thickness;
        m_ring->setPosition(m_marker->position() - QPointF(margin, margin));
        m_ring->setSize(m_marker->size() + QSizeF(2 * margin, 2 * margin));
        m_ring->update();
    }
  public slots:
    void click()
    {
        if (isEnabled() && m_owner->sheetState()) m_owner->sheetState()->toggle();
    }
  signals:
    void markerChanged();
    void visualFocusChanged();
  protected:
    void focusInEvent(QFocusEvent *event) override
    {
        const bool keyboard = event->reason() == Qt::TabFocusReason || event->reason() == Qt::BacktabFocusReason
            || event->reason() == Qt::ShortcutFocusReason;
        m_ring->setVisible(keyboard);
        m_layer->setFocused(keyboard);
        emit visualFocusChanged();
    }
    void focusOutEvent(QFocusEvent *) override
    {
        m_ring->setVisible(false);
        m_layer->setFocused(false);
        m_layer->setPressed(false);
        emit visualFocusChanged();
    }
    void hoverEnterEvent(QHoverEvent *) override { m_layer->setHovered(true); }
    void hoverLeaveEvent(QHoverEvent *) override { m_layer->setHovered(false); }
    void mousePressEvent(QMouseEvent *) override
    {
        forceActiveFocus(Qt::MouseFocusReason);
        m_layer->setPressed(true);
    }
    void mouseReleaseEvent(QMouseEvent *event) override
    {
        const bool pressed = m_layer->pressed();
        m_layer->setPressed(false);
        if (pressed && contains(event->position())) click();
    }
    void mouseUngrabEvent() override { m_layer->setPressed(false); }
    void keyPressEvent(QKeyEvent *event) override
    {
        if (event->isAutoRepeat()) return;
        if (event->key() == Qt::Key_Return || event->key() == Qt::Key_Enter) click();
        else if (event->key() == Qt::Key_Space) m_layer->setPressed(true);
        else event->ignore();
    }
    void keyReleaseEvent(QKeyEvent *event) override
    {
        if (event->key() == Qt::Key_Space && !event->isAutoRepeat() && m_layer->pressed()) {
            m_layer->setPressed(false);
            click();
        } else event->ignore();
    }
  private:
    SheetPanel *const m_owner;
    SheetMarker *const m_marker;
    StateLayer *const m_layer;
    SheetFocus *const m_ring;
};

SheetPanel::SheetPanel(bool modal, QQuickItem *parent)
    : SheetHost(false, modal, parent), m_handle(new SheetHandle(this, m_panel))
{
    connect(m_handle, &SheetHandle::markerChanged, this, [this] { layout(); });
    initialize(new SheetScroll(m_panel));
}

void SheetPanel::completeSlots() { m_handle->setup(qmlContext(this)); }

void SheetPanel::setDragHandle(QQmlComponent *source)
{
    if (m_customHandle && m_handleSource == source) return;
    m_customHandle = true;
    m_handleSource = source;
    layout();
    emit dragHandleChanged();
}

void SheetPanel::setContentWindowInsets(const QRectF &value)
{
    if (m_insets == value) return;
    m_insets = value;
    layout();
    emit contentWindowInsetsChanged();
}

void SheetPanel::setMaxWidth(qreal width)
{
    m_limit = width;
    refresh();
}

void SheetPanel::setGestures(bool enabled)
{
    if (m_gestures == enabled) return;
    m_gestures = enabled;
    if (!enabled) m_panel->cancel();
    emit gesturePolicyChanged();
}

void SheetPanel::setShadow(qreal value)
{
    if (m_shadow == value) return;
    m_shadow = value;
    layout();
    emit shadowElevationChanged();
}

void SheetPanel::resolveVariant()
{
    const auto limit = m_limit.value_or(metric("maxWidth"));
    if (m_width != limit) {
        m_width = limit;
        emit widthLimitChanged();
    }
}

void SheetPanel::layoutPanel(qreal width, qreal height)
{
    const bool wide = width > metric("wideBreakpoint");
    const qreal margin = metric(wide ? "wideMargin" : "compactMargin");
    const qreal w = qMax<qreal>(0, qMin(m_width, width - (wide ? 2 * margin : 0)));
    const qreal bodyWidth = qMax<qreal>(0, w - m_insets.x() - m_insets.width());
    m_handle->setPosition(m_insets.topLeft());
    m_handle->configure(bodyWidth, m_customHandle, m_handleSource);
    m_scroll->configure(content(), contentColor(), bodyWidth, 0);
    const qreal before = m_handle->height() + m_insets.y();
    const qreal maximum = qMax<qreal>(0, qMin(height - margin, before + m_scroll->contentHeight() + m_insets.height()));
    auto *state = sheetState();
    if (state) state->measure(height, maximum);
    const qreal extent = state ? state->extent() : 0;
    m_panel->setSize({w, maximum});
    m_panel->setPosition({(width - w) / 2, height - extent});
    const qreal radius = qBound<qreal>(0, shape(), qMin(w, maximum) / 2);
    m_panel->updateSurface(extent, {radius, radius, 0, 0});
    m_scroll->setPosition({m_insets.x(), before});
    m_scroll->setHeight(qMax<qreal>(0, extent - before - m_insets.height()));
}

} // namespace md3e

#include "SheetPanel.moc"
