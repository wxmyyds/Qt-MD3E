#pragma once

#include "../Button/ButtonToggle.h"
#include "../ToggleButtonColors/ToggleButtonColors.h"
#include "../ToggleButtonElevation/ToggleButtonElevation.h"
#include "../ToggleButtonShapes/ToggleButtonShapes.h"

#include <QQmlComponent>

namespace md3e {

class ButtonIconSlot;
class ButtonRow;
class SurfaceShadow;

class ToggleButtonBase : public ButtonToggle {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(qreal buttonSize READ buttonSize WRITE setButtonSize NOTIFY buttonSizeChanged FINAL)
    Q_PROPERTY(QQmlComponent *icon READ icon WRITE setIcon NOTIFY iconChanged FINAL)
    Q_PROPERTY(ToggleButtonShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged FINAL)
    Q_PROPERTY(ToggleButtonColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(ToggleButtonElevation *elevation READ elevation WRITE setElevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(QVariant border READ border WRITE setBorder NOTIFY borderChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(bool mirrored READ mirrored NOTIFY mirroredChanged FINAL)
    Q_PROPERTY(QObject *_defaultFont READ defaultFont NOTIFY defaultFontChanged FINAL)
    Q_PROPERTY(qreal _defaultIconSize READ defaultIconSize NOTIFY defaultIconSizeChanged FINAL)
    Q_PROPERTY(qreal _padStart READ padStart NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(qreal _padEnd READ padEnd NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(qreal _padTop READ padTop NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(qreal _padBottom READ padBottom NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(QColor _resolvedContentColor READ resolvedContentColor NOTIFY resolvedContentColorChanged FINAL)
    Q_PROPERTY(QColor _resolvedContainerColor READ resolvedContainerColor NOTIFY resolvedContainerColorChanged FINAL)
    Q_PROPERTY(QVariant _targetShape READ targetShape NOTIFY targetShapeChanged FINAL)
    Q_PROPERTY(qreal _targetElevation READ targetElevation NOTIFY targetElevationChanged FINAL)
    Q_PROPERTY(qreal _containerHeight READ containerHeight NOTIFY containerHeightChanged FINAL)
    Q_PROPERTY(QVariantList _styledItems READ styledItems NOTIFY styledItemsChanged FINAL)
    Q_PROPERTY(QString _inferredAccessibleName READ inferredAccessibleName NOTIFY inferredAccessibleNameChanged FINAL)

  public:
    qreal buttonSize() const { return m_size; }
    void setButtonSize(qreal value);
    QQmlComponent *icon() const { return m_icon; }
    void setIcon(QQmlComponent *value);
    ToggleButtonShapes *shapes() const { return m_shapes; }
    void setShapes(ToggleButtonShapes *value);
    ToggleButtonColors *colors() const { return m_colors; }
    void setColors(ToggleButtonColors *value);
    ToggleButtonElevation *elevation() const { return m_elevation; }
    void setElevation(ToggleButtonElevation *value);
    QVariant border() const { return m_border.get(); }
    void setBorder(const QVariant &value);
    QVariant contentPadding() const { return m_padding.get(); }
    void setContentPadding(const QVariant &value);
    QQmlListProperty<QObject> content();
    QObject *defaultFont() const { return m_font; }
    qreal defaultIconSize() const;
    qreal padStart() const { return m_pads.left(); }
    qreal padEnd() const { return m_pads.right(); }
    qreal padTop() const { return m_pads.top(); }
    qreal padBottom() const { return m_pads.bottom(); }
    QColor resolvedContentColor() const { return m_contentColor; }
    QColor resolvedContainerColor() const { return m_containerColor; }
    QVariant targetShape() const;
    qreal targetElevation() const;
    qreal containerHeight() const { return m_containerHeight; }
    QVariantList styledItems() const;
    QString inferredAccessibleName() const;

  signals:
    void buttonSizeChanged();
    void iconChanged();
    void shapesChanged();
    void colorsChanged();
    void elevationChanged();
    void borderChanged();
    void contentPaddingChanged();
    void defaultFontChanged();
    void defaultIconSizeChanged();
    void resolvedContentColorChanged();
    void resolvedContainerColorChanged();
    void targetShapeChanged();
    void targetElevationChanged();
    void containerHeightChanged();
    void styledItemsChanged();
    void inferredAccessibleNameChanged();

  protected:
    enum class Variant { Filled, Elevated, Tonal, Outlined };
    explicit ToggleButtonBase(Variant variant, QQuickItem *parent);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private slots:
    void updateColors();
    void updateShape();
    void updateElevation();
    void resolvePadding();

  private:
    void refresh();
    void updateMetrics();
    void updateBorder();
    void updatePadding();
    void updateLayout();
    void positionContent();
    void applyBorder(const QVariant &value);
    void applyPadding(const QVariant &value);
    void applyShapes(ToggleButtonShapes *value);
    void loadIcon();

    const Variant m_variant;
    ButtonRow *const m_body;
    ButtonIconSlot *const m_slot;
    ButtonRow *const m_row;
    SurfaceShadow *const m_shadow;
    button::Reference<QQmlComponent> m_icon;
    QMetaObject::Connection m_iconDestroyed;
    button::Reference<ToggleButtonColors> m_colors;
    button::Reference<ToggleButtonShapes> m_shapes;
    button::Reference<ToggleButtonElevation> m_elevation;
    QPointer<QObject> m_font;
    button::Spec m_border;
    button::Spec m_padding;
    QVariantList m_shapeInputs;
    QMarginsF m_pads;
    QColor m_contentColor;
    QColor m_containerColor;
    qreal m_containerHeight = 0;
    qreal m_size = 0;
    bool m_explicitSize = false;
    bool m_explicitShapes = false;
    bool m_explicitPadding = false;
    bool m_explicitBorder = false;
};

} // namespace md3e
