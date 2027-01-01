#include "ScrollFieldItem.h"
#include "../TooltipBox/MessageItems.h"
#include <QPainter>

namespace md3e {

ScrollFieldItem::ScrollFieldItem(QQuickItem *parent) : QQuickPaintedItem(parent)
{
    connect(&m_scale, &InkMotion::valueChanged, this, [this](const QVariant &value) {
        m_emphasis = value.toReal();
        updateMetrics();
        emit emphasisChanged();
    });
    connect(&m_ink, &InkMotion::valueChanged, this, &ScrollFieldItem::updateColor);
    connect(this, &QQuickItem::enabledChanged, this, &ScrollFieldItem::refresh);
    connect(this, &QQuickItem::visibleChanged, this, &ScrollFieldItem::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ScrollFieldItem::refresh);
    updateText();
}

void ScrollFieldItem::componentComplete()
{
    QQuickPaintedItem::componentComplete();
    if (!m_colors) setColors(new ScrollFieldColors(this));
    refresh();
}

QString ScrollFieldItem::digits(QLocale locale, int value, int minimum)
{
    locale.setNumberOptions(QLocale::OmitGroupSeparator);
    auto text = locale.toString(value);
    while (text.size() < minimum) text.prepend(locale.zeroDigit());
    return text;
}

QString ScrollFieldItem::formatDigits(int value, int minimum) const
{
    return digits(m_locale, value, minimum);
}

void ScrollFieldItem::setLocale(const QLocale &locale)
{
    if (m_locale == locale) return;
    m_locale = locale;
    updateText();
}

void ScrollFieldItem::setIndex(int index)
{
    if (m_index == index) return;
    m_index = index;
    updateText();
    emit indexChanged();
}

void ScrollFieldItem::setMinDigits(int digits)
{
    if (m_digits == digits) return;
    m_digits = digits;
    updateText();
    emit minDigitsChanged();
}

void ScrollFieldItem::setText(const QString &text)
{
    m_customText = true;
    if (m_text == text) return;
    m_text = text;
    updateMetrics();
    emit textChanged();
}

void ScrollFieldItem::updateText()
{
    if (m_customText) return;
    const auto text = formatDigits(m_index, m_digits);
    if (text == m_text) return;
    m_text = text;
    updateMetrics();
    emit textChanged();
}

void ScrollFieldItem::setColors(ScrollFieldColors *colors)
{
    if (m_colors == colors) return;
    if (m_colors) disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, colors);
    message::observe(colors, this, "refresh()");
    refresh();
    emit colorsChanged();
}

void ScrollFieldItem::setSelected(bool selected)
{
    if (m_selected == selected) return;
    m_selected = selected;
    refresh();
    emit selectedChanged();
}

void ScrollFieldItem::setItemEnabled(bool enabled)
{
    if (m_itemEnabled == enabled) return;
    m_itemEnabled = enabled;
    refresh();
    emit itemEnabledChanged();
}

void ScrollFieldItem::refresh()
{
    if (!m_colors) return;
    const auto spec = message::object("scrollField.selectionMotion");
    const bool animate = isComponentComplete() && isVisible() && isEnabled() && m_itemEnabled;
    m_scale.move(m_selected ? 1. : 0., animate, spec);
    m_ink.move(m_selected ? m_colors->selectedContentColor() : m_colors->contentColor(), animate, spec);
    updateColor();
    updateMetrics();
}

void ScrollFieldItem::updateColor()
{
    if (!m_colors) return;
    const QColor color = isEnabled() && m_itemEnabled ? m_ink.currentValue().value<QColor>()
        : m_selected ? m_colors->disabledSelectedContentColor() : m_colors->disabledContentColor();
    if (color == m_color) return;
    m_color = color;
    update();
    emit colorChanged();
}

QFont ScrollFieldItem::numberFont(qreal emphasis)
{
    const auto *large = message::object("scrollField.selectedStyle");
    const auto *small = message::object("scrollField.unselectedStyle");
    const qreal f = qBound<qreal>(0, emphasis, 1);
    QFont font;
    font.setFamily(large->property("family").toString());
    font.setPixelSize(qRound((1 - f) * small->property("pixelSize").toReal() + f * large->property("pixelSize").toReal()));
    font.setWeight(QFont::Weight(qRound((1 - f) * small->property("weight").toReal() + f * message::metric("scrollField.selectedWeight"))));
    return font;
}

void ScrollFieldItem::updateMetrics()
{
    const QFont next = numberFont(m_emphasis);
    if (m_font != next) {
        m_font = next;
        emit fontChanged();
    }
    const QFontMetricsF metrics(m_font);
    setImplicitSize(qCeil(metrics.horizontalAdvance(m_text)), qCeil(metrics.height()));
    update();
}

void ScrollFieldItem::paint(QPainter *painter)
{
    painter->setFont(m_font);
    painter->setPen(m_color);
    painter->drawText(boundingRect(), Qt::AlignCenter, m_text);
}

} // namespace md3e
