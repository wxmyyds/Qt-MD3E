#include "TopAppBarDefaults.h"

namespace md3e {

TopAppBarDefaults::TopAppBarDefaults(QObject *parent) : QObject(parent)
{
    refresh();
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TopAppBarDefaults::refresh);
}

void TopAppBarDefaults::refresh()
{
    auto *spec = Appearance::instance()->appBar();
    const auto update = [this, spec](qreal &field, const char *key, auto changed) {
        const auto value = spec->property(key).toReal();
        if (field != value) {
            field = value;
            emit (this->*changed)();
        }
    };
    update(m_topAppBarExpandedHeight, "smallHeight", &TopAppBarDefaults::topAppBarExpandedHeightChanged);
    update(m_mediumAppBarCollapsedHeight, "smallHeight", &TopAppBarDefaults::mediumAppBarCollapsedHeightChanged);
    update(m_mediumFlexibleAppBarWithoutSubtitleExpandedHeight, "mediumHeight", &TopAppBarDefaults::mediumFlexibleAppBarWithoutSubtitleExpandedHeightChanged);
    update(m_mediumFlexibleAppBarWithSubtitleExpandedHeight, "mediumWithSubtitleHeight", &TopAppBarDefaults::mediumFlexibleAppBarWithSubtitleExpandedHeightChanged);
    update(m_largeAppBarCollapsedHeight, "smallHeight", &TopAppBarDefaults::largeAppBarCollapsedHeightChanged);
    update(m_largeFlexibleAppBarWithoutSubtitleExpandedHeight, "largeHeight", &TopAppBarDefaults::largeFlexibleAppBarWithoutSubtitleExpandedHeightChanged);
    update(m_largeFlexibleAppBarWithSubtitleExpandedHeight, "largeWithSubtitleHeight", &TopAppBarDefaults::largeFlexibleAppBarWithSubtitleExpandedHeightChanged);
}

TopAppBarColors *TopAppBarDefaults::topAppBarColors(const QVariantMap &overrides) const
{
    return style::make<TopAppBarColors>(overrides);
}

TopAppBarColors *TopAppBarDefaults::centerAlignedTopAppBarColors(const QVariantMap &overrides) const
{
    return style::make<TopAppBarColors>(overrides);
}

TopAppBarColors *TopAppBarDefaults::mediumTopAppBarColors(const QVariantMap &overrides) const
{
    return style::make<TopAppBarColors>(overrides);
}

TopAppBarColors *TopAppBarDefaults::largeTopAppBarColors(const QVariantMap &overrides) const
{
    return style::make<TopAppBarColors>(overrides);
}

} // namespace md3e
