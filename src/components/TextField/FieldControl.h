#pragma once

#include "../Button/ButtonReference.h"
#include "../TextFieldColors/TextFieldColors.h"

#include <QFont>
#include <QPointer>
#include <QQmlComponent>
#include <QQuickItem>
#include <QVariantAnimation>
#include <array>

namespace md3e {

class FieldDecoration;
class FieldSlot;
class FieldViewport;
class FieldEditor;
class StateLayer;

class FieldControl : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QObject *state READ state WRITE setState NOTIFY stateChanged REQUIRED FINAL)
    Q_PROPERTY(bool readOnly READ readOnly WRITE setReadOnly NOTIFY readOnlyChanged FINAL)
    Q_PROPERTY(QFont textStyle READ textStyle WRITE setTextStyle NOTIFY textStyleChanged FINAL)
    Q_PROPERTY(QVariant labelPosition READ labelPosition WRITE setLabelPosition NOTIFY labelPositionChanged FINAL)
    Q_PROPERTY(QQmlComponent *label READ label WRITE setLabel NOTIFY labelChanged FINAL)
    Q_PROPERTY(QQmlComponent *placeholder READ placeholder WRITE setPlaceholder NOTIFY placeholderChanged FINAL)
    Q_PROPERTY(QQmlComponent *leadingIcon READ leadingIcon WRITE setLeadingIcon NOTIFY leadingIconChanged FINAL)
    Q_PROPERTY(QQmlComponent *trailingIcon READ trailingIcon WRITE setTrailingIcon NOTIFY trailingIconChanged FINAL)
    Q_PROPERTY(QQmlComponent *prefix READ prefix WRITE setPrefix NOTIFY prefixChanged FINAL)
    Q_PROPERTY(QQmlComponent *suffix READ suffix WRITE setSuffix NOTIFY suffixChanged FINAL)
    Q_PROPERTY(QQmlComponent *supportingText READ supportingText WRITE setSupportingText NOTIFY supportingTextChanged FINAL)
    Q_PROPERTY(bool isError READ isError WRITE setIsError NOTIFY isErrorChanged FINAL)
    Q_PROPERTY(int keyboardOptions READ keyboardOptions WRITE setKeyboardOptions NOTIFY keyboardOptionsChanged FINAL)
    Q_PROPERTY(QVariant lineLimits READ lineLimits WRITE setLineLimits NOTIFY lineLimitsChanged FINAL)
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(TextFieldColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
    Q_PROPERTY(bool _outlined READ outlined CONSTANT FINAL)
    Q_PROPERTY(QQuickItem *_editor READ editor CONSTANT FINAL)
    Q_PROPERTY(bool _focused READ focused NOTIFY focusedChanged FINAL)
    Q_PROPERTY(bool _empty READ empty NOTIFY emptyChanged FINAL)
    Q_PROPERTY(bool _single READ single NOTIFY lineLimitsChanged FINAL)
    Q_PROPERTY(qreal _start READ start NOTIFY layoutChanged FINAL)
    Q_PROPERTY(qreal _rowOpacity READ rowOpacity NOTIFY layoutChanged FINAL)
    Q_PROPERTY(qreal _strokeThickness READ strokeThickness NOTIFY layoutChanged FINAL)

  public:
    ~FieldControl() override;
    QObject *state() const { return m_state; }
    void setState(QObject *object);
    bool readOnly() const { return m_readOnly; }
    void setReadOnly(bool value);
    QFont textStyle() const { return m_font; }
    void setTextStyle(const QFont &font);
    QVariant labelPosition() const { return m_position.get(); }
    void setLabelPosition(const QVariant &value);
    QQmlComponent *label() const { return m_sources[Label]; }
    void setLabel(QQmlComponent *source) { setSlot(Label, source); }
    QQmlComponent *placeholder() const { return m_sources[Placeholder]; }
    void setPlaceholder(QQmlComponent *source) { setSlot(Placeholder, source); }
    QQmlComponent *leadingIcon() const { return m_sources[LeadingIcon]; }
    void setLeadingIcon(QQmlComponent *source) { setSlot(LeadingIcon, source); }
    QQmlComponent *trailingIcon() const { return m_sources[TrailingIcon]; }
    void setTrailingIcon(QQmlComponent *source) { setSlot(TrailingIcon, source); }
    QQmlComponent *prefix() const { return m_sources[Prefix]; }
    void setPrefix(QQmlComponent *source) { setSlot(Prefix, source); }
    QQmlComponent *suffix() const { return m_sources[Suffix]; }
    void setSuffix(QQmlComponent *source) { setSlot(Suffix, source); }
    QQmlComponent *supportingText() const { return m_sources[SupportingText]; }
    void setSupportingText(QQmlComponent *source) { setSlot(SupportingText, source); }
    bool isError() const { return m_error; }
    void setIsError(bool value);
    int keyboardOptions() const { return m_hints; }
    void setKeyboardOptions(int value);
    QVariant lineLimits() const { return m_limits.get(); }
    void setLineLimits(const QVariant &limits);
    QVariant shape() const { return m_shape.get(); }
    void setShape(const QVariant &value);
    TextFieldColors *colors() const { return m_colors; }
    void setColors(TextFieldColors *value);
    QVariant contentPadding() const { return m_padding.get(); }
    void setContentPadding(const QVariant &value);
    QObject *interactionSource() const { return m_interaction; }
    void setInteractionSource(QObject *value);

  signals:
    void keyboardAction();
    void stateChanged();
    void readOnlyChanged();
    void textStyleChanged();
    void labelPositionChanged();
    void labelChanged();
    void placeholderChanged();
    void leadingIconChanged();
    void trailingIconChanged();
    void prefixChanged();
    void suffixChanged();
    void supportingTextChanged();
    void isErrorChanged();
    void keyboardOptionsChanged();
    void lineLimitsChanged();
    void shapeChanged();
    void colorsChanged();
    void contentPaddingChanged();
    void interactionSourceChanged();
    void focusedChanged();
    void emptyChanged();
    void layoutChanged();

  protected:
    explicit FieldControl(bool outlined, QQuickItem *parent);
    void componentComplete() override;
    void classBegin() override;
    void geometryChange(const QRectF &geometry, const QRectF &old) override;
    void hoverEnterEvent(QHoverEvent *event) override;
    void hoverMoveEvent(QHoverEvent *event) override;
    void hoverLeaveEvent(QHoverEvent *event) override;
    void mousePressEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;
    bool childMouseEventFilter(QQuickItem *item, QEvent *event) override;

  private slots:
    void syncText();
    void syncStyle();
    void syncAccessibility();
    void syncMirroring();

  private:
    enum Slot { Label, Placeholder, LeadingIcon, TrailingIcon, Prefix, Suffix, SupportingText, SlotCount };
    enum Paint { Text = SlotCount, Container, Indicator, Cursor, PaintCount };
    enum Motion { Caption, Affix, Hint, Thickness, MotionCount };
    using Palette = std::array<QColor, PaintCount>;
    void setSlot(Slot slot, QQmlComponent *component);
    void configureSlot(Slot slot);
    void setHovered(bool value);
    void setPressed(bool value);
    void updateSource();
    void releaseSource();
    void syncTheme();
    void syncEditor();
    void setMotion(Motion index, qreal value, const char *token, bool animate = true);
    void applyColors(qreal progress);
    void layout();
    void layoutItems();
    void announce();
    qreal metric(const char *key) const { return m_spec->property(key).toReal(); }
    QQuickItem *editor() const;
    qreal start() const { return m_start; }
    qreal rowOpacity() const { return m_rowOpacity; }
    qreal strokeThickness() const { return m_values[Thickness]; }
    bool focused() const { return m_focused; }
    bool empty() const { return m_empty; }
    bool outlined() const { return m_outlined; }
    bool single() const;
    bool above() const;
    bool cutout() const;
    bool inside() const { return label() && !above() && !cutout(); }
    bool floating() const { return label() && !above(); }
    bool raised() const;

    const bool m_outlined;
    QObject *const m_spec;
    QQuickItem *const m_box;
    FieldDecoration *const m_fill;
    StateLayer *const m_stateLayer;
    FieldDecoration *const m_border;
    FieldViewport *m_viewport = nullptr;
    FieldEditor *m_editor = nullptr;
    std::array<QPointer<QQmlComponent>, SlotCount> m_sources;
    std::array<FieldSlot *, SlotCount> m_slots{};
    button::Reference<QObject> m_state, m_interaction;
    QMetaObject::Connection m_stateDestroyed, m_interactionDestroyed;
    button::Reference<TextFieldColors> m_colors;
    std::array<QVariant, 3> m_oldSource;
    button::SpecValue m_limits, m_position, m_shape, m_padding;
    QFont m_font, m_small;
    QString m_description;
    bool m_ready = false, m_complete = true, m_inLayout = false, m_pendingLayout = false;
    bool m_readOnly = false, m_error = false, m_rtl = false, m_empty = true, m_focused = false;
    bool m_hovered = false, m_pressed = false, m_customFont = false;
    int m_hints = 0;
    std::array<QVariantAnimation, MotionCount> m_animations;
    std::array<qreal, MotionCount> m_values{};
    QVariantAnimation m_tint;
    Palette m_from, m_target, m_palette;
    qreal m_start = 0, m_rowOpacity = 0;
};

} // namespace md3e
