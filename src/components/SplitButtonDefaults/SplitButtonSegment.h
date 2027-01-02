#pragma once

#include "../Button/ButtonReference.h"
#include "../ButtonColors/ButtonColors.h"
#include "../ButtonElevation/ButtonElevation.h"
#include "../SplitButtonShapes/SplitButtonShapes.h"

#include <QQmlListProperty>
#include <QQuickItem>

namespace md3e {

class ButtonRow;
class ButtonSurface;
class SurfaceShadow;

// Private focus scope shared by the eight public segment types. The optional
// controlled-toggle callback belongs to the scope, not the input's press state.
class SplitButtonSegment : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged FINAL)
    Q_PROPERTY(bool checked READ checked WRITE setChecked NOTIFY checkedChanged FINAL)
    Q_PROPERTY(QJSValue onCheckedChange READ onCheckedChange WRITE setOnCheckedChange NOTIFY onCheckedChangeChanged FINAL)
    Q_PROPERTY(qreal minContainerHeight READ minContainerHeight WRITE setMinContainerHeight NOTIFY minContainerHeightChanged FINAL)
    Q_PROPERTY(SplitButtonShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged FINAL)
    Q_PROPERTY(ButtonColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(ButtonElevation *elevation READ elevation WRITE setElevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(QVariant border READ border WRITE setBorder NOTIFY borderChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(bool hovered READ hovered NOTIFY hoveredChanged FINAL)
    Q_PROPERTY(QQuickItem *background READ backgroundItem CONSTANT FINAL)
    Q_PROPERTY(bool down READ down NOTIFY downChanged FINAL)
    Q_PROPERTY(bool visualFocus READ visualFocus NOTIFY visualFocusChanged FINAL)

  public:
    ~SplitButtonSegment() override;
    QJSValue onClick() const { return m_onClick; }
    void setOnClick(const QJSValue &value);
    bool checked() const { return m_checked; }
    void setChecked(bool value);
    QJSValue onCheckedChange() const { return m_onCheckedChange; }
    void setOnCheckedChange(const QJSValue &value);
    qreal minContainerHeight() const { return m_minHeight; }
    void setMinContainerHeight(qreal value);
    SplitButtonShapes *shapes() const { return m_shapes; }
    void setShapes(SplitButtonShapes *value);
    ButtonColors *colors() const { return m_colors; }
    void setColors(ButtonColors *value);
    ButtonElevation *elevation() const { return m_elevation; }
    void setElevation(ButtonElevation *value);
    QVariant border() const { return m_border.get(); }
    void setBorder(const QVariant &value);
    QVariant contentPadding() const { return m_padding.get(); }
    void setContentPadding(const QVariant &value);
    QObject *interactionSource() const;
    void setInteractionSource(QObject *source);
    QQmlListProperty<QObject> content();
    bool hovered() const;
    QQuickItem *backgroundItem() const;
    ButtonSurface *background() const;
    bool down() const;
    bool visualFocus() const;

  signals:
    void onClickChanged();
    void checkedChanged();
    void onCheckedChangeChanged();
    void minContainerHeightChanged();
    void shapesChanged();
    void colorsChanged();
    void elevationChanged();
    void borderChanged();
    void contentPaddingChanged();
    void interactionSourceChanged();
    void hoveredChanged();
    void downChanged();
    void visualFocusChanged();

  protected:
    enum class Variant { Filled, Tonal, Outlined, Elevated };
    explicit SplitButtonSegment(Variant variant, bool trailing, QQuickItem *parent);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private slots:
    void updateAccessibleName();
    void updateShape();
    void updateColors();
    void updateElevation();
    void resolvePadding();

  private:
    class Input;
    void refresh();
    void applyHeight(qreal value);
    void applyShapes(SplitButtonShapes *value);
    void updateSelection();
    void updateBorder();
    void applyBorder(const QVariant &value);
    void applyPadding(const QVariant &value);
    void updateMetrics();
    void updateLayout();
    void positionContent();
    void positionRow();

    const Variant m_variant;
    const bool m_trailing;
    Input *m_input;
    ButtonRow *m_row;
    SurfaceShadow *m_shadow;
    QQuickItem *m_overlay = nullptr;
    QJSValue m_onClick{QJSValue::NullValue};
    QJSValue m_onCheckedChange{QJSValue::NullValue};
    button::Reference<SplitButtonShapes> m_shapes;
    button::Reference<ButtonColors> m_colors;
    button::Reference<ButtonElevation> m_elevation;
    button::Spec m_border;
    button::Spec m_padding;
    QMarginsF m_pads;
    qreal m_minHeight = 0;
    qreal m_containerHeight = 0;
    bool m_checked = false;
    bool m_explicitHeight = false;
    bool m_explicitShapes = false;
    bool m_explicitPadding = false;
    bool m_explicitBorder = false;
};

class SplitButtonLeadingButton : public SplitButtonSegment {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit SplitButtonLeadingButton(QQuickItem *parent = nullptr)
        : SplitButtonSegment(Variant::Filled, false, parent) {}
};

class SplitButtonTrailingButton : public SplitButtonSegment {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit SplitButtonTrailingButton(QQuickItem *parent = nullptr)
        : SplitButtonSegment(Variant::Filled, true, parent) {}
};

class SplitButtonTonalLeadingButton : public SplitButtonSegment {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit SplitButtonTonalLeadingButton(QQuickItem *parent = nullptr)
        : SplitButtonSegment(Variant::Tonal, false, parent) {}
};

class SplitButtonTonalTrailingButton : public SplitButtonSegment {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit SplitButtonTonalTrailingButton(QQuickItem *parent = nullptr)
        : SplitButtonSegment(Variant::Tonal, true, parent) {}
};

class SplitButtonOutlinedLeadingButton : public SplitButtonSegment {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit SplitButtonOutlinedLeadingButton(QQuickItem *parent = nullptr)
        : SplitButtonSegment(Variant::Outlined, false, parent) {}
};

class SplitButtonOutlinedTrailingButton : public SplitButtonSegment {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit SplitButtonOutlinedTrailingButton(QQuickItem *parent = nullptr)
        : SplitButtonSegment(Variant::Outlined, true, parent) {}
};

class SplitButtonElevatedLeadingButton : public SplitButtonSegment {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit SplitButtonElevatedLeadingButton(QQuickItem *parent = nullptr)
        : SplitButtonSegment(Variant::Elevated, false, parent) {}
};

class SplitButtonElevatedTrailingButton : public SplitButtonSegment {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit SplitButtonElevatedTrailingButton(QQuickItem *parent = nullptr)
        : SplitButtonSegment(Variant::Elevated, true, parent) {}
};

} // namespace md3e
