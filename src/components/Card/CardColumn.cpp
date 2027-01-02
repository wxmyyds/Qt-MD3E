#include "CardColumn.h"

#include <QMetaProperty>
#include <QQmlContext>
#include <QQmlProperty>
#include <QScopedValueRollback>
#include <limits>

namespace md3e {
namespace {

struct Cell {
    QQuickItem *item;
    QSizeF preferred, minimum, maximum;
    QMarginsF margins;
    Qt::Alignment alignment;
    bool fillWidth, fillHeight;
};

QVariant hint(QQuickItem *item, const char *property)
{
    if (auto *ctx = qmlContext(item); ctx && ctx->isValid())
        return QQmlProperty::read(item, QStringLiteral("Layout.") + QString::fromLatin1(property), ctx);
    return {};
}

Cell measure(QQuickItem *item, const QSizeF &initial)
{
    const auto metric = [item](const char *property, qreal fallback = 0) {
        const auto v = hint(item, property);
        return v.isValid() && v.toReal() >= 0 ? v.toReal() : fallback;
    };
    const QSizeF minimum(metric("minimumWidth"), metric("minimumHeight"));
    const qreal limit = std::numeric_limits<qreal>::max();
    const auto maximum = QSizeF(metric("maximumWidth", limit), metric("maximumHeight", limit)).expandedTo(minimum);
    const QSizeF preferred(metric("preferredWidth", item->implicitWidth() > 0 ? item->implicitWidth() : initial.width()),
                           metric("preferredHeight", item->implicitHeight() > 0 ? item->implicitHeight() : initial.height()));
    return {item, preferred.expandedTo(minimum).boundedTo(maximum), minimum, maximum,
            {metric("leftMargin"), metric("topMargin"), metric("rightMargin"), metric("bottomMargin")},
            Qt::Alignment(hint(item, "alignment").toInt()), hint(item, "fillWidth").toBool(),
            hint(item, "fillHeight").toBool()};
}

} // namespace

CardColumn::CardColumn(QQuickItem *parent) : QQuickItem(parent)
{
    connect(this, &QQuickItem::childrenChanged, this, &CardColumn::rebuild);
    connect(this, &QQuickItem::visibleChanged, this, &CardColumn::layout);
}

CardColumn::~CardColumn()
{
    disconnect(this, nullptr, this, nullptr);
    for (const auto &link : std::as_const(m_links))
        disconnect(link);
}

QQmlListProperty<QObject> CardColumn::content()
{
    return property("data").value<QQmlListProperty<QObject>>();
}

void CardColumn::apply(const QColor &color, bool mirrored, bool ready)
{
    const bool first = ready && !m_ready;
    const bool relayout = m_rtl != mirrored;
    m_rtl = mirrored;
    m_ready = ready;
    if (m_color != color) {
        const auto old = m_color;
        m_color = color;
        for (auto &label : m_labels) {
            if (label.item && label.tint) {
                label.tint = label.item->property("color").value<QColor>().rgba() == old.rgba();
                if (label.tint)
                    label.item->setProperty("color", color);
            }
        }
        emit contentColorChanged();
    }
    if (first)
        rebuild();
    else if (relayout)
        layout();
}

void CardColumn::rebuild()
{
    if (!m_ready)
        return;
    if (m_busy) {
        polish();
        return;
    }
    for (const auto &link : std::as_const(m_links))
        disconnect(link);
    m_links.clear();
    QList<Entry> entries;
    QList<Label> labels;
    const auto children = childItems();
    for (auto *item : children) {
        if (item->inherits("QQuickRepeater")) {
            // Repeater stacks new delegates after childrenChanged.
            m_links.append(connect(item, SIGNAL(countChanged()), this, SLOT(rebuild())));
            continue;
        }
        const auto old = std::find_if(m_entries.cbegin(), m_entries.cend(), [item](const Entry &e) { return e.item == item; });
        entries.append({item, old == m_entries.cend() ? item->size() : old->initialSize});
        for (auto signal : {&QQuickItem::implicitWidthChanged, &QQuickItem::implicitHeightChanged, &QQuickItem::visibleChanged})
            m_links.append(connect(item, signal, this, &CardColumn::layout));
        if (auto *ctx = qmlContext(item); ctx && ctx->isValid()) {
            for (auto key : {"minimumWidth", "maximumWidth", "preferredWidth", "minimumHeight", "maximumHeight",
                             "preferredHeight", "fillWidth", "fillHeight", "alignment", "margins", "leftMargin",
                             "rightMargin", "topMargin", "bottomMargin"}) {
                const QQmlProperty prop(item, QStringLiteral("Layout.") + QString::fromLatin1(key), ctx);
                if (prop.hasNotifySignal()) {
                    const auto slot = metaObject()->method(metaObject()->indexOfSlot("layout()"));
                    m_links.append(connect(prop.object(), prop.property().notifySignal(), this, slot));
                }
            }
        }
    }
    const auto visit = [&](auto &&self, QQuickItem *item) -> void {
        const bool icon = item->property("iconSize").isValid() && item->property("opticalSize").isValid();
        const bool text = !icon && item->property("text").isValid() && item->property("lineHeightMode").isValid();
        if (text || icon) {
            const auto prev = std::find_if(m_labels.cbegin(), m_labels.cend(), [item](const Label &e) { return e.item == item; });
            const bool tint = prev != m_labels.cend() ? prev->tint : item->property("color").value<QColor>() == Qt::black;
            if (tint && prev == m_labels.cend())
                item->setProperty("color", m_color);
            labels.append({item, text, tint});
            if (text) {
                const auto prop = item->metaObject()->property(item->metaObject()->indexOfProperty("text"));
                const auto slot = metaObject()->method(metaObject()->indexOfSlot("updateLabel()"));
                if (prop.hasNotifySignal())
                    m_links.append(connect(item, prop.notifySignal(), this, slot));
            }
        }
        // A symbol may contain its own glyph Text. It is not the card label.
        if (icon)
            return;
        m_links.append(connect(item, &QQuickItem::childrenChanged, this, &CardColumn::rebuild));
        const auto nested = item->childItems();
        for (auto *child : nested)
            self(self, child);
    };
    for (const auto &entry : std::as_const(entries))
        visit(visit, entry.item);
    m_entries = std::move(entries);
    m_labels = std::move(labels);
    updateLabel();
    layout();
}

void CardColumn::updateLabel()
{
    QString name;
    for (const auto &label : std::as_const(m_labels)) {
        if (label.text && label.item) {
            name = label.item->property("text").toString();
            if (!name.isEmpty())
                break;
        }
    }
    if (m_label != name) {
        m_label = name;
        emit labelChanged();
    }
}

void CardColumn::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickItem::geometryChange(geometry, previous);
    if (geometry.size() != previous.size())
        layout();
}

void CardColumn::updatePolish() { rebuild(); }

void CardColumn::layout()
{
    if (!m_ready)
        return;
    if (m_busy) {
        polish();
        return;
    }
    QScopedValueRollback guard(m_busy, true);
    QList<Cell> cells;
    qreal naturalWidth = 0, naturalHeight = 0, stretch = 0;
    for (const auto &entry : std::as_const(m_entries)) {
        if (!entry.item || (isVisible() && !entry.item->isVisible()))
            continue;
        const auto cell = measure(entry.item, entry.initialSize);
        cells.append(cell);
        naturalWidth = qMax(naturalWidth, cell.preferred.width() + cell.margins.left() + cell.margins.right());
        naturalHeight += cell.preferred.height() + cell.margins.top() + cell.margins.bottom();
        if (cell.fillHeight)
            stretch += qMax<qreal>(1, cell.preferred.height());
    }
    setImplicitSize(naturalWidth, naturalHeight);
    qreal spare = height() - naturalHeight;
    const qreal slotExtra = !stretch && !cells.isEmpty() ? qMax<qreal>(0, spare / cells.size()) : 0;
    // A fill item at its limit cannot take its full share. Redistribute the
    // difference to the remaining fill items, for both growth and shrinkage.
    while (stretch > 0 && spare != 0) {
        const qreal unit = spare / stretch;
        bool constrained = false;
        for (auto &cell : cells) {
            if (!cell.fillHeight)
                continue;
            const qreal h = cell.preferred.height();
            const qreal weight = qMax<qreal>(1, h);
            const qreal requested = h + unit * weight;
            const qreal bounded = qBound(cell.minimum.height(), requested, cell.maximum.height());
            if (requested == bounded)
                continue;
            spare -= bounded - h;
            stretch -= weight;
            cell.preferred.setHeight(bounded);
            cell.fillHeight = false;
            constrained = true;
        }
        if (!constrained)
            break;
    }
    qreal y = 0;
    for (const auto &cell : std::as_const(cells)) {
        const qreal left = m_rtl ? cell.margins.right() : cell.margins.left();
        const qreal space = qMax<qreal>(0, width() - cell.margins.left() - cell.margins.right());
        const qreal w = qBound(cell.minimum.width(), cell.fillWidth ? space : qMin(space, cell.preferred.width()), cell.maximum.width());
        const qreal share = cell.fillHeight ? spare * qMax<qreal>(1, cell.preferred.height()) / stretch : 0;
        const qreal h = qBound(cell.minimum.height(), cell.preferred.height() + share, cell.maximum.height());
        qreal x = cell.alignment.testFlag(Qt::AlignHCenter) ? (space - w) / 2
            : cell.alignment.testFlag(Qt::AlignRight) ? space - w : 0;
        const qreal dy = cell.alignment.testFlag(Qt::AlignTop) ? 0 : cell.alignment.testFlag(Qt::AlignBottom) ? slotExtra : slotExtra / 2;
        y += cell.margins.top();
        if (m_rtl)
            x = space - w - x;
        cell.item->setPosition({left + x, y + dy});
        cell.item->setSize({w, h});
        y += h + slotExtra + cell.margins.bottom();
    }
}

} // namespace md3e
