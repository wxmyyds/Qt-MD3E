#include "ButtonGroupOverflowIndicator.h"

#include "../Button/ButtonStyle.h"
#include "MaterialSymbol.h"

namespace md3e {

ButtonGroupOverflowIndicator::ButtonGroupOverflowIndicator(QQuickItem *parent)
    : ButtonInput(parent), m_content(new IconButtonContent(this, nullptr, IconButtonContent::Variant::Filled))
{
    setObjectName(QStringLiteral("buttonGroupOverflow"));
    setAccessibleName(tr("更多操作"));
    connect(m_content, &IconButtonContent::shapeChanged, this, &ButtonGroupOverflowIndicator::shapeChanged);
    connect(m_content, &IconButtonContent::shapesChanged, this, &ButtonGroupOverflowIndicator::shapesChanged);
    connect(m_content, &IconButtonContent::colorsChanged, this, &ButtonGroupOverflowIndicator::colorsChanged);
    connect(m_content, &IconButtonContent::borderChanged, this, &ButtonGroupOverflowIndicator::borderChanged);
    connect(m_content, &IconButtonContent::containerSizeChanged, this, &ButtonGroupOverflowIndicator::containerSizeChanged);
    connect(m_content, &IconButtonContent::minimumChanged, this, [this](const QSizeF &size) {
        setImplicitSize(size.width(), size.height());
        setLayoutMinimum(size);
    });
    m_content->initialize();
    auto *symbol = new MaterialSymbol;
    symbol->setParent(this);
    symbol->setText(QStringLiteral("more_vert"));
    auto children = content();
    children.append(&children, symbol);
    connect(this, &ButtonInput::clicked, this, [this] {
        if (m_onClick.isCallable())
            button::invoke(this, m_onClick);
        else if (m_state)
            m_state->setIsExpanded(!m_state->isExpanded());
    });
}

void ButtonGroupOverflowIndicator::setMenuState(ButtonGroupMenuState *state)
{
    if (m_state == state)
        return;
    disconnect(m_stateDestroyed);
    m_state.set(this, state);
    if (state)
        m_stateDestroyed = connect(state, &QObject::destroyed, this, &ButtonGroupOverflowIndicator::menuStateChanged);
    emit menuStateChanged();
}

void ButtonGroupOverflowIndicator::setOnClick(const QJSValue &value)
{
    if (m_onClick.strictlyEquals(value))
        return;
    m_onClick = value;
    emit onClickChanged();
}

} // namespace md3e
