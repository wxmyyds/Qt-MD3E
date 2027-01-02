#include "AlertDialog.h"
#include <QScopedValueRollback>

namespace md3e {
using namespace message;

class DialogOptions final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool dismissOnBackPress MEMBER back NOTIFY backChanged)
    Q_PROPERTY(bool dismissOnClickOutside MEMBER outside NOTIFY outsideChanged)
  public:
    using QObject::QObject;
    bool back = true;
    bool outside = true;
  signals:
    void backChanged();
    void outsideChanged();
};

DialogOverlay::DialogOverlay(bool alert, QQuickItem *parent, Transition transition)
    : QQuickItem(parent), m_popup(new Popup(this, alert ? QStringLiteral("alertDialogPopup") : QStringLiteral("basicAlertDialogPopup"))),
      m_direction(new Direction(this)), m_fade(transition == Transition::Animated ? new QPropertyAnimation(m_popup, "opacity") : nullptr),
      m_scale(transition == Transition::Animated ? new QPropertyAnimation(m_popup, "scale") : nullptr), m_properties(new DialogOptions(this))
{
    m_popup->scrim()->setObjectName(alert ? QStringLiteral("alertDialogScrim") : QStringLiteral("dialogScrim"));
    if (m_fade) {
        m_transition.addAnimation(m_fade);
        m_transition.addAnimation(m_scale);
        connect(&m_transition, &QParallelAnimationGroup::finished, this, &DialogOverlay::finished);
    }
    connect(m_popup, &Popup::reposition, this, &DialogOverlay::refresh);
    connect(m_popup, &Popup::outsidePress, this, [this] { dismiss("dismissOnClickOutside"); });
    connect(m_popup, &Popup::backPress, this, [this] { dismiss("dismissOnBackPress"); });
    connect(m_popup, &QQuickItem::visibleChanged, this, &DialogOverlay::visibleInOverlayChanged);
    connect(m_popup, &Popup::openedChanged, this, &DialogOverlay::openedChanged);
    connect(this, &QQuickItem::windowChanged, this, &DialogOverlay::transition);
    connect(this, &QQuickItem::visibleChanged, this, &DialogOverlay::transition);
    connect(m_direction, &Direction::changed, this, &DialogOverlay::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &DialogOverlay::refresh);
}

DialogOverlay::~DialogOverlay()
{
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_popup, nullptr, this, nullptr);
    disconnect(m_direction, nullptr, this, nullptr);
}

void DialogOverlay::componentComplete()
{
    QQuickItem::componentComplete();
    attached(this, "Accessible.ignored", true);
    m_direction->bind();
    refresh();
    transition();
}

void DialogOverlay::setVisibleInOverlay(bool visible)
{
    if (m_requested == visible)
        return;
    m_requested = visible;
    if (visible)
        m_pendingDismiss = false;
    transition();
}

void DialogOverlay::dismiss(const char *policy)
{
    const QVariant enabled = m_properties ? m_properties->property(policy) : QVariant();
    if (!m_requested || (enabled.isValid() && !enabled.toBool()))
        return;
    m_pendingDismiss = true;
    close();
}

void DialogOverlay::transition()
{
    if (!isComponentComplete())
        return;
    m_transition.stop();
    if (!window() || !isVisible()) {
        if (m_requested)
            m_popup->hide();
        else
            finished(); // Complete a pending user dismissal even if the host detaches mid-exit.
        return;
    }
    if (!m_requested && !visibleInOverlay())
        return;
    if (m_requested && !visibleInOverlay()) {
        if (m_fade) {
            m_popup->setOpacity(0);
            m_popup->setScale(metric("dialog.enterScale"));
        }
        m_popup->show(true, true);
    }
    m_popup->contentItem()->setEnabled(m_requested);
    m_popup->setOpened(false);
    if (!m_fade) {
        finished();
        return;
    }
    motion(*m_fade, "animation.expressiveFastEffects", m_popup->opacity(), m_requested ? 1. : 0.);
    motion(*m_scale, "fastSpatial", m_popup->scale(), m_requested ? 1. : m_popup->scale());
    if (!m_requested)
        m_scale->setDuration(0);
    m_transition.start();
}

void DialogOverlay::finished()
{
    if (m_requested) {
        m_popup->setOpened(true);
    } else {
        m_popup->hide();
        if (std::exchange(m_pendingDismiss, false) && m_onDismissRequest.isCallable())
            m_onDismissRequest.call();
    }
}

void DialogOverlay::refresh()
{
    if (m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    const QSizeF area = window() ? window()->contentItem()->size() : QSizeF(608, 0);
    const auto size = layout(qBound<qreal>(280, area.width() - 48, 560));
    m_popup->setSize(size);
    m_popup->setPosition({(area.width() - size.width()) / 2, (area.height() - size.height()) / 2});
    m_popup->scrim()->setFill(ColorPalette::applyAlpha(palette()->scrim(), metric("dialog.scrimOpacity")));
}

AlertDialog::AlertDialog(QQuickItem *parent)
    : DialogOverlay(true, parent), m_surface(new Surface(m_popup->contentItem(), QStringLiteral("alertDialogSurface"))),
      m_column(new QQuickItem(m_surface)), m_actions(new QQuickItem(m_column)),
      m_iconSlot(new Slot(m_column, QStringLiteral("alertDialogIcon"))), m_titleSlot(new Slot(m_column, QStringLiteral("alertDialogTitle"))),
      m_bodySlot(new Slot(m_column, QStringLiteral("alertDialogText"))), m_confirm(new Slot(m_actions, QStringLiteral("alertDialogConfirm"))),
      m_dismiss(new Slot(m_actions, QStringLiteral("alertDialogDismiss")))
{
    m_actions->setObjectName(QStringLiteral("alertDialogActions"));
    for (auto *slot : {m_iconSlot, m_titleSlot, m_bodySlot, m_confirm, m_dismiss})
        connect(slot, &Slot::measureChanged, this, &AlertDialog::refresh);
    connect(this, &QQuickItem::enabledChanged, this, [this] { if (!isEnabled()) close(); });
    refresh();
}

QSizeF AlertDialog::layout(qreal maximumWidth)
{
    if (!m_shapeSet && m_shape != metric("dialog.radius")) {
        m_shape = metric("dialog.radius");
        emit shapeChanged();
    }
    if (!m_containerColorSet && m_containerColor != palette()->surfaceContainerHigh()) {
        m_containerColor = palette()->surfaceContainerHigh();
        emit containerColorChanged();
    }
    if (!m_iconContentColorSet && m_iconContentColor != palette()->secondary()) {
        m_iconContentColor = palette()->secondary();
        emit iconContentColorChanged();
    }
    if (!m_titleContentColorSet && m_titleContentColor != palette()->onSurface()) {
        m_titleContentColor = palette()->onSurface();
        emit titleContentColorChanged();
    }
    if (!m_textContentColorSet && m_textContentColor != palette()->onSurfaceVariant()) {
        m_textContentColor = palette()->onSurfaceVariant();
        emit textContentColorChanged();
    }
    if (!isComponentComplete())
        return {};
    const qreal w = qBound<qreal>(280, metric("dialog.preferredWidth"), maximumWidth);
    const qreal body = w - 48;
    m_surface->setRadius(m_shape);
    m_surface->setFill(m_containerColor, m_tonalElevation, metric("elevation.level3"));
    m_column->setPosition({24, 24});
    m_column->setWidth(body);
    m_iconSlot->load(m_icon);
    m_titleSlot->load(m_title);
    m_bodySlot->load(m_text);
    m_confirm->load(m_confirmButton);
    m_dismiss->load(m_dismissButton);
    m_iconSlot->setColor(m_iconContentColor);
    m_titleSlot->setColor(m_titleContentColor);
    m_bodySlot->setColor(m_textContentColor);
    m_titleSlot->setStyle(Typography::instance()->headlineSmall());
    m_bodySlot->setStyle(Typography::instance()->bodyMedium());
    attached(m_column, "Accessible.role", int(QAccessible::Dialog), this);
    attached(m_column, "Accessible.name", m_titleSlot->label(), this);
    qreal y = 0;
    for (auto *slot : {m_iconSlot, m_titleSlot, m_bodySlot}) {
        auto *item = slot->item();
        if (!item)
            continue;
        if (item->property("iconSize").toReal() == 22)
            item->setProperty("iconSize", metric("dialog.iconSize"));
        if (isText(item)) {
            item->setProperty("wrapMode", QStringLiteral("Wrap"));
            item->setProperty("horizontalAlignment", int(slot == m_titleSlot && m_icon ? Qt::AlignHCenter : Qt::AlignLeft));
        }
        if (slot == m_iconSlot)
            slot->natural();
        else
            slot->constrain(body, true);
        slot->setPosition({(body - slot->width()) / 2, y});
        y += slot->height() + 16;
    }
    m_confirm->natural();
    m_dismiss->natural();
    const bool stack = m_dismissButton && m_confirm->width() + m_dismiss->width() + 8 > body;
    const bool rtl = m_direction->rtl();
    const qreal actionHeight = stack ? m_confirm->height() + 8 + m_dismiss->height() : qMax(m_confirm->height(), m_dismiss->height());
    m_actions->setPosition({0, y});
    m_actions->setSize({body, actionHeight});
    const qreal offset = stack ? 0 : m_confirm->width() + 8;
    m_confirm->setPosition({rtl ? 0 : body - m_confirm->width(), 0});
    m_dismiss->setPosition({rtl ? offset : body - m_dismiss->width() - offset, stack ? m_confirm->height() + 8 : 0});
    m_column->setHeight(y + actionHeight);
    m_surface->setSize({w, m_column->height() + 48});
    return m_surface->size();
}
} // namespace md3e

#include "AlertDialog.moc"
