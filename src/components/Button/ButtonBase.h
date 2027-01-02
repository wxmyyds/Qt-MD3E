#pragma once

#include "ButtonInput.h"
#include "../ButtonColors/ButtonColors.h"
#include "../ButtonElevation/ButtonElevation.h"
#include "../ButtonShapes/ButtonShapes.h"

#include <QJSValue>
#include <QQmlListProperty>

#include <QtQml/qqmlregistration.h>

namespace md3e {

class ButtonRow;
class SurfaceShadow;

class ButtonBase : public ButtonInput {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(ButtonShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged FINAL)
    Q_PROPERTY(ButtonColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(ButtonElevation *elevation READ elevation WRITE setElevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(QVariant border READ border WRITE setBorder NOTIFY borderChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(qreal minContainerWidth READ minContainerWidth WRITE setMinContainerWidth NOTIFY minContainerWidthChanged FINAL)
    Q_PROPERTY(qreal minContainerHeight READ minContainerHeight WRITE setMinContainerHeight NOTIFY minContainerHeightChanged FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT FINAL)
    Q_PROPERTY(bool _useToolbarContentColor READ useToolbarContentColor WRITE setUseToolbarContentColor NOTIFY useToolbarContentColorChanged FINAL)
    Q_PROPERTY(qreal _baseHeight READ minContainerHeight NOTIFY minContainerHeightChanged FINAL)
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
    QJSValue onClick() const { return m_callback; }
    void setOnClick(const QJSValue &callback);
    QVariant shape() const { return m_shape.get(); }
    void setShape(const QVariant &value);
    ButtonShapes *shapes() const;
    void setShapes(ButtonShapes *value);
    ButtonColors *colors() const;
    void setColors(ButtonColors *value);
    ButtonElevation *elevation() const;
    void setElevation(ButtonElevation *value);
    QVariant border() const { return m_border.get(); }
    void setBorder(const QVariant &value);
    QVariant contentPadding() const { return m_padding.get(); }
    void setContentPadding(const QVariant &value);
    qreal minContainerWidth() const { return m_minWidth; }
    void setMinContainerWidth(qreal value);
    qreal minContainerHeight() const { return m_minHeight; }
    void setMinContainerHeight(qreal value);
    QQmlListProperty<QObject> content();
    QQuickItem *contentItem() const { return m_content; }
    bool useToolbarContentColor() const { return m_toolbar; }
    void setUseToolbarContentColor(bool value);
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
    void onClickChanged();
    void shapeChanged();
    void shapesChanged();
    void colorsChanged();
    void elevationChanged();
    void borderChanged();
    void contentPaddingChanged();
    void minContainerWidthChanged();
    void minContainerHeightChanged();
    void useToolbarContentColorChanged();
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
    enum class Variant { Filled, Elevated, Tonal, Outlined, Text };
    explicit ButtonBase(Variant variant, QQuickItem *parent);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private slots:
    void updateColors();
    void updateElevation();
    void updateShape();
    void updateBorder();
    void updatePadding();
    void resolvePadding();
    void updateAncestors();

  private:
    void refresh();
    void updateMetrics();
    void updateLayout();
    void positionContent();
    void applyShape(const QVariant &value);
    void applyBorder(const QVariant &value);
    void applyPadding(const QVariant &value);

    const Variant m_variant;
    QQuickItem *const m_content;
    ButtonRow *const m_row;
    SurfaceShadow *const m_shadow;
    QJSValue m_callback;
    button::Reference<ButtonColors> m_colors;
    button::Reference<ButtonShapes> m_shapes;
    button::Reference<ButtonElevation> m_elevation;
    QPointer<QObject> m_font;
    QPointer<QObject> m_palette;
    QList<QMetaObject::Connection> m_ancestors;
    button::Spec m_shape;
    button::Spec m_border;
    button::Spec m_padding;
    QMarginsF m_pads;
    QColor m_contentColor;
    QColor m_containerColor;
    qreal m_minWidth = 0;
    qreal m_minHeight = 0;
    qreal m_containerHeight = 0;
    bool m_toolbar = false;
    bool m_explicitWidth = false;
    bool m_explicitHeight = false;
    bool m_explicitShape = false;
    bool m_explicitBorder = false;
    bool m_explicitPadding = false;
};

} // namespace md3e
