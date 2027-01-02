#include "TimePickerDialog.h"
#include "../Button/ButtonStyle.h"
#include "../TimePickerDialogDefaults/TimePickerDialogDefaults.h"

namespace md3e {

TimePickerDialog::TimePickerDialog(QQuickItem *parent) : TimePickerDialogBase(false, parent) {}

TimePickerDialogBase::TimePickerDialogBase(bool vibrant, QQuickItem *parent)
    : PickerDialog(false, parent), m_titleSlot(vibrant ? nullptr : makeSlot(m_panel)), m_toggleSlot(makeSlot(m_panel))
{
    m_body = new QQuickItem(m_panel);
    m_body->stackBefore(m_toggleSlot);
    m_actions->stackAfter(m_toggleSlot);
    connect(m_body, &QQuickItem::childrenChanged, this, &TimePickerDialogBase::watchContent);
    if (m_titleSlot) {
        connect(m_titleSlot, &ComponentSlot::itemChanged, this, [this] {
            disconnect(m_titleObserver);
            if (auto *item = m_titleSlot->item()) {
                const QQmlProperty text(item, QStringLiteral("text"));
                if (text.hasNotifySignal()) {
                    const auto method = metaObject()->method(metaObject()->indexOfSlot("updateTitleName()"));
                    m_titleObserver = connect(item, text.property().notifySignal(), this, method);
                }
            }
            updateTitleName();
        });
    }
    refresh();
}

TimePickerDialogBase::~TimePickerDialogBase()
{
    disconnect(m_titleObserver);
    button::clearConnections(m_observers);
    disconnect(m_body, nullptr, this, nullptr);
    if (m_titleSlot)
        disconnect(m_titleSlot, nullptr, this, nullptr);
}

void TimePickerDialogBase::setTitle(QQmlComponent *value)
{
    if (m_title == value)
        return;
    m_title.set(this, value);
    refresh();
    emit titleChanged();
}

void TimePickerDialogBase::setModeToggleButton(QQmlComponent *value)
{
    if (m_toggle == value)
        return;
    m_toggle.set(this, value);
    refresh();
    emit modeToggleButtonChanged();
}

void TimePickerDialogBase::setContainerColor(const QColor &value)
{
    if (m_color.assign(value)) {
        refresh();
        emit containerColorChanged();
    }
}

void TimePickerDialogBase::updateTitleName()
{
    auto *item = m_titleSlot->item();
    message::attached(m_panel, "Accessible.name", item ? item->property("text").toString() : QString(), this);
}

void TimePickerDialogBase::watchContent()
{
    button::clearConnections(m_observers);
    for (auto *child : m_body->childItems()) {
        for (auto signal : {&QQuickItem::widthChanged, &QQuickItem::heightChanged, &QQuickItem::visibleChanged})
            m_observers << connect(child, signal, this, &TimePickerDialogBase::refresh);
    }
    refresh();
}

void TimePickerDialogBase::arrangeContent()
{
    // As with a Quick Column, a hidden or empty editor occupies no space. Keep
    // children's own size bindings, especially a Loader switching editor types.
    qreal w = 0, h = 0;
    for (auto *child : m_body->childItems()) {
        if (!child->isVisible() || child->size().isEmpty())
            continue;
        child->setY(h);
        w = qMax(w, child->width());
        h += child->height();
    }
    m_body->setImplicitWidth(w);
    m_body->setImplicitHeight(h);
}

QSizeF TimePickerDialogBase::layout(qreal)
{
    const auto *defaults = TimePickerDialogDefaults::instance();
    if (m_color.followsTheme() && m_color.update(m_titleSlot ? defaults->containerColor() : defaults->vibrantContainerColor()))
        emit containerColorChanged();
    prepare(defaults->shape(), containerColor());
    if (!isComponentComplete())
        return {0, 0};
    if (m_titleSlot) {
        m_titleSlot->setContentColor(message::palette()->onSurfaceVariant());
        m_titleSlot->setSource(m_title);
    }
    m_toggleSlot->setContentColor(message::palette()->onSurfaceVariant());
    m_toggleSlot->setSource(m_toggle);
    arrangeContent();

    constexpr qreal padding = 24, spacing = 20;
    const bool rtl = m_direction->rtl();
    const bool titled = m_titleSlot && !m_titleSlot->size().isEmpty();
    const qreal actionWidth = qMax(m_body->width(), m_toggleSlot->width() + 16 + m_actions->width());
    const qreal actionHeight = qMax<qreal>(40, qMax(m_toggleSlot->height(), m_actions->height()));
    const qreal width = titled ? qMax(actionWidth, m_titleSlot->width()) : actionWidth;
    qreal y = 0;
    if (titled) {
        m_titleSlot->setPosition({rtl ? width - m_titleSlot->width() : 0, y});
        y += m_titleSlot->height() + spacing;
    }
    m_body->setPosition({rtl ? width - m_body->width() : 0, y});
    if (m_body->height() > 0)
        y += m_body->height() + spacing;
    m_toggleSlot->setPosition({rtl ? width - m_toggleSlot->width() : 0, y + (actionHeight - m_toggleSlot->height()) / 2});
    m_actions->setPosition({rtl ? width - actionWidth : actionWidth - m_actions->width(), y + (actionHeight - m_actions->height()) / 2});
    m_panel->setPosition({padding, padding});
    m_panel->setSize({width, y + actionHeight});
    m_surface->setSize({width + 2 * padding, m_panel->height() + 2 * padding});
    return m_surface->size();
}

} // namespace md3e
