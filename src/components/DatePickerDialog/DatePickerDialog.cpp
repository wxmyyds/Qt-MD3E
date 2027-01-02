#include "DatePickerDialog.h"
#include "../Button/ButtonStyle.h"
#include "../DropdownMenuPopup/MenuViewport.h"

#include <QQmlContext>
#include <QScopedValueRollback>

namespace md3e {

// A calendar can be a direct child or supplied by a Loader. Both can find the
// owning surface, without requiring a particular calendar implementation.
class DatePickerDialogBody final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QQuickItem *_datePickerDialog READ dialog CONSTANT)
  public:
    DatePickerDialogBody(QQuickItem *parent, DatePickerDialog *dialog) : QQuickItem(parent), m_dialog(dialog) {}
    QQuickItem *dialog() const { return m_dialog; }
  private:
    QPointer<QQuickItem> m_dialog;
};

static QQmlProperty minimumHeightOf(QQuickItem *item)
{
    if (auto *context = qmlContext(item); context && context->isValid())
        return QQmlProperty(item, QStringLiteral("Layout.minimumHeight"), context);
    return {};
}

DatePickerDialog::DatePickerDialog(QQuickItem *parent)
    : PickerDialog(true, parent), m_viewport(new message::Viewport(m_panel, false))
{
    m_viewport->setObjectName(QStringLiteral("dateDialogViewport"));
    m_actions->stackAfter(m_viewport);
    m_body = new DatePickerDialogBody(m_viewport->contentItem(), this);
    connect(m_body, &QQuickItem::childrenChanged, this, &DatePickerDialog::watchBody);
    connect(this, &DatePickerDialog::visibleInOverlayChanged, this, [this] {
        disconnect(m_focusObserver);
        resetScroll();
        if (visibleInOverlay() && window())
            m_focusObserver = connect(window(), &QQuickWindow::activeFocusItemChanged, this, &DatePickerDialog::revealFocus);
    });
    setColors(new DatePickerColors(this));
}

DatePickerDialog::~DatePickerDialog()
{
    disconnect(m_focusObserver);
    button::clearConnections(m_observers);
    disconnect(m_body, nullptr, this, nullptr);
}

void DatePickerDialog::setTonalElevation(qreal value)
{
    if (m_tone == value)
        return;
    m_tone = value;
    refresh();
    emit tonalElevationChanged();
}

void DatePickerDialog::setColors(DatePickerColors *value)
{
    if (m_colors == value)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, value);
    if (value) {
        connect(value, &DatePickerColors::containerColorChanged, this, &DatePickerDialog::refresh);
        connect(value, &QObject::destroyed, this, [this] {
            m_colors.set(this, nullptr);
            refresh();
            emit colorsChanged();
        });
    }
    refresh();
    emit colorsChanged();
}

void DatePickerDialog::watchBody()
{
    button::clearConnections(m_observers);
    const auto observe = [this](const QQmlProperty &property, const char *slot) {
        if (property.hasNotifySignal()) {
            const auto method = metaObject()->method(metaObject()->indexOfSlot(slot));
            m_observers << connect(property.object(), property.property().notifySignal(), this, method);
        }
    };
    auto *first = m_body->childItems().value(0);
    m_picker = first;
    if (first && first->property("sourceComponent").isValid()) {
        const QQmlProperty item(first, QStringLiteral("item"));
        if (item.isValid()) {
            observe(item, "watchBody()");
            m_picker = item.read().value<QQuickItem *>();
        }
    }
    if (m_picker) {
        m_observers << connect(m_picker, &QQuickItem::implicitWidthChanged, this, &DatePickerDialog::bodySizeChanged)
                    << connect(m_picker, &QQuickItem::implicitHeightChanged, this, &DatePickerDialog::bodySizeChanged);
        observe(minimumHeightOf(m_picker), "bodySizeChanged()");
    }
    bodySizeChanged();
}

void DatePickerDialog::bodySizeChanged()
{
    // A width-dependent implicit height may change while sizing the Loader.
    if (m_sizing)
        polish();
    else
        refresh();
}

void DatePickerDialog::updatePolish() { refresh(); }

void DatePickerDialog::resetScroll()
{
    m_viewport->cancel();
    m_viewport->setContentY(0);
}

void DatePickerDialog::revealFocus()
{
    auto *item = window() ? window()->activeFocusItem() : nullptr;
    if (!item || !m_viewport->interactive() || !m_body->isAncestorOf(item) || item->height() > m_viewport->height())
        return;
    const auto bounds = item->mapRectToItem(m_viewport, item->boundingRect());
    const qreal delta = bounds.top() < 0 ? bounds.top() : qMax<qreal>(0, bounds.bottom() - m_viewport->height());
    if (delta != 0) {
        m_viewport->cancel();
        m_viewport->setContentY(m_viewport->contentY() + delta);
    }
}

QSizeF DatePickerDialog::layout(qreal)
{
    QScopedValueRollback guard(m_sizing, true);
    prepare(message::metric("datePicker.modalRadius"), m_colors ? m_colors->containerColor() : QColor(), m_tone);
    if (!isComponentComplete())
        return {0, 0};

    const QSizeF available = window() ? window()->contentItem()->size() - QSizeF(32, 32)
                                      : QSizeF(360, message::metric("datePicker.modalHeight"));
    const qreal w = qMax<qreal>(0, qMin(available.width(), qMax<qreal>(360, m_picker ? m_picker->implicitWidth() : 0)));
    const qreal preferred = m_picker ? m_picker->implicitHeight() : 400;
    const qreal footer = m_actions->height() + 16;
    const qreal h = qMax<qreal>(0, qMin(available.height(), preferred + footer));
    const qreal viewportHeight = qMax<qreal>(0, h - footer);
    const qreal minimum = m_picker ? minimumHeightOf(m_picker).read().toReal() : 0;
    const qreal extent = qMax(viewportHeight, minimum > 0 ? minimum : m_picker ? preferred : 0);
    m_surface->setSize({w, h});
    m_panel->setSize(m_surface->size());
    if (m_viewport->contentHeight() != extent)
        resetScroll();
    m_viewport->setExtent({w, viewportHeight}, extent, m_direction->rtl());
    m_body->setSize({w, extent});
    for (auto *child : m_body->childItems())
        child->setSize(m_body->size());
    m_actions->setPosition({m_direction->rtl() ? 12 : w - 12 - m_actions->width(), h - 8 - m_actions->height()});
    return m_surface->size();
}

} // namespace md3e

#include "DatePickerDialog.moc"
