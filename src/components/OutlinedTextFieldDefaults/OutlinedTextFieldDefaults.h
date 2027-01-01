#pragma once

#include "../TextFieldDefaults/TextFieldDefaults.h"

namespace md3e {

class OutlinedTextFieldDefaults : public FieldDefaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal shape READ shape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(qreal unfocusedBorderThickness READ unfocusedBorderThickness NOTIFY unfocusedBorderThicknessChanged FINAL)
    Q_PROPERTY(qreal focusedBorderThickness READ focusedBorderThickness NOTIFY focusedBorderThicknessChanged FINAL)

  public:
    explicit OutlinedTextFieldDefaults(QObject *parent = nullptr);
    qreal shape() const { return metric("outlinedShape"); }
    qreal unfocusedBorderThickness() const { return metric("outlineWidth"); }
    qreal focusedBorderThickness() const { return metric("focusedOutlineWidth"); }
    Q_INVOKABLE TextFieldColors *colors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE TextFieldColors *tonalColors(const QVariantMap &overrides = {}) const;

  signals:
    void shapeChanged();
    void unfocusedBorderThicknessChanged();
    void focusedBorderThicknessChanged();
};

} // namespace md3e
