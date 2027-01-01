#pragma once

#include "../Button/ButtonReference.h"

#include "../Checkbox/InkControl.h"
#include "../Checkbox/InkDrawing.h"
#include "RadioButtonColors.h"

namespace md3e {

class RadioButton : public InkControl {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool selected READ selected WRITE setSelected NOTIFY selectedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(RadioButtonColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)

  public:
    explicit RadioButton(QQuickItem *parent = nullptr);
    bool selected() const { return m_selected; }
    void setSelected(bool value);
    QJSValue onClick() const { return m_callback; }
    void setOnClick(const QJSValue &value);
    RadioButtonColors *colors() const { return m_colors; }
    void setColors(RadioButtonColors *value);

  signals:
    void selectedChanged();
    void onClickChanged();
    void colorsChanged();

  private:
    void activate() override;
    bool handleKey(QKeyEvent *event) override;
    void updateVisuals() override;
    void updateGroup();
    void updateInk();
    void setDotSize(qreal diameter);
    QList<RadioButton *> options() const;
    button::Reference<RadioButtonColors> m_colors;
    QMetaObject::Connection m_siblings;
    InkRect *const m_focus;
    InkRect *const m_ring;
    InkRect *const m_dot;
    InkMotion m_color, m_diameter;
    QJSValue m_callback;
    bool m_selected = false;
    bool m_wasPressed = false;
};

} // namespace md3e
