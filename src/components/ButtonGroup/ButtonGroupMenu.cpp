#include "ButtonGroupMenu.h"
#include "ButtonGroup.h"
#include "ButtonGroupLabel.h"
#include "../Button/ButtonStyle.h"
#include "../DropdownMenuItem/DropdownMenuItem.h"

#include <QQmlContext>

namespace md3e {

// Only the source button owns its callbacks and checked state. The menu entry
// mirrors the current label and enabled state, even while the button is hidden.
class ButtonGroupEntry final : public DropdownMenuItem {
    Q_OBJECT

  public:
    ButtonGroupEntry(ButtonGroup *group, QQuickItem *source)
        : m_group(group), m_source(source), m_text(new ButtonGroupLabel(true))
    {
        auto *slot = findChild<message::Slot *>(QStringLiteral("menuItemText"), Qt::FindDirectChildrenOnly);
        slot->install(m_text);
        connect(m_direction, &message::Direction::changed, this, [this] { m_text->setMirrored(m_direction->rtl()); });
        connect(source, &QQuickItem::enabledChanged, this, [this] { setEnabled(m_source && m_source->isEnabled()); });
        setEnabled(source->isEnabled());
        if (auto *context = qmlContext(source); context && context->isValid())
            QQmlProperty(source, QStringLiteral("Accessible.name"), context).connectNotifySignal(this, SLOT(updateLabel()));
        for (const auto &name : {QStringLiteral("label"), QStringLiteral("_inferredAccessibleName")})
            QQmlProperty(source, name).connectNotifySignal(this, SLOT(updateLabel()));
        updateLabel();
    }

    void initialize()
    {
        if (auto *context = qmlContext(m_group); context && context->isValid()) {
            QQmlEngine::setContextForObject(this, context);
            componentComplete();
        }
        m_text->setMirrored(m_direction->rtl());
    }

  private slots:
    void updateLabel()
    {
        if (!m_source)
            return;
        QString name;
        if (auto *context = qmlContext(m_source); context && context->isValid())
            name = QQmlProperty::read(m_source, QStringLiteral("Accessible.name"), context).toString();
        if (name.isEmpty())
            name = m_source->property("label").toString();
        if (name.isEmpty())
            name = m_source->property("_inferredAccessibleName").toString();
        m_text->setText(name);
    }

  private:
    void activate() override
    {
        const auto source = m_source;
        if (!source || !source->isEnabled() || !m_group->menuState() || !m_group->menuState()->isExpanded())
            return;
        m_group->menuState()->dismiss();
        if (!source || !source->isEnabled())
            return;
        // A hidden ButtonInput deliberately rejects a synthetic press. Deliver
        // its activation signal instead, so native observers run as well.
        if (auto *input = qobject_cast<ButtonInput *>(source.data())) {
            emit input->clicked();
            return;
        }
        const auto click = source->property("onClick").value<QJSValue>();
        const auto change = source->property("onCheckedChange").value<QJSValue>();
        if (click.isCallable())
            button::invoke(source, click);
        else if (change.isCallable())
            button::invoke(source, change, {QJSValue(!source->property("checked").toBool())});
        else if (source->inherits("QQuickAbstractButton"))
            QMetaObject::invokeMethod(source, "click");
    }

    ButtonGroup *const m_group;
    QPointer<QQuickItem> m_source;
    ButtonGroupLabel *const m_text;
};

ButtonGroupMenu::ButtonGroupMenu(ButtonGroup *group, QQuickItem *anchor) : DropdownMenu(anchor), m_group(group)
{
    connect(m_popup, &message::Popup::outsidePress, this, &ButtonGroupMenu::dismissMenu);
    connect(m_popup, &message::Popup::backPress, this, &ButtonGroupMenu::dismissMenu);
    if (auto *context = qmlContext(group); context && context->isValid()) {
        QQmlEngine::setContextForObject(this, context);
        componentComplete();
    }
}

void ButtonGroupMenu::dismissMenu()
{
    if (expanded() && m_group->menuState())
        m_group->menuState()->dismiss();
}

void ButtonGroupMenu::setSources(const QList<QPointer<QQuickItem>> &sources)
{
    if (m_sources == sources)
        return;
    for (auto *entry : std::as_const(m_entries)) {
        entry->setParentItem(nullptr);
        entry->deleteLater();
    }
    m_entries.clear();
    m_sources = sources;
    auto list = content();
    for (const auto &source : m_sources) {
        if (!source)
            continue;
        auto *entry = new ButtonGroupEntry(m_group, source);
        entry->setParent(list.object);
        list.append(&list, entry);
        entry->initialize();
        m_entries << entry;
    }
}

} // namespace md3e

#include "ButtonGroupMenu.moc"
