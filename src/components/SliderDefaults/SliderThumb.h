#pragma once

#include "SliderParts.h"
#include <QVariantAnimation>
#include <optional>

namespace md3e {

class BarSurface;
class SliderFocusRing;

class SliderThumb : public SliderPart {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool vertical READ vertical WRITE setVertical NOTIFY verticalChanged FINAL)
    Q_PROPERTY(bool pressed READ pressed WRITE setPressed NOTIFY pressedChanged FINAL)
    Q_PROPERTY(bool hovered READ hovered WRITE setHovered NOTIFY hoveredChanged FINAL)
    Q_PROPERTY(bool focused READ focused WRITE setFocused NOTIFY focusedChanged FINAL)
    Q_PROPERTY(bool visualFocus READ visualFocus WRITE setVisualFocus NOTIFY visualFocusChanged FINAL)
    Q_PROPERTY(qreal thumbWidth READ thumbWidth WRITE setThumbWidth RESET resetThumbWidth NOTIFY thumbWidthChanged FINAL)
    Q_PROPERTY(qreal thumbHeight READ thumbHeight WRITE setThumbHeight RESET resetThumbHeight NOTIFY thumbHeightChanged FINAL)

  public:
    explicit SliderThumb(QQuickItem *parent = nullptr);
    bool vertical() const { return m_vertical; }
    void setVertical(bool value);
    bool pressed() const { return m_pressed; }
    void setPressed(bool value);
    bool hovered() const { return m_hovered; }
    void setHovered(bool value);
    bool focused() const { return m_focused; }
    void setFocused(bool value);
    bool visualFocus() const { return m_visualFocus; }
    void setVisualFocus(bool value);
    qreal thumbWidth() const { return implicitWidth(); }
    void setThumbWidth(qreal value);
    void resetThumbWidth();
    qreal thumbHeight() const { return implicitHeight(); }
    void setThumbHeight(qreal value);
    void resetThumbHeight();

  signals:
    void verticalChanged();
    void pressedChanged();
    void hoveredChanged();
    void focusedChanged();
    void visualFocusChanged();
    void thumbWidthChanged();
    void thumbHeightChanged();

  protected:
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private:
    void refresh();
    void layout();
    BarSurface *const m_handle;
    SliderFocusRing *const m_ring;
    QVariantAnimation m_animation;
    std::optional<qreal> m_width, m_height;
    qreal m_span = 0, m_target = 0;
    bool m_vertical = false, m_pressed = false, m_hovered = false, m_focused = false, m_visualFocus = false;
};

} // namespace md3e
