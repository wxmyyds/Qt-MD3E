#pragma once

#include "../Button/ButtonInput.h"
#include "../ButtonGroupMenuState/ButtonGroupMenuState.h"
#include "../IconButton/IconButtonContent.h"
#include "../IconButtonColors/IconButtonColors.h"
#include "../IconButtonShapes/IconButtonShapes.h"

namespace md3e {

// Uses the filled icon button surface directly: its action is supplied by
// menuState, not a second required onClick property at the QML call site.
class ButtonGroupOverflowIndicator : public ButtonInput {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(ButtonGroupMenuState *menuState READ menuState WRITE setMenuState NOTIFY menuStateChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged FINAL)
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(IconButtonShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged FINAL)
    Q_PROPERTY(IconButtonColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(QVariant border READ border WRITE setBorder NOTIFY borderChanged FINAL)
    Q_PROPERTY(QSizeF containerSize READ containerSize WRITE setContainerSize NOTIFY containerSizeChanged FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT FINAL)

  public:
    explicit ButtonGroupOverflowIndicator(QQuickItem *parent = nullptr);
    ButtonGroupMenuState *menuState() const { return m_state; }
    void setMenuState(ButtonGroupMenuState *state);
    QJSValue onClick() const { return m_onClick; }
    void setOnClick(const QJSValue &value);
    QVariant shape() const { return m_content->shape(); }
    void setShape(const QVariant &value) { m_content->setShape(value); }
    IconButtonShapes *shapes() const { return qobject_cast<IconButtonShapes *>(m_content->shapes()); }
    void setShapes(IconButtonShapes *value) { m_content->setShapes(value); }
    IconButtonColors *colors() const { return qobject_cast<IconButtonColors *>(m_content->colors()); }
    void setColors(IconButtonColors *value) { m_content->setColors(value); }
    QVariant border() const { return m_content->border(); }
    void setBorder(const QVariant &value) { m_content->setBorder(value); }
    QSizeF containerSize() const { return m_content->containerSize(); }
    void setContainerSize(const QSizeF &size) { m_content->setContainerSize(size); }
    QQmlListProperty<QObject> content() { return m_content->content(); }
    QQuickItem *contentItem() const { return m_content; }

  signals:
    void menuStateChanged();
    void onClickChanged();
    void shapeChanged();
    void shapesChanged();
    void colorsChanged();
    void borderChanged();
    void containerSizeChanged();

  private:
    IconButtonContent *const m_content;
    button::Reference<ButtonGroupMenuState> m_state;
    QMetaObject::Connection m_stateDestroyed;
    QJSValue m_onClick;
};

} // namespace md3e
