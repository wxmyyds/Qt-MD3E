#include "PickerDialog.h"

namespace md3e {

PickerDialog::PickerDialog(bool date, QQuickItem *parent)
    : DialogOverlay(false, parent, Transition::Immediate),
      m_surface(new message::Surface(m_popup->contentItem(), date ? QStringLiteral("datePickerDialogSurface")
                                                                : QStringLiteral("timePickerDialogSurface"))),
      m_panel(new QQuickItem(m_surface)), m_actions(new QQuickItem(m_panel)),
      m_scrimToken(date ? "datePicker.scrimOpacity" : "timePicker.scrimOpacity"),
      m_dismissSlot(makeSlot(m_actions)), m_confirmSlot(makeSlot(m_actions))
{
    m_popup->setObjectName(date ? QStringLiteral("datePickerDialogPopup") : QStringLiteral("timePickerDialogPopup"));
    m_popup->scrim()->setObjectName(date ? QStringLiteral("datePickerDialogScrim") : QStringLiteral("timePickerDialogScrim"));
    m_actions->setObjectName(date ? QStringLiteral("datePickerDialogActions") : QStringLiteral("timePickerDialogActions"));
    m_panel->setClip(date);
    // DialogOverlay sets its general-purpose scrim after layout. A picker has
    // its own independently configurable opacity, including on palette changes.
    connect(m_popup->scrim(), &message::Surface::colorChanged, this, &PickerDialog::updateScrim);
}

void PickerDialog::updateScrim()
{
    const auto color = ColorPalette::applyAlpha(message::palette()->scrim(), message::metric(m_scrimToken));
    if (m_popup->scrim()->color() != color)
        m_popup->scrim()->setFill(color);
}

ComponentSlot *PickerDialog::makeSlot(QQuickItem *host)
{
    auto *slot = new ComponentSlot(host);
    connect(slot, &QQuickItem::implicitWidthChanged, this, &PickerDialog::refresh);
    connect(slot, &QQuickItem::implicitHeightChanged, this, &PickerDialog::refresh);
    return slot;
}

void PickerDialog::setConfirmButton(QQmlComponent *value)
{
    if (m_confirm == value)
        return;
    m_confirm.set(this, value);
    refresh();
    emit confirmButtonChanged();
}

void PickerDialog::setDismissButton(QQmlComponent *value)
{
    if (m_dismiss == value)
        return;
    m_dismiss.set(this, value);
    refresh();
    emit dismissButtonChanged();
}

void PickerDialog::setShape(qreal value)
{
    if (m_shape.assign(value)) {
        refresh();
        emit shapeChanged();
    }
}

void PickerDialog::prepare(qreal defaultShape, const QColor &fill, qreal tone)
{
    if (m_shape.followsTheme() && m_shape.update(defaultShape))
        emit shapeChanged();
    updateScrim();
    if (!isComponentComplete())
        return;
    message::attached(m_panel, "Accessible.role", int(QAccessible::Dialog), this);
    m_surface->setRadius(shape());
    m_surface->setFill(fill, tone, message::metric("elevation.level3"));
    for (auto *slot : {m_dismissSlot, m_confirmSlot})
        slot->setContentColor(message::palette()->onSurfaceVariant());
    m_dismissSlot->setSource(m_dismiss);
    m_confirmSlot->setSource(m_confirm);
    const qreal gap = m_dismissSlot->width() > 0 && m_confirmSlot->width() > 0 ? 8 : 0;
    const qreal width = m_dismissSlot->width() + gap + m_confirmSlot->width();
    m_actions->setSize({width, qMax(m_dismissSlot->height(), m_confirmSlot->height())});
    m_dismissSlot->setX(m_direction->rtl() ? width - m_dismissSlot->width() : 0);
    m_confirmSlot->setX(m_direction->rtl() ? 0 : width - m_confirmSlot->width());
}

} // namespace md3e
