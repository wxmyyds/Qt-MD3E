#include "MaterialSymbol.h"

#include <QQuickWindow>
#include <QSGTextNode>
#include <QTextLayout>
#include <cmath>
#include <limits>

namespace md3e {

MaterialSymbol::MaterialSymbol(QQuickItem *parent) : QQuickItem(parent)
{
    setFlag(ItemHasContents);
    setImplicitSize(m_pixels, m_pixels);
    updateFont();
}

int MaterialSymbol::opticalSize() const
{
    return m_pixels <= 20 ? 20 : m_pixels <= 28 ? 24 : m_pixels <= 44 ? 40 : 48;
}

void MaterialSymbol::setText(const QString &text)
{
    if (m_text == text)
        return;
    m_text = text;
    emit textChanged();
    update();
}

void MaterialSymbol::setColor(const QColor &color)
{
    if (m_color == color)
        return;
    m_color = color;
    emit colorChanged();
    update();
}

void MaterialSymbol::setFont(const QFont &font)
{
    m_explicitFont = true;
    if (font == m_font)
        return;
    m_font = font;
    emit fontChanged();
    update();
}

void MaterialSymbol::setFontFamily(const QString &family)
{
    if (m_family == family)
        return;
    m_family = family;
    updateFont();
    emit fontFamilyChanged();
}

void MaterialSymbol::setIconSize(qreal size)
{
    if (m_size == size || !std::isfinite(size) || size > std::numeric_limits<int>::max())
        return;
    m_size = size;
    const int pixels = size <= 1 ? 1 : qRound(size);
    if (m_pixels != pixels) {
        const int previous = opticalSize();
        m_pixels = pixels;
        setImplicitSize(pixels, pixels);
        updateFont();
        emit renderedIconSizeChanged();
        if (previous != opticalSize())
            emit opticalSizeChanged();
    }
    emit iconSizeChanged();
}

void MaterialSymbol::setFill(qreal fill)
{
    if (m_fill == fill || !std::isfinite(fill) || std::abs(fill) > std::numeric_limits<float>::max())
        return;
    m_fill = fill;
    // Preserve decimal rounding of the actual binary value at half steps.
    const qreal rounded = std::round(static_cast<long double>(fill) * 10) / 10;
    if (m_rounded != rounded) {
        m_rounded = rounded;
        updateFont();
        emit roundedFillChanged();
    }
    emit fillChanged();
}

void MaterialSymbol::updateFont()
{
    if (m_explicitFont)
        return;
    // Commit all axes and the weight together; no intermediate font engines.
    QFont next;
    next.setFamily(m_family);
    next.setPixelSize(m_pixels);
    const qreal weight = QFont::Normal + (QFont::DemiBold - QFont::Normal) * m_rounded;
    next.setWeight(static_cast<QFont::Weight>(qRound(qBound<qreal>(1, weight, 1000))));
    next.setVariableAxis("FILL", float(m_rounded));
    next.setVariableAxis("opsz", float(opticalSize()));
    if (m_font == next)
        return;
    m_font = next;
    emit fontChanged();
    update();
}

void MaterialSymbol::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickItem::geometryChange(geometry, previous);
    if (geometry.size() != previous.size())
        update();
}

QSGNode *MaterialSymbol::updatePaintNode(QSGNode *node, UpdatePaintNodeData *)
{
    if (m_text.isEmpty() || !m_color.alpha()) {
        delete node;
        return nullptr;
    }
    auto *glyph = static_cast<QSGTextNode *>(node);
    if (!glyph)
        glyph = window()->createTextNode();
    else
        glyph->clear();
    glyph->setRenderType(QSGTextNode::NativeRendering);
    glyph->setColor(m_color);
    QTextLayout layout(m_text, m_font);
    layout.beginLayout();
    auto line = layout.createLine();
    if (line.isValid())
        line.setNumColumns(m_text.size());
    layout.endLayout();
    if (line.isValid()) {
        const QPointF origin(qRound((width() - line.naturalTextWidth()) / 2),
                             qRound((height() - line.height()) / 2));
        glyph->addTextLayout(origin, &layout);
    }
    return glyph;
}

} // namespace md3e
