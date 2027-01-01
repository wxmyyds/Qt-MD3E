#pragma once

#include "../Button/ButtonInput.h"
#include "../Style/StyleValues.h"
#include <QQmlComponent>
#include <QVariantAnimation>

namespace md3e {

class ComponentSlot;
class InkRect;
class TabStrip;

class TabButton : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool selected READ selected WRITE setSelected NOTIFY selectedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QColor selectedContentColor READ selectedContentColor WRITE setSelectedContentColor NOTIFY selectedContentColorChanged FINAL)
    Q_PROPERTY(QColor unselectedContentColor READ unselectedContentColor WRITE setUnselectedContentColor NOTIFY unselectedContentColorChanged FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
  public:
    ~TabButton() override;
    bool selected() const { return m_selected; }
    void setSelected(bool value);
    QJSValue onClick() const { return m_click; }
    void setOnClick(QJSValue value);
    QColor selectedContentColor() const { return m_selectedColor.get(); }
    void setSelectedContentColor(QColor value);
    QColor unselectedContentColor() const { return m_unselectedColor.get(); }
    void setUnselectedContentColor(QColor value);
    QObject *interactionSource() const;
    void setInteractionSource(QObject *value);
    QQmlComponent *text() const { return m_text; }
    QQmlComponent *icon() const { return m_icon; }
    void setText(QQmlComponent *value);
    void setIcon(QQmlComponent *value);
    qreal measure(qreal width) const;
    bool keyboardFocus() const;
    void focusTab(Qt::FocusReason reason);
    void setStrip(TabStrip *strip);
  signals:
    void selectedChanged();
    void onClickChanged();
    void selectedContentColorChanged();
    void unselectedContentColorChanged();
    void interactionSourceChanged();
    void textChanged();
    void iconChanged();
    void contentChanged();
  protected:
    explicit TabButton(bool leading, QQuickItem *parent);
    QQmlComponent *content() const { return m_custom; }
    void setContent(QQmlComponent *value);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &now, const QRectF &old) override;
    void keyPressEvent(QKeyEvent *event) override;
  private slots:
    void refresh();
    void describe();
  private:
    void applyInk();
    class Input;
    Input *const m_input;
    QQuickItem *const m_view;
    ComponentSlot *const m_label, *const m_symbol, *const m_body;
    InkRect *const m_focus;
    QPointer<TabStrip> m_strip;
    button::Reference<QQmlComponent> m_text, m_icon, m_custom;
    QJSValue m_click;
    style::Value<QColor> m_selectedColor, m_unselectedColor;
    QColor m_color, m_target;
    QVariantAnimation m_motion;
    qreal m_natural = 0;
    const bool m_leading;
    bool m_selected = false, m_ready = false, m_busy = false;
};

} // namespace md3e
