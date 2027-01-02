#pragma once

#include "../Button/ButtonReference.h"

#include "InkControl.h"
#include "InkDrawing.h"
#include "CheckboxColors.h"
#include "../ToggleableState/ToggleableState.h"

namespace md3e {

class CheckboxMark;

class CheckboxBase : public InkControl {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(CheckboxColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(qreal checkmarkStrokeWidth READ checkmarkStrokeWidth WRITE setCheckmarkStrokeWidth NOTIFY checkmarkStrokeWidthChanged FINAL)
    Q_PROPERTY(qreal outlineStrokeWidth READ outlineStrokeWidth WRITE setOutlineStrokeWidth NOTIFY outlineStrokeWidthChanged FINAL)
    Q_PROPERTY(int _toggleState READ toggleState NOTIFY toggleStateChanged FINAL)
    Q_PROPERTY(bool _selected READ selected NOTIFY toggleStateChanged FINAL)
    Q_PROPERTY(bool _indeterminate READ indeterminate NOTIFY toggleStateChanged FINAL)

  public:
    CheckboxColors *colors() const { return m_colors; }
    void setColors(CheckboxColors *value);
    qreal checkmarkStrokeWidth() const { return m_markWidth; }
    void setCheckmarkStrokeWidth(qreal width);
    qreal outlineStrokeWidth() const { return m_outlineWidth; }
    void setOutlineStrokeWidth(qreal width);
    int toggleState() const { return m_state; }
    bool selected() const { return m_state == ToggleableState::On || indeterminate(); }
    bool indeterminate() const { return m_state == ToggleableState::Indeterminate; }

  signals:
    void colorsChanged();
    void checkmarkStrokeWidthChanged();
    void outlineStrokeWidthChanged();
    void toggleStateChanged();

  protected:
    explicit CheckboxBase(QQuickItem *parent);
    void setToggleState(int state);
    void updateVisuals() override;

  private:
    button::Reference<CheckboxColors> m_colors;
    InkRect *const m_focus;
    InkRect *const m_box;
    CheckboxMark *const m_mark;
    InkMotion m_fill, m_tick, m_opacity;
    qreal m_markWidth;
    qreal m_outlineWidth;
    int m_state = ToggleableState::Off;
};

} // namespace md3e
