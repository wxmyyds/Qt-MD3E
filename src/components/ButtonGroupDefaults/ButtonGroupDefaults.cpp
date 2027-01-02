#include "ButtonGroupDefaults.h"

#include "../ButtonDefaults/ButtonDefaults.h"
#include "../ToggleButtonSize/ToggleButtonSize.h"

namespace md3e {
namespace {

enum class Position { Leading, Middle, Trailing };

QVariantMap groupSize(qreal height)
{
    const auto key = ButtonDefaults::instance()->_keyForHeight(height < 0 ? ToggleButtonSize::instance()->small() : height);
    return Appearance::token("buttonGroup.sizes").toMap().value(key).toMap();
}

QVariant connectedShape(Position position, const QVariant &inner)
{
    if (position == Position::Middle)
        return inner;
    const auto full = Appearance::token("shapes.full");
    const auto start = position == Position::Leading ? full : inner;
    const auto end = position == Position::Leading ? inner : full;
    return QVariantMap{{QStringLiteral("topStart"), start}, {QStringLiteral("topEnd"), end},
                       {QStringLiteral("bottomEnd"), end}, {QStringLiteral("bottomStart"), start}};
}

// The defaults of a connected button differ from those of a standalone toggle.
// Each factory result follows its own size, leaving overridden fields alone.
class ConnectedShapes final : public ToggleButtonShapes {
  public:
    ConnectedShapes(Position position, const QVariantMap &overrides) : m_position(position)
    {
        const auto height = overrides.value(QStringLiteral("buttonSize"));
        if (!height.isNull())
            m_height = height.toReal();
        const auto shape = overrides.value(QStringLiteral("shape"));
        const auto pressed = overrides.value(QStringLiteral("pressedShape"));
        const auto checked = overrides.value(QStringLiteral("checkedShape"));
        if ((m_shape = !shape.isNull()))
            setShape(shape);
        if ((m_pressed = !pressed.isNull()))
            setPressedShape(pressed);
        if ((m_checked = !checked.isNull()))
            setCheckedShape(checked);
        connect(this, &ToggleButtonShapes::shapeChanged, this, [this] { if (!m_refreshing) m_shape = true; });
        connect(this, &ToggleButtonShapes::pressedShapeChanged, this, [this] { if (!m_refreshing) m_pressed = true; });
        connect(this, &ToggleButtonShapes::checkedShapeChanged, this, [this] { if (!m_refreshing) m_checked = true; });
        connect(Appearance::instance(), &Appearance::tokensChanged, this, &ConnectedShapes::refresh);
        refresh();
    }

  private:
    void refresh()
    {
        const auto size = groupSize(m_height);
        m_refreshing = true;
        if (!m_shape)
            setShape(connectedShape(m_position, size.value(QStringLiteral("inner"))));
        if (!m_pressed)
            setPressedShape(connectedShape(m_position, size.value(QStringLiteral("pressed"))));
        if (!m_checked)
            setCheckedShape(Appearance::token("shapes.full"));
        m_refreshing = false;
    }

    const Position m_position;
    qreal m_height = -1;
    bool m_shape = false;
    bool m_pressed = false;
    bool m_checked = false;
    bool m_refreshing = false;
};

} // namespace

QVariant ButtonGroupDefaults::connectedLeadingButtonPressShape() const
{
    return connectedShape(Position::Leading, connectedMiddleButtonPressShape());
}

QVariant ButtonGroupDefaults::connectedMiddleButtonPressShape() const
{
    return Appearance::token("buttonGroup.sizes.small.pressed");
}

QVariant ButtonGroupDefaults::connectedTrailingButtonPressShape() const
{
    return connectedShape(Position::Trailing, connectedMiddleButtonPressShape());
}

ToggleButtonShapes *ButtonGroupDefaults::connectedLeadingButtonShapes(const QVariantMap &overrides) const
{
    return new ConnectedShapes(Position::Leading, overrides);
}

ToggleButtonShapes *ButtonGroupDefaults::connectedMiddleButtonShapes(const QVariantMap &overrides) const
{
    return new ConnectedShapes(Position::Middle, overrides);
}

ToggleButtonShapes *ButtonGroupDefaults::connectedTrailingButtonShapes(const QVariantMap &overrides) const
{
    return new ConnectedShapes(Position::Trailing, overrides);
}

qreal ButtonGroupDefaults::spacingFor(qreal buttonSize) const
{
    return groupSize(buttonSize).value(QStringLiteral("spacing")).toReal();
}

} // namespace md3e
