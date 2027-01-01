#pragma once

#include "../Button/ButtonInput.h"
#include "../FilterChipDefaults/FilterChipDefaults.h"
#include <QFont>
#include <QQmlComponent>

namespace md3e {

class ChipSlot;
class SurfaceShadow;

class SelectableChipBase : public ButtonInput {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool selected READ selected WRITE setSelected NOTIFY selectedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent * label READ label WRITE setLabel NOTIFY labelChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent * leadingIcon READ leadingIcon WRITE setLeadingIcon NOTIFY leadingIconChanged FINAL)
    Q_PROPERTY(QQmlComponent * trailingIcon READ trailingIcon WRITE setTrailingIcon NOTIFY trailingIconChanged FINAL)
    Q_PROPERTY(ChipShapes * shapes READ shapes WRITE setShapes NOTIFY shapesChanged FINAL)
    Q_PROPERTY(SelectableChipColors * colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(SelectableChipElevation * elevation READ elevation WRITE setElevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(QVariant border READ border WRITE setBorder NOTIFY borderChanged FINAL)
    Q_PROPERTY(QVariant horizontalArrangement READ horizontalArrangement WRITE setHorizontalArrangement NOTIFY horizontalArrangementChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(QFont font READ font WRITE setFont NOTIFY fontChanged FINAL)
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT FINAL)
    Q_PROPERTY(qreal _targetElevation READ targetElevation NOTIFY targetElevationChanged FINAL)
    Q_PROPERTY(qreal _startPad READ startPad NOTIFY metricsChanged FINAL)
    Q_PROPERTY(qreal _endPad READ endPad NOTIFY metricsChanged FINAL)
    Q_PROPERTY(qreal _startGap READ startGap NOTIFY metricsChanged FINAL)
    Q_PROPERTY(qreal _endGap READ endGap NOTIFY metricsChanged FINAL)

  public:
    bool selected() const { return m_selected; }
    void setSelected(bool value);
    QJSValue onClick() const { return m_onClick; }
    void setOnClick(QJSValue value);
    QQmlComponent * label() const { return m_label; }
    void setLabel(QQmlComponent * value);
    QQmlComponent * leadingIcon() const { return m_leadingIcon; }
    void setLeadingIcon(QQmlComponent * value);
    QQmlComponent * trailingIcon() const { return m_trailingIcon; }
    void setTrailingIcon(QQmlComponent * value);
    ChipShapes * shapes() const { return m_shapes; }
    void setShapes(ChipShapes * value);
    SelectableChipColors * colors() const { return m_colors; }
    void setColors(SelectableChipColors * value);
    SelectableChipElevation * elevation() const { return m_elevation; }
    void setElevation(SelectableChipElevation * value);
    QVariant border() const { return m_border.get(); }
    void setBorder(QVariant value);
    QVariant horizontalArrangement() const { return m_horizontalArrangement.get(); }
    void setHorizontalArrangement(QVariant value);
    QVariant contentPadding() const { return m_contentPadding.get(); }
    void setContentPadding(QVariant value);
    QString text() const { return m_text; }
    void setText(QString value);
    QFont font() const { return m_font; }
    void setFont(QFont value);
    QQuickItem *contentItem() const { return m_content; }
    qreal targetElevation() const;
    qreal startPad() const { return m_start; }
    qreal endPad() const { return m_end; }
    qreal startGap() const { return m_leadingGap; }
    qreal endGap() const { return m_trailingGap; }

  signals:
    void selectedChanged();
    void onClickChanged();
    void labelChanged();
    void leadingIconChanged();
    void trailingIconChanged();
    void shapesChanged();
    void colorsChanged();
    void elevationChanged();
    void borderChanged();
    void horizontalArrangementChanged();
    void contentPaddingChanged();
    void textChanged();
    void fontChanged();
    void targetElevationChanged();
    void metricsChanged();
    void avatarChanged();

  protected:
    enum Variant { Filter, Elevated, Input };
    explicit SelectableChipBase(Variant variant, QQuickItem *parent);
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &old) override;
    QQmlComponent *avatar() const { return m_avatar; }
    void setAvatar(QQmlComponent *value);

  private slots:
    void refresh();
    void updateName();

  private:
    const Variant m_variant;
    QQuickItem *const m_content;
    SurfaceShadow *const m_shadow;
    ChipSlot *const m_labelSlot, *const m_leading, *const m_trailing, *const m_portrait;
    QPointer<QQmlComponent> m_avatar, m_label, m_leadingIcon, m_trailingIcon;
    button::Reference<ChipShapes> m_shapes;
    button::Reference<SelectableChipColors> m_colors;
    button::Reference<SelectableChipElevation> m_elevation;
    button::Spec m_border, m_horizontalArrangement, m_contentPadding;
    QJSValue m_onClick;
    QString m_text;
    QFont m_font;
    QMetaObject::Connection m_drag;
    qreal m_start = 0, m_end = 0, m_leadingGap = 0, m_trailingGap = 0;
    bool m_selected = false, m_busy = true;
    bool m_borderSet = false, m_horizontalArrangementSet = false, m_contentPaddingSet = false, m_fontSet = false;
};

} // namespace md3e
