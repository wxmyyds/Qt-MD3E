#include "DividerDefaults.h"

#include <QJSEngine>
#include <QQmlEngine>
#include "Appearance.h"

namespace md3e {

DividerDefaults::DividerDefaults(QObject *parent) : QObject(parent)
{
    refresh();
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &DividerDefaults::refresh);
}

void DividerDefaults::refresh()
{
    const qreal thickness = Appearance::token("divider.thickness").toReal();
    if (!qFuzzyCompare(m_thickness + 1, thickness + 1)) {
        m_thickness = thickness;
        emit thicknessChanged();
    }
    const QColor color = Appearance::token("divider.color").value<QColor>();
    if (m_color != color) {
        m_color = color;
        emit colorChanged();
    }
}

} // namespace md3e
