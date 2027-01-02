#pragma once

#include "../TextFieldColors/TextFieldColors.h"

namespace md3e {

class FieldDefaults : public QObject {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(qreal minWidth READ minWidth NOTIFY minWidthChanged FINAL)
    Q_PROPERTY(qreal minHeight READ minHeight NOTIFY minHeightChanged FINAL)
    Q_PROPERTY(qreal roundedShape READ roundedShape NOTIFY roundedShapeChanged FINAL)

  public:
    qreal minWidth() const { return metric("minWidth"); }
    qreal minHeight() const { return metric("minHeight"); }
    qreal roundedShape() const { return metric("radius"); }
    Q_INVOKABLE QVariantMap contentPaddingWithLabel(const QVariant &start = {}, const QVariant &top = {},
                                                   const QVariant &end = {}, const QVariant &bottom = {}) const;
    Q_INVOKABLE QVariantMap contentPaddingWithoutLabel(const QVariant &start = {}, const QVariant &top = {},
                                                      const QVariant &end = {}, const QVariant &bottom = {}) const;

  signals:
    void minWidthChanged();
    void minHeightChanged();
    void roundedShapeChanged();

  protected:
    explicit FieldDefaults(QObject *parent);
    qreal metric(const char *key) const { return m_spec->property(key).toReal(); }
    void watch(const char *key, const char *signal);

  private:
    QVariantMap padding(const char *vertical, const QVariant &start, const QVariant &top,
                        const QVariant &end, const QVariant &bottom) const;
    QObject *const m_spec;
};

class TextFieldDefaults : public FieldDefaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QVariant shape READ shape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(qreal unfocusedIndicatorThickness READ unfocusedIndicatorThickness NOTIFY unfocusedIndicatorThicknessChanged FINAL)
    Q_PROPERTY(qreal focusedIndicatorThickness READ focusedIndicatorThickness NOTIFY focusedIndicatorThicknessChanged FINAL)

  public:
    explicit TextFieldDefaults(QObject *parent = nullptr);
    QVariant shape() const;
    qreal unfocusedIndicatorThickness() const { return metric("outlineWidth"); }
    qreal focusedIndicatorThickness() const { return metric("focusedOutlineWidth"); }
    Q_INVOKABLE TextFieldColors *colors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE TextFieldColors *tonalColors(const QVariantMap &overrides = {}) const;

  signals:
    void shapeChanged();
    void unfocusedIndicatorThicknessChanged();
    void focusedIndicatorThicknessChanged();
};

} // namespace md3e
