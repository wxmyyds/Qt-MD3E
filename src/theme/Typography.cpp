#include "Typography.h"
#include "Fonts.h"

#include <QJSEngine>

namespace md3e {

TypeStyle::TypeStyle(int size, int height, QFont::Weight weight, qreal spacing, QObject *parent)
    : QObject(parent), m_size(size), m_height(height), m_weight(weight), m_spacing(spacing)
{
    connect(Fonts::instance(), &Fonts::uiChanged, this, &TypeStyle::familyChanged);
}

QString TypeStyle::family() const { return Fonts::instance()->ui(); }

QFont TypeStyle::font() const
{
    QFont result;
    result.setFamily(family());
    result.setPixelSize(m_size);
    result.setWeight(m_weight);
    result.setLetterSpacing(QFont::AbsoluteSpacing, m_spacing);
    return result;
}

Typography *Typography::instance()
{
    static Typography typography;
    return &typography;
}

Typography *Typography::create(QQmlEngine *, QJSEngine *)
{
    QJSEngine::setObjectOwnership(instance(), QJSEngine::CppOwnership);
    return instance();
}

} // namespace md3e
