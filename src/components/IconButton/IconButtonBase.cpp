#include "IconButtonBase.h"

#include "../Button/ButtonStyle.h"

namespace md3e {

IconButtonBase::IconButtonBase(Variant variant, QQuickItem *parent)
    : ButtonInput(parent), m_content(new IconButtonContent(this, nullptr, variant))
{
    connect(this, &ButtonInput::clicked, this, [this] { button::invoke(this, m_callback); });
    connect(m_content, &IconButtonContent::shapeChanged, this, &IconButtonBase::shapeChanged);
    connect(m_content, &IconButtonContent::shapesChanged, this, &IconButtonBase::shapesChanged);
    connect(m_content, &IconButtonContent::colorsChanged, this, &IconButtonBase::colorsChanged);
    connect(m_content, &IconButtonContent::borderChanged, this, &IconButtonBase::borderChanged);
    connect(m_content, &IconButtonContent::containerSizeChanged, this, &IconButtonBase::containerSizeChanged);
    connect(m_content, &IconButtonContent::iconSizeChanged, this, &IconButtonBase::defaultIconSizeChanged);
    connect(m_content, &IconButtonContent::contentColorChanged, this, &IconButtonBase::resolvedContentColorChanged);
    connect(m_content, &IconButtonContent::containerColorChanged, this, &IconButtonBase::resolvedContainerColorChanged);
    connect(m_content, &IconButtonContent::targetShapeChanged, this, &IconButtonBase::targetShapeChanged);
    connect(m_content, &IconButtonContent::styledItemsChanged, this, &IconButtonBase::styledItemsChanged);
    connect(m_content, &IconButtonContent::minimumChanged, this, [this](const QSizeF &minimum) {
        setImplicitSize(minimum.width(), minimum.height());
        setLayoutMinimum(minimum);
    });
    m_content->initialize();
}

IconButtonBase::~IconButtonBase()
{
    disconnect(this, nullptr, m_content, nullptr);
    disconnect(m_content, nullptr, this, nullptr);
}

void IconButtonBase::classBegin()
{
    ButtonInput::classBegin();
    m_content->setReady(false);
}

void IconButtonBase::componentComplete()
{
    m_content->setReady(true);
    ButtonInput::componentComplete();
}

void IconButtonBase::setOnClick(const QJSValue &callback)
{
    if (m_callback.strictlyEquals(callback))
        return;
    m_callback = callback;
    emit onClickChanged();
}

} // namespace md3e
