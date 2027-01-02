#pragma once

#include "../Button/ButtonInput.h"
#include "../Button/ButtonSurface.h"
#include "../TooltipBox/MessageItems.h"
#include <QtQml/qqmlregistration.h>

namespace md3e::message {

class ActionInput final : public ButtonInput {
  public:
    explicit ActionInput(QQuickItem *parent) : ButtonInput(parent) {}
    using ButtonInput::setBackgroundInsets;
    using ButtonInput::setAccessibleRole;
};

// A focus scope preserves the full hit target, even for inset menu surfaces
// and navigation indicators. All gestures go through the shared button input.
class ActionItem : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool hovered READ hovered NOTIFY hoveredChanged FINAL)
    Q_PROPERTY(bool down READ down NOTIFY downChanged FINAL)
    Q_PROPERTY(bool visualFocus READ visualFocus NOTIFY visualFocusChanged FINAL)
    Q_PROPERTY(QQuickItem *_input READ input CONSTANT FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
  public:
    bool hovered() const { return m_input->hovered(); }
    bool down() const { return m_input->down(); }
    bool visualFocus() const { return m_input->visualFocus(); }
    QQuickItem *input() const { return m_input; }
    QObject *interactionSource() const { return m_input->interactionSource(); }
    void setInteractionSource(QObject *source) { m_input->setInteractionSource(source); }
    QString accessibleName() const { return m_name; }
  signals:
    void hoveredChanged();
    void downChanged();
    void visualFocusChanged();
    void interactionSourceChanged();
  protected:
    ActionItem(bool menu, QQuickItem *parent);
    void geometryChange(const QRectF &now, const QRectF &old) override;
    void componentComplete() override;
    virtual void arrange() = 0;
    virtual void activate() = 0;
    void describe(QAccessible::Role role, bool selected, const QString &label, const QString &description = {});
    ActionInput *const m_input;
    ButtonSurface *const m_surface;
    Direction *const m_direction;
    void classBegin() override;
    bool m_initialized = false;
  protected slots:
    void refresh();
  private slots:
    void accessiblePress();
  private:
    QObject *const m_focusTokens;
    const bool m_menu;
    bool m_busy = false;
    QString m_name;
};
} // namespace md3e::message
