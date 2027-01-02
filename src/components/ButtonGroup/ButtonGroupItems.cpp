#include "ButtonGroupItems.h"
#include "ButtonGroupLabel.h"
#include "../Badge/ComponentSlot.h"
#include "../TooltipBox/MessageItems.h"
#include "MaterialSymbol.h"

#include <QFontMetricsF>
#include <QQmlContext>

namespace md3e {

ButtonGroupLabel::ButtonGroupLabel(bool wrap) : m_text(new SnackbarText(wrap, this)), m_wrap(wrap)
{
    m_text->setColor(Qt::black); // Default text color inherited by ButtonRow and message::Slot.
    connect(m_text, &SnackbarText::textChanged, this, &ButtonGroupLabel::measure);
    connect(m_text, &SnackbarText::fontChanged, this, &ButtonGroupLabel::measure);
    connect(m_text, &SnackbarText::implicitHeightChanged, this, &ButtonGroupLabel::measure);
    connect(m_text, &SnackbarText::textChanged, this, &ButtonGroupLabel::textChanged);
    connect(m_text, &SnackbarText::lineCountChanged, this, &ButtonGroupLabel::lineCountChanged);
    if (wrap)
        connect(this, &QQuickItem::widthChanged, this, [this] { m_text->setWidth(width()); });
}

void ButtonGroupLabel::measure()
{
    qreal preferred = m_text->implicitWidth();
    if (m_wrap) {
        preferred = 0;
        const QFontMetricsF metrics(font());
        for (const auto &line : text().split(u'\n'))
            preferred = qMax(preferred, metrics.horizontalAdvance(line));
    }
    setImplicitSize(qCeil(preferred), m_text->implicitHeight());
}

void ButtonGroupLabel::setLineHeight(qreal height)
{
    if (height == m_lineHeight)
        return;
    m_lineHeight = height;
    m_text->setTypography(font(), height);
}

ButtonGroupClickableItem::ButtonGroupClickableItem(QQuickItem *parent)
    : QQuickItem(parent), m_button(new FilledTonalButton(this)), m_slot(new ComponentSlot(nullptr)),
      m_label(new ButtonGroupLabel(false))
{
    setFlag(ItemIsFocusScope);
    m_button->setFocus(true);
    m_button->setElevation(nullptr);
    m_slot->setVisible(false);
    m_slot->setParent(m_button);
    m_label->setParent(m_button);
    auto content = m_button->content();
    content.append(&content, m_slot);
    content.append(&content, m_label);
    connect(m_slot, &ComponentSlot::itemChanged, this, &ButtonGroupClickableItem::updateIcon);
    connect(m_button, &ButtonBase::resolvedContentColorChanged, this, &ButtonGroupClickableItem::updateIcon);
    connect(m_button, &ButtonBase::defaultIconSizeChanged, this, &ButtonGroupClickableItem::updateIcon);
    connect(m_button, &ButtonBase::onClickChanged, this, &ButtonGroupClickableItem::onClickChanged);
    connect(m_button, &ButtonInput::downChanged, this, &ButtonGroupClickableItem::downChanged);
    connect(m_button, &QQuickItem::implicitWidthChanged, this, &ButtonGroupClickableItem::updateSize);
    connect(m_button, &QQuickItem::implicitHeightChanged, this, &ButtonGroupClickableItem::updateSize);
    updateIcon();
    updateSize();
}

ButtonGroupClickableItem::~ButtonGroupClickableItem()
{
    disconnect(m_button, nullptr, this, nullptr);
    disconnect(m_slot, nullptr, this, nullptr);
}

void ButtonGroupClickableItem::componentComplete()
{
    QQuickItem::componentComplete();
    message::attached(this, "Accessible.ignored", true);
    message::attached(this, "Accessible.name", label());
    message::attached(this, "LayoutMirroring.childrenInherit", true);
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlEngine::setContextForObject(m_button, context);
        static_cast<QQmlParserStatus *>(m_button)->componentComplete();
    }
    m_slot->setSource(m_icon);
}

QString ButtonGroupClickableItem::label() const { return m_label->text(); }

void ButtonGroupClickableItem::setLabel(const QString &text)
{
    if (text == label())
        return;
    m_label->setText(text);
    if (isComponentComplete())
        message::attached(this, "Accessible.name", text);
    emit labelChanged();
}

void ButtonGroupClickableItem::setIcon(QQmlComponent *component)
{
    if (m_icon == component)
        return;
    disconnect(m_iconDestroyed);
    m_icon.set(this, component);
    if (component)
        m_iconDestroyed = connect(component, &QObject::destroyed, this, &ButtonGroupClickableItem::iconChanged);
    if (isComponentComplete())
        m_slot->setSource(component);
    emit iconChanged();
}

void ButtonGroupClickableItem::updateIcon()
{
    auto *icon = m_slot->item();
    m_slot->setVisible(icon != nullptr);
    m_slot->setContentColor(m_button->resolvedContentColor());
    if (auto *symbol = qobject_cast<MaterialSymbol *>(icon)) {
        symbol->setIconSize(m_button->defaultIconSize());
        symbol->setColor(m_button->resolvedContentColor());
        message::attached(symbol, "Accessible.ignored", true);
    }
}

void ButtonGroupClickableItem::setWeight(qreal value)
{
    if (m_weight == value || (qIsNaN(m_weight) && qIsNaN(value)))
        return;
    m_weight = value;
    emit weightChanged();
}

void ButtonGroupClickableItem::updateSize()
{
    setImplicitSize(m_button->implicitWidth(), m_button->implicitHeight());
}

void ButtonGroupClickableItem::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (now.size() != old.size())
        m_button->setSize(now.size());
}

ButtonGroupToggleableItem::ButtonGroupToggleableItem(QQuickItem *parent)
    : FilledTonalToggleButton(parent), m_label(new ButtonGroupLabel(false))
{
    m_label->setParent(this);
    auto children = content();
    children.append(&children, m_label);
}

void ButtonGroupToggleableItem::componentComplete()
{
    message::attached(this, "Accessible.name", label());
    FilledTonalToggleButton::componentComplete();
}

QString ButtonGroupToggleableItem::label() const { return m_label->text(); }

void ButtonGroupToggleableItem::setLabel(const QString &text)
{
    if (text == label())
        return;
    m_label->setText(text);
    if (isComponentComplete())
        message::attached(this, "Accessible.name", text);
    emit labelChanged();
}

void ButtonGroupToggleableItem::setWeight(qreal value)
{
    if (m_weight == value || (qIsNaN(m_weight) && qIsNaN(value)))
        return;
    m_weight = value;
    emit weightChanged();
}

} // namespace md3e
