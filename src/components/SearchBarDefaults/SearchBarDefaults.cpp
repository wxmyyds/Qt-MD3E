#include "SearchBarDefaults.h"

namespace md3e {

SearchBarDefaults::SearchBarDefaults(QObject *parent) : QObject(parent)
{
    const auto refresh = [this] {
        const qreal height = Appearance::token("search.barHeight").toReal();
        const qreal docked = Appearance::token("search.dockedShape").toReal();
        if (height != m_height) {
            m_height = height;
            emit inputFieldHeightChanged();
            emit inputFieldShapeChanged();
        }
        if (docked != m_docked) {
            m_docked = docked;
            emit dockedShapeChanged();
        }
    };
    connect(Appearance::instance(), &Appearance::tokensChanged, this, refresh);
    refresh();
}

SearchBarColors *SearchBarDefaults::colors(const QVariantMap &overrides)
{
    return style::make<SearchBarColors>(overrides);
}

SearchBarColors *SearchBarDefaults::containedColors(const QVariantMap &overrides)
{
    auto *palette = new SearchBarColors(SearchBarColors::Variant::Contained);
    style::apply(palette, overrides);
    return palette;
}

SearchTopAppBarColors *SearchBarDefaults::searchTopAppBarColors(const QVariantMap &overrides)
{
    return style::make<SearchTopAppBarColors>(overrides);
}

TextFieldColors *SearchBarDefaults::inputFieldColors(const QVariantMap &overrides)
{
    auto *palette = new TextFieldColors;
    palette->set_outlined(false);
    palette->setFocusedContainerColor(Qt::transparent);
    palette->setUnfocusedContainerColor(Qt::transparent);
    palette->setDisabledContainerColor(Qt::transparent);
    palette->setErrorContainerColor(Qt::transparent);
    palette->setFocusedIndicatorColor(Qt::transparent);
    palette->setUnfocusedIndicatorColor(Qt::transparent);
    palette->setDisabledIndicatorColor(Qt::transparent);
    palette->setErrorIndicatorColor(Qt::transparent);
    style::apply(palette, overrides);
    return palette;
}

} // namespace md3e
