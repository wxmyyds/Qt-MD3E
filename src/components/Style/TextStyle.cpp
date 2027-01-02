#include "TextStyle.h"

#include <QVariant>

namespace md3e::style {

void TextStyle::apply(QObject *item, const QFont &tokens)
{
    if (!item)
        return;
    const auto current = item->property("font").value<QFont>();
    if (m_target != item) {
        m_target = item;
        m_overrides = current.resolveMask();
    } else {
        // A binding or an imperative write may have changed just one field
        // since the last theme/size update. Do not freeze the other fields.
        if (current.families() != m_previous.families())
            m_overrides |= QFont::FamiliesResolved | QFont::FamilyResolved;
        if (current.pixelSize() != m_previous.pixelSize() || current.pointSizeF() != m_previous.pointSizeF())
            m_overrides |= QFont::SizeResolved;
        if (current.weight() != m_previous.weight())
            m_overrides |= QFont::WeightResolved;
        if (current.letterSpacing() != m_previous.letterSpacing() || current.letterSpacingType() != m_previous.letterSpacingType())
            m_overrides |= QFont::LetterSpacingResolved;
        m_overrides &= current.resolveMask();
    }
    auto overrides = current;
    overrides.setResolveMask(m_overrides | (current.resolveMask() & ~tokens.resolveMask()));
    auto next = overrides.resolve(tokens);
    next.setResolveMask(overrides.resolveMask() | tokens.resolveMask());
    m_previous = next;
    if (current != next)
        item->setProperty("font", next);
}

} // namespace md3e::style
