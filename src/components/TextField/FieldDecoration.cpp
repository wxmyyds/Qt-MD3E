#include "FieldDecoration.h"

#include <QPainter>

namespace md3e {

bool FieldSlot::isText() const
{
    return item() && item()->inherits("QQuickText");
}

bool FieldSlot::interactive() const
{
    return item() && !isText() && (item()->activeFocusOnTab() || item()->acceptedMouseButtons().testFlag(Qt::LeftButton));
}

void FieldSlot::setProgress(qreal value)
{
    value = qBound<qreal>(0, value, 1);
    if (value == m_progress)
        return;
    m_progress = value;
    emit progressChanged();
}

void FieldSlot::applyStyle(const QFont &font)
{
    if (m_style != font) {
        m_style = font;
        emit styleChanged();
    }
    if (isText())
        applyFont(font);
}

void FieldSlot::applyColor(QColor color)
{
    setContentColor(color);
    if (item() && !interactive() && item()->metaObject()->indexOfProperty("color") >= 0
        && item()->property("color").value<QColor>() != color)
        item()->setProperty("color", color);
}

FieldDecoration::FieldDecoration(QQuickItem *parent) : QQuickPaintedItem(parent)
{
    setAntialiasing(true);
}

void FieldDecoration::setColor(QColor color)
{
    if (m_color != color) {
        m_color = color;
        emit colorChanged();
        update();
    }
}

void FieldDecoration::configure(const QSizeF &size, button::Corners corners, qreal stroke,
                                qreal progress, qreal start, qreal end)
{
    if (size == m_path.size && corners == m_path.corners && stroke == m_path.stroke
        && progress == m_path.progress && start == m_path.start && end == m_path.end)
        return;
    setSize(size);
    m_path.size = size;
    m_path.corners = corners;
    m_path.stroke = stroke;
    m_path.progress = progress;
    m_path.start = start;
    m_path.end = end;
    const qreal half = stroke / 2;
    m_path.path = button::outline(boundingRect().adjusted(half, half, -half, -half), corners, -half);
    emit pathChanged();
    update();
}

void FieldDecoration::paint(QPainter *painter)
{
    painter->setRenderHint(QPainter::Antialiasing);
    if (m_path.stroke == 0) {
        painter->fillPath(m_path.path, m_color);
        return;
    }
    if (m_path.stroke < 0)
        return;
    if (cutProgress() > 0.02 && cutEnd() > cutStart()) {
        const qreal gap = (cutEnd() - cutStart()) * cutProgress();
        const qreal start = (cutStart() + cutEnd() - gap) / 2;
        QPainterPath clip;
        clip.addRect(boundingRect());
        clip.addRect(start, 0, gap, m_path.stroke + 1);
        painter->setClipPath(clip, Qt::IntersectClip);
    }
    painter->strokePath(m_path.path, QPen(m_color, m_path.stroke, Qt::SolidLine, Qt::FlatCap, Qt::MiterJoin));
}

} // namespace md3e
