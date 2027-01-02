#include "FloatingActionButtonDefaults.h"

namespace md3e {
namespace {

// A factory value is independent of the singleton and the other buttons. Only
// fields not overridden by the caller continue to track their source tokens.
class TokenElevation final : public FloatingActionButtonElevation {
  public:
    TokenElevation(bool lowered, const QVariantMap &overrides)
    {
        bind("defaultElevation", lowered ? "loweredElevation" : "restingElevation", overrides,
             &TokenElevation::setDefaultElevation, &TokenElevation::defaultElevationChanged);
        bind("pressedElevation", lowered ? "loweredElevation" : "pressedElevation", overrides,
             &TokenElevation::setPressedElevation, &TokenElevation::pressedElevationChanged);
        bind("focusedElevation", lowered ? "loweredElevation" : "focusedElevation", overrides,
             &TokenElevation::setFocusedElevation, &TokenElevation::focusedElevationChanged);
        bind("hoveredElevation", lowered ? "loweredHoveredElevation" : "hoveredElevation", overrides,
             &TokenElevation::setHoveredElevation, &TokenElevation::hoveredElevationChanged);
        style::apply(this, overrides);
    }

  private:
    using Setter = void (FloatingActionButtonElevation::*)(qreal);
    using Signal = void (FloatingActionButtonElevation::*)();

    void bind(const char *field, const char *token, const QVariantMap &overrides, Setter set, Signal changed)
    {
        if (overrides.contains(QString::fromLatin1(field)))
            return;
        auto *tokens = Appearance::instance()->fab();
        (this->*set)(tokens->property(token).toReal());
        const auto follow = connect(Appearance::instance(), &Appearance::tokensChanged, this, [this, tokens, set, token] {
            m_updating = set;
            (this->*set)(tokens->property(token).toReal());
            m_updating = nullptr;
        });
        connect(this, changed, this, [this, set, follow] {
            if (m_updating != set)
                disconnect(follow);
        });
    }
    Setter m_updating = nullptr;
};

} // namespace

FloatingActionButtonDefaults *FloatingActionButtonDefaults::instance()
{
    static FloatingActionButtonDefaults defaults;
    return &defaults;
}

QColor FloatingActionButtonDefaults::contentColorFor(const QColor &background) const
{
    return Appearance::instance()->contentColorFor(background);
}

FloatingActionButtonElevation *FloatingActionButtonDefaults::elevation(const QVariantMap &overrides) const
{
    return new TokenElevation(false, overrides);
}

FloatingActionButtonElevation *FloatingActionButtonDefaults::loweredElevation(const QVariantMap &overrides) const
{
    return new TokenElevation(true, overrides);
}

FloatingActionButtonElevation *FloatingActionButtonDefaults::bottomAppBarFabElevation(const QVariantMap &overrides) const
{
    auto *value = new FloatingActionButtonElevation;
    value->setDefaultElevation(0);
    value->setPressedElevation(0);
    value->setFocusedElevation(0);
    value->setHoveredElevation(0);
    style::apply(value, overrides);
    return value;
}

} // namespace md3e
