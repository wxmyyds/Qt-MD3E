#include "SnackbarText.h"

#include <QPainter>

namespace md3e {

SnackbarText::SnackbarText(bool wrap, QQuickItem *parent) : QQuickPaintedItem(parent), m_wrap(wrap)
{
    QTextOption options;
    options.setWrapMode(wrap ? QTextOption::WrapAtWordBoundaryOrAnywhere : QTextOption::NoWrap);
    m_layout.setTextOption(options);
    m_layout.setCacheEnabled(true);
}

void SnackbarText::setText(const QString &text)
{
    if (text == m_text)
        return;
    m_text = text;
    auto plain = text;
    plain.replace(QStringLiteral("\r\n"), QStringLiteral("\n"));
    plain.replace(u'\n', QChar::LineSeparator);
    plain.replace(u'\r', QChar::LineSeparator);
    plain.replace(QChar::ParagraphSeparator, QChar::LineSeparator);
    m_layout.setText(plain);
    relayout();
    emit textChanged();
}

void SnackbarText::setColor(const QColor &color)
{
    if (color == m_color)
        return;
    m_color = color;
    update();
    emit colorChanged();
}

void SnackbarText::setTypography(const QFont &font, qreal lineHeight)
{
    if (m_layout.font() == font && m_lineHeight == lineHeight)
        return;
    const bool fontChanged = m_layout.font() != font;
    m_layout.setFont(font);
    m_lineHeight = lineHeight;
    relayout();
    if (fontChanged)
        emit this->fontChanged();
}

void SnackbarText::setMirrored(bool mirrored)
{
    if (m_mirrored == mirrored)
        return;
    m_mirrored = mirrored;
    relayout();
}

void SnackbarText::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickPaintedItem::geometryChange(geometry, previous);
    if (m_wrap && geometry.width() != previous.width())
        relayout();
}

void SnackbarText::relayout()
{
    const int previousCount = lineCount();
    qreal widest = 0;
    m_layout.beginLayout();
    for (;;) {
        auto line = m_layout.createLine();
        if (!line.isValid())
            break;
        if (m_wrap)
            line.setLineWidth(qMax<qreal>(0, width()));
        else
            line.setNumColumns(m_text.size());
        const qreal w = line.naturalTextWidth();
        widest = qMax(widest, w);
        const qreal x = m_wrap && m_mirrored ? width() - w : 0;
        line.setPosition({x, line.lineNumber() * m_lineHeight + (m_lineHeight - line.height()) / 2});
    }
    m_layout.endLayout();
    setImplicitSize(qCeil(widest), lineCount() * m_lineHeight);
    update();
    if (lineCount() != previousCount)
        emit lineCountChanged();
}

void SnackbarText::paint(QPainter *painter)
{
    painter->setPen(m_color);
    m_layout.draw(painter, {0, (height() - implicitHeight()) / 2});
}

} // namespace md3e
