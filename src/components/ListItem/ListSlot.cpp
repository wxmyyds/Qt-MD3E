#include "ListSlot.h"
#include "Typography.h"

#include <QQmlContext>
#include <QQmlProperty>
#include <QTextOption>

namespace md3e {

ListSlot::ListSlot(QQuickItem *parent, const QString &name, TypeStyle *style, bool multiline)
    : QQuickItem(parent), m_style(style), m_multiline(multiline)
{
    setObjectName(name);
    setVisible(false);
}

void ListSlot::setItem(QQuickItem *item)
{
    if (m_item == item)
        return;
    if (m_item) {
        disconnect(m_item, nullptr, this, nullptr);
        m_item->setParentItem(nullptr);
        m_item->deleteLater();
    }
    m_item = item;
    setVisible(item);
    if (item) {
        item->setParentItem(this);
        const bool icon = item->property("iconSize").isValid() && item->property("opticalSize").isValid();
        m_text = !icon && item->property("lineHeightMode").isValid() && item->property("text").isValid();
        m_tint = (icon || m_text) && item->property("color").value<QColor>() == Qt::black;
        m_sizeIcon = icon && item->property("iconSize").toReal() == 22;
        if (m_text) {
            if (m_multiline)
                item->setProperty("wrapMode", int(QTextOption::WrapAtWordBoundaryOrAnywhere));
            else
                item->setProperty("elide", int(Qt::ElideRight));
            const auto property = QQmlProperty(item, QStringLiteral("text")).property();
            if (property.hasNotifySignal())
                connect(item, property.notifySignal(), this, QMetaMethod::fromSignal(&ListSlot::metricsChanged));
        }
        if (!item->isFocusScope() && !item->property("focusReason").isValid())
            QQmlProperty::write(item, QStringLiteral("Accessible.ignored"), true, qmlContext(item));
        for (auto signal : {&QQuickItem::implicitWidthChanged, &QQuickItem::implicitHeightChanged,
                            &QQuickItem::widthChanged, &QQuickItem::heightChanged})
            connect(item, signal, this, &ListSlot::metricsChanged);
    }
    emit itemChanged();
    emit metricsChanged();
}

QString ListSlot::label() const
{
    return m_item && m_text ? m_item->property("text").toString() : QString();
}

void ListSlot::style(const QColor &color, qreal iconSize)
{
    if (m_color != color) {
        m_color = color;
        emit contentColorChanged();
    }
    if (m_iconSize != iconSize) {
        m_iconSize = iconSize;
        emit iconSizeChanged();
    }
    if (!m_item)
        return;
    if (m_tint && m_item->property("color").value<QColor>().rgba() != color.rgba())
        m_item->setProperty("color", color);
    if (m_sizeIcon && iconSize > 0 && m_item->property("iconSize").toReal() != iconSize)
        m_item->setProperty("iconSize", iconSize);
    if (m_text && m_style)
        m_textStyle.apply(m_item, m_style->font());
}

void ListSlot::measure(qreal availableWidth)
{
    if (!m_item) {
        setImplicitSize(0, 0);
        setSize({0, 0});
        return;
    }
    const qreal naturalWidth = m_item->implicitWidth() > 0 ? m_item->implicitWidth() : m_item->width();
    const qreal width = availableWidth >= 0 ? availableWidth : m_text ? naturalWidth : m_item->width();
    if (availableWidth >= 0 || m_text)
        m_item->setWidth(width);
    const qreal height = m_item->height();
    setImplicitSize(naturalWidth, height);
    setSize({width, height});
}

} // namespace md3e
