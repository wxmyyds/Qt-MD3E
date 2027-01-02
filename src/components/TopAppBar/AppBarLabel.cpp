#include "AppBarLabel.h"

#include <QAccessible>
#include <QFontMetricsF>
#include <QQmlContext>
#include <QQmlProperty>
#include <QTextOption>

namespace md3e {

AppBarLabel::AppBarLabel(QQuickItem *parent, bool headline, bool multiline)
    : ComponentSlot(parent), m_headline(headline), m_multiline(multiline)
{
    connect(this, &ComponentSlot::itemChanged, this, &AppBarLabel::loaded);
    connect(this, &QQuickItem::implicitWidthChanged, this, &AppBarLabel::metricsChanged);
    connect(this, &QQuickItem::implicitHeightChanged, this, &AppBarLabel::metricsChanged);
}

void AppBarLabel::loaded()
{
    auto *label = item();
    m_text = label && label->property("lineHeightMode").isValid() && label->property("text").isValid();
    m_autoName = false;
    if (m_text) {
        QQmlProperty(label, QStringLiteral("text")).connectNotifySignal(this, SLOT(textChanged()));
        QQmlProperty(label, QStringLiteral("lineCount")).connectNotifySignal(this, SIGNAL(metricsChanged()));
        label->setProperty("verticalAlignment", int(Qt::AlignVCenter));
        label->setProperty("lineHeightMode", 1); // Text.FixedHeight
        label->setProperty("wrapMode", int(m_multiline ? QTextOption::WrapAtWordBoundaryOrAnywhere : QTextOption::NoWrap));
        if (!m_multiline) {
            label->setProperty("maximumLineCount", 1);
            label->setProperty("elide", int(Qt::ElideRight));
        }
        if (auto *context = qmlContext(label); context && context->isValid()) {
            if (m_headline) {
                QQmlProperty::write(label, QStringLiteral("Accessible.role"), int(QAccessible::Heading), context);
                m_autoName = QQmlProperty::read(label, QStringLiteral("Accessible.name"), context).toString().isEmpty();
            }
            QQmlProperty::write(label, QStringLiteral("Accessible.ignored"), !m_exposed, context);
        }
        applyStyle();
    }
    textChanged();
}

void AppBarLabel::textChanged()
{
    if (m_autoName && item()) {
        if (auto *context = qmlContext(item()); context && context->isValid())
            QQmlProperty::write(item(), QStringLiteral("Accessible.name"), item()->property("text"), context);
    }
    emit metricsChanged();
}

void AppBarLabel::setStyle(QObject *style, qreal lineHeight, const QColor &ink, bool centered)
{
    QFont font;
    font.setFamily(style->property("family").toString());
    font.setPixelSize(qRound(style->property("pixelSize").toReal()));
    font.setWeight(static_cast<QFont::Weight>(style->property("weight").toInt()));
    font.setLetterSpacing(QFont::AbsoluteSpacing, style->property("letterSpacing").toReal());
    if (font == m_font && lineHeight == m_lineHeight && ink == contentColor() && centered == m_centered)
        return;
    m_font = font;
    m_lineHeight = lineHeight;
    m_centered = centered;
    setContentColor(ink);
    applyStyle();
}

void AppBarLabel::applyStyle()
{
    if (!m_text || !item())
        return;
    applyFont(m_font);
    item()->setProperty("horizontalAlignment", int(m_centered ? Qt::AlignHCenter : Qt::AlignLeft));
    item()->setProperty("lineHeight", m_lineHeight);
    item()->setProperty("color", contentColor());
}

void AppBarLabel::setExposed(bool exposed)
{
    if (m_exposed == exposed)
        return;
    m_exposed = exposed;
    if (m_text && item()) {
        if (auto *context = qmlContext(item()); context && context->isValid())
            QQmlProperty::write(item(), QStringLiteral("Accessible.ignored"), !m_exposed, context);
    }
}

qreal AppBarLabel::measure(qreal width)
{
    auto *label = item();
    if (!label)
        return 0;
    label->setWidth(width);
    qreal height = label->implicitHeight();
    if (m_text) {
        if (m_multiline)
            height = label->property("lineCount").toInt() * m_lineHeight;
        else
            height = label->property("text").toString().isEmpty() ? 0 : m_lineHeight;
    }
    fit({width, height});
    return height;
}

qreal AppBarLabel::baselineInset() const
{
    const QFontMetricsF metrics(m_font);
    return qMax<qreal>(0, (m_lineHeight - metrics.ascent() + metrics.descent()) / 2);
}

} // namespace md3e
