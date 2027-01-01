#pragma once

#include "../Button/ButtonRow.h"
#include "../Button/ButtonReference.h"

namespace md3e {

class ButtonInput;
class ButtonToggle;

// Both icon families use a centered stack. Their public hosts differ (a
// direct action versus a controlled focus scope), but their surface, sizing,
// palette lookup and interaction priorities are identical.
class IconButtonContent final : public ButtonRow {
    Q_OBJECT

  public:
    enum class Variant { Standard, Filled, Tonal, Outlined };
    IconButtonContent(ButtonInput *input, ButtonToggle *toggle, Variant variant);
    void initialize();
    QVariant shape() const { return m_shape.get(); }
    void setShape(const QVariant &shape);
    QObject *shapes() const { return m_shapes; }
    void setShapes(QObject *shapes);
    QObject *colors() const { return m_colors; }
    void setColors(QObject *colors);
    QVariant border() const { return m_border.get(); }
    void setBorder(const QVariant &border);
    QSizeF containerSize() const { return m_size; }
    void setContainerSize(const QSizeF &size);
    QColor containerColor() const { return m_containerColor; }
    QVariant targetShape() const;
    QObject *toolbar() const { return m_palette; }

  signals:
    void shapeChanged();
    void shapesChanged();
    void colorsChanged();
    void borderChanged();
    void containerSizeChanged();
    void containerColorChanged();
    void toolbarChanged();
    void targetShapeChanged();
    void minimumChanged(const QSizeF &size);

  private slots:
    void updateAncestors();
    void updateColors();
    void updateShape();

  private:
    void refresh();
    void setDefaultColors();
    void applyColors(QObject *value);
    void applyBorder(const QVariant &border);
    void applyShape(const QVariant &shape);
    void updateBorder();
    void updateState();
    void updateMetrics();
    void layoutSurface();

    ButtonInput *const m_input;
    ButtonToggle *const m_toggle;
    QQuickItem *const m_owner;
    const Variant m_variant;
    button::Reference<QObject> m_shapes;
    button::Reference<QObject> m_colors;
    QPointer<QObject> m_palette;
    QList<QMetaObject::Connection> m_ancestors;
    QSizeF m_size;
    QSizeF m_minimum;
    QColor m_containerColor;
    button::Spec m_shape;
    button::Spec m_border;
    bool m_explicitSize = false;
    bool m_explicitColors = false;
    bool m_explicitBorder = false;
    bool m_explicitShape = false;
};

} // namespace md3e
