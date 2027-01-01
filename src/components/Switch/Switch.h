#pragma once

#include "../Button/ButtonReference.h"

#include "../Checkbox/InkControl.h"
#include "../Checkbox/InkDrawing.h"
#include "SwitchColors.h"

#include <QQmlComponent>
#include <optional>

namespace md3e {

class SwitchTrack;

class Switch : public InkControl {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool checked READ checked WRITE setChecked NOTIFY checkedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onCheckedChange READ onCheckedChange WRITE setOnCheckedChange NOTIFY onCheckedChangeChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *thumbContent READ thumbContent WRITE setThumbContent NOTIFY thumbContentChanged FINAL)
    Q_PROPERTY(SwitchColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)

  public:
    explicit Switch(QQuickItem *parent = nullptr);
    bool checked() const { return m_checked; }
    void setChecked(bool value);
    QJSValue onCheckedChange() const { return m_callback; }
    void setOnCheckedChange(const QJSValue &value);
    QQmlComponent *thumbContent() const { return m_content; }
    void setThumbContent(QQmlComponent *component);
    SwitchColors *colors() const { return m_colors; }
    void setColors(SwitchColors *value);

  signals:
    void checkedChanged();
    void onCheckedChangeChanged();
    void thumbContentChanged();
    void colorsChanged();

  private:
    void activate() override;
    bool handleMove(qreal from, qreal to) override;
    void endMove(bool activate) override;
    void updateVisuals() override;
    void updatePosition();
    void updateColors();
    void loadIcon();
    button::Reference<SwitchColors> m_colors;
    QPointer<QQmlComponent> m_content;
    QPointer<QQuickItem> m_icon;
    SwitchTrack *const m_track;
    InkRect *const m_outline;
    InkRect *const m_focus;
    QQuickItem *const m_handle;
    InkRect *const m_thumb;
    InkMotion m_slide, m_resize, m_fill, m_stroke, m_handleColor, m_iconColor;
    QJSValue m_callback;
    bool m_checked = false;
    std::optional<qreal> m_drag;
    std::optional<bool> m_request;
};

} // namespace md3e
