#include "BadgeDefaults.h"

#include <QJSEngine>
#include <QQmlEngine>
#include "Appearance.h"

namespace md3e {

BadgeDefaults::BadgeDefaults(QObject *parent) : QObject(parent)
{
    refresh();
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &BadgeDefaults::refresh);
}

void BadgeDefaults::refresh()
{
    const QColor container = Appearance::token("badge.containerColor").value<QColor>();
    if (m_containerColor != container) {
        m_containerColor = container;
        emit containerColorChanged();
    }
    const qreal dotSize = Appearance::token("badge.dotSize").toReal();
    if (!qFuzzyCompare(m_size + 1, dotSize + 1)) {
        m_size = dotSize;
        emit sizeChanged();
    }
    const qreal height = Appearance::token("badge.height").toReal();
    if (!qFuzzyCompare(m_largeSize + 1, height + 1)) {
        m_largeSize = height;
        emit largeSizeChanged();
    }
}

} // namespace md3e
