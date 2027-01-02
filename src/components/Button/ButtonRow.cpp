#include "ButtonRow.h"
#include "ButtonStyle.h"

#include <QMetaProperty>
#include <QQmlContext>
#include <QQmlProperty>
#include <QScopedValueRollback>

namespace md3e {

ButtonRow::ButtonRow(QQuickItem *parent, Layout layout) : QQuickItem(parent), m_layout(layout)
{
    connect(this, &QQuickItem::childrenChanged, this, &ButtonRow::syncChildren);
    connect(this, &QQuickItem::visibleChanged, this, &ButtonRow::relayout);
}

ButtonRow::~ButtonRow()
{
    // QQuickItem detaches visual children after the derived members are gone.
    disconnect(this, nullptr, this, nullptr);
    button::clearConnections(m_repeaterLinks);
    for (const auto &entry : std::as_const(m_entries)) {
        if (entry.item)
            disconnect(entry.item, nullptr, this, nullptr);
        for (const auto &link : entry.layoutLinks)
            disconnect(link);
    }
}

QQmlListProperty<QObject> ButtonRow::content()
{
    return property("data").value<QQmlListProperty<QObject>>();
}

void ButtonRow::setReady(bool ready)
{
    m_ready = ready;
    if (ready) {
        // A native group label can already belong to the row before QML
        // classBegin(). Apply changes made while construction was suspended.
        restyle();
        syncChildren();
    }
}

void ButtonRow::setMirrored(bool value)
{
    if (m_rtl == value)
        return;
    m_rtl = value;
    relayout();
}

void ButtonRow::setContentColor(const QColor &color)
{
    if (m_color == color)
        return;
    m_color = color;
    emit contentColorChanged();
    restyle();
}

void ButtonRow::setMetrics(QObject *typography, qreal icon, qreal gap)
{
    m_typography = typography;
    if (m_icon != icon) {
        m_icon = icon;
        emit iconSizeChanged();
    }
    if (m_gap != gap) {
        m_gap = gap;
        emit spacingChanged();
    }
    restyle();
}

QVariantList ButtonRow::styledItems() const
{
    QVariantList list;
    for (const auto &entry : m_entries) {
        if (entry.item)
            list.append(QVariant::fromValue(entry.item.data()));
    }
    return list;
}

ButtonRow::Entry ButtonRow::makeEntry(QQuickItem *item) const
{
    Entry entry;
    entry.item = item;
    const bool icon = item->property("iconSize").isValid() && item->property("opticalSize").isValid();
    entry.text = !icon && item->property("lineHeightMode").isValid() && item->property("text").isValid();
    entry.tint = (icon || entry.text) && item->property("color").value<QColor>() == QColor(Qt::black);
    entry.sizeIcon = icon && item->property("iconSize").toReal() == 22;
    if (auto *context = qmlContext(item); context && context->isValid())
        QQmlProperty::write(item, QStringLiteral("Accessible.ignored"), true, context);
    return entry;
}

void ButtonRow::setLeadingItem(QQuickItem *item)
{
    m_leading = item ? makeEntry(item) : Entry{};
    style(m_leading);
}

void ButtonRow::syncChildren()
{
    if (!m_ready)
        return;
    if (m_busy) {
        m_childrenDirty = true;
        polish();
        return;
    }
    QScopedValueRollback guard(m_busy, true);
    m_childrenDirty = false;
    button::clearConnections(m_repeaterLinks);
    QList<Entry> entries;
    const auto children = childItems();
    for (auto *item : children) {
        // Repeater is a position marker, not a visible member of the row.
        if (item->inherits("QQuickRepeater")) {
            // Repeater finishes stacking its delegates after childrenChanged.
            // Observe the completed insertion before publishing their positions.
            m_repeaterLinks.append(connect(item, SIGNAL(countChanged()), this, SLOT(syncChildren())));
            continue;
        }
        const auto old = std::find_if(m_entries.cbegin(), m_entries.cend(),
                                      [item](const Entry &entry) { return entry.item == item; });
        if (old != m_entries.cend()) {
            entries.append(*old);
            continue;
        }
        auto entry = makeEntry(item);
        if (entry.text && m_layout == Layout::Row) {
            QQmlProperty(item, QStringLiteral("text")).connectNotifySignal(this, SLOT(updateName()));
        }
        if (m_layout == Layout::Centered) {
            QQmlProperty::write(item, QStringLiteral("anchors.centerIn"), QVariant::fromValue<QQuickItem *>(this));
        } else {
            connect(item, &QQuickItem::implicitWidthChanged, this, &ButtonRow::relayout);
            connect(item, &QQuickItem::implicitHeightChanged, this, &ButtonRow::relayout);
            connect(item, &QQuickItem::visibleChanged, this, &ButtonRow::relayout);
            connect(item, &QQuickItem::widthChanged, this, &ButtonRow::relayout);
            connect(item, &QQuickItem::heightChanged, this, &ButtonRow::relayout);
        }
        if (auto *context = qmlContext(item); context && context->isValid()) {
            if (m_layout == Layout::Row) {
                const auto slot = metaObject()->method(metaObject()->indexOfSlot("relayout()"));
                for (const auto &key : {QStringLiteral("Layout.preferredWidth"), QStringLiteral("Layout.preferredHeight")}) {
                    const QQmlProperty prop(item, key, context);
                    if (prop.hasNotifySignal())
                        entry.layoutLinks.append(connect(prop.object(), prop.property().notifySignal(), this, slot));
                }
            }
        }
        style(entry);
        entries.append(entry);
    }
    for (const auto &entry : std::as_const(m_entries)) {
        if (!entry.item || !children.contains(entry.item)) {
            if (entry.item)
                disconnect(entry.item, nullptr, this, nullptr);
            // Layout notifications are sent by the attached object, not the item.
            for (const auto &link : entry.layoutLinks)
                disconnect(link);
        }
    }
    m_entries = std::move(entries);
    emit styledItemsChanged();
    updateName();
    layout();
    // Delegate creation may finish with a stackBefore() after childrenChanged.
    polish();
}

void ButtonRow::updatePolish()
{
    if (!m_ready)
        return;
    const auto items = childItems();
    if (m_childrenDirty || !std::is_sorted(m_entries.cbegin(), m_entries.cend(), [&items](const Entry &a, const Entry &b) {
            return items.indexOf(a.item) < items.indexOf(b.item);
        }))
        syncChildren();
    else
        relayout();
}

void ButtonRow::updateName()
{
    QString name;
    for (const auto &entry : std::as_const(m_entries)) {
        if (entry.item && entry.text) {
            name = entry.item->property("text").toString();
            if (!name.isEmpty())
                break;
        }
    }
    if (m_name != name) {
        m_name = name;
        emit accessibleNameChanged();
    }
}

void ButtonRow::restyle()
{
    if (!m_ready || m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    style(m_leading);
    for (auto &entry : m_entries)
        style(entry);
    layout();
}

void ButtonRow::style(Entry &entry)
{
    auto *item = entry.item.data();
    if (!item)
        return;
    if (entry.tint) {
        if (entry.previousColor.isValid() && item->property("color").value<QColor>() != entry.previousColor)
            entry.tint = false;
        else if (m_color.isValid() && entry.previousColor != m_color) {
            item->setProperty("color", m_color);
            entry.previousColor = m_color;
        }
    }
    if (entry.sizeIcon) {
        if (entry.previousIconSize >= 0 && item->property("iconSize").toReal() != entry.previousIconSize)
            entry.sizeIcon = false;
        else if (entry.previousIconSize != m_icon) {
            item->setProperty("iconSize", m_icon);
            entry.previousIconSize = m_icon;
        }
    }
    if (!entry.text || m_layout != Layout::Row || !m_typography)
        return;
    QFont font;
    const auto family = m_typography->property("family").toString();
    if (!family.isEmpty())
        font.setFamily(family);
    font.setPixelSize(m_typography->property("pixelSize").toInt());
    font.setWeight(QFont::Weight(m_typography->property("weight").toInt()));
    font.setLetterSpacing(QFont::AbsoluteSpacing, m_typography->property("letterSpacing").toReal());
    entry.textStyle.apply(item, font);
    entry.preferredHeight = m_typography->property("lineHeight").toReal();
    item->setProperty("lineHeightMode", QStringLiteral("FixedHeight"));
    item->setProperty("lineHeight", entry.preferredHeight);
    item->setProperty("verticalAlignment", int(Qt::AlignVCenter));
}

void ButtonRow::relayout()
{
    if (!m_ready || m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    layout();
}

void ButtonRow::layout()
{
    if (m_layout == Layout::Centered)
        return;
    qreal total = 0, highest = 0;
    int count = 0;
    for (auto &entry : m_entries) {
        auto *item = entry.item.data();
        if (!item || (isVisible() && !item->isVisible())) {
            entry.naturalSize = {};
            continue;
        }
        qreal w = item->implicitWidth() > 0 ? item->implicitWidth() : item->width();
        qreal h = item->implicitHeight() > 0 ? item->implicitHeight() : item->height();
        if (entry.sizeIcon)
            w = h = m_icon;
        else if (entry.text && entry.preferredHeight >= 0 && item->property("lineCount").toInt() <= 1)
            h = entry.preferredHeight;
        if (auto *context = qmlContext(item); context && context->isValid()) {
            const auto preferredW = QQmlProperty::read(item, QStringLiteral("Layout.preferredWidth"), context);
            const auto preferredH = QQmlProperty::read(item, QStringLiteral("Layout.preferredHeight"), context);
            if (preferredW.isValid() && preferredW.toReal() >= 0)
                w = preferredW.toReal();
            if (preferredH.isValid() && preferredH.toReal() >= 0)
                h = preferredH.toReal();
        }
        entry.naturalSize = QSizeF(qCeil(w), qCeil(h));
        if (entry.naturalSize.isEmpty())
            continue;
        total += entry.naturalSize.width() + (count++ ? m_gap : 0);
        highest = qMax(highest, entry.naturalSize.height());
    }
    setImplicitSize(total, highest);
    qreal x = 0;
    for (const auto &entry : std::as_const(m_entries)) {
        if (!entry.item || entry.naturalSize.isEmpty())
            continue;
        const auto size = entry.naturalSize;
        entry.item->setSize(size);
        entry.item->setPosition({m_rtl ? total - x - size.width() : x, qreal(qRound((highest - size.height()) / 2))});
        x += size.width() + m_gap;
    }
}

} // namespace md3e
