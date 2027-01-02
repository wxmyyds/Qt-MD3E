#include "IconToggleButtonBase.h"

namespace md3e {

IconToggleButtonBase::IconToggleButtonBase(Variant variant, QQuickItem *parent)
    : ButtonToggle(QStringLiteral("iconToggleButtonInput"), parent), m_content(new IconButtonContent(input(), this, variant))
{
    connect(m_content, &IconButtonContent::toolbarChanged, this, &IconToggleButtonBase::toolbarChanged);
    connect(m_content, &IconButtonContent::shapeChanged, this, &IconToggleButtonBase::shapeChanged);
    connect(m_content, &IconButtonContent::shapesChanged, this, &IconToggleButtonBase::shapesChanged);
    connect(m_content, &IconButtonContent::colorsChanged, this, &IconToggleButtonBase::colorsChanged);
    connect(m_content, &IconButtonContent::borderChanged, this, &IconToggleButtonBase::borderChanged);
    connect(m_content, &IconButtonContent::containerSizeChanged, this, &IconToggleButtonBase::containerSizeChanged);
    connect(m_content, &IconButtonContent::iconSizeChanged, this, &IconToggleButtonBase::defaultIconSizeChanged);
    connect(m_content, &IconButtonContent::contentColorChanged, this, &IconToggleButtonBase::resolvedContentColorChanged);
    connect(m_content, &IconButtonContent::containerColorChanged, this, &IconToggleButtonBase::resolvedContainerColorChanged);
    connect(m_content, &IconButtonContent::targetShapeChanged, this, &IconToggleButtonBase::targetShapeChanged);
    connect(m_content, &IconButtonContent::styledItemsChanged, this, &IconToggleButtonBase::styledItemsChanged);
    connect(m_content, &IconButtonContent::minimumChanged, this, [this](const QSizeF &minimum) {
        setImplicitSize(minimum.width(), minimum.height());
        updateMinimum();
    });
    m_content->initialize();
}

IconToggleButtonBase::~IconToggleButtonBase()
{
    // A held Space key is canceled on focus loss. The content must not
    // resolve the released shape against a partially destroyed owner.
    disconnect(input(), nullptr, m_content, nullptr);
    disconnect(this, nullptr, m_content, nullptr);
    disconnect(m_content, nullptr, this, nullptr);
}

void IconToggleButtonBase::classBegin()
{
    ButtonToggle::classBegin();
    m_content->setReady(false);
}

void IconToggleButtonBase::componentComplete()
{
    m_content->setReady(true);
    ButtonToggle::componentComplete();
}

} // namespace md3e
