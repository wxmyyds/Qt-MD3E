#pragma once

#include "../Style/TextStyle.h"

#include "../Button/ButtonDrawing.h"
#include "Appearance.h"
#include "ThemeController.h"
#include "Typography.h"

#include <QPointer>
#include <QQmlComponent>
#include <QQmlListProperty>
#include <QQmlProperty>
#include <QQuickPaintedItem>

namespace md3e {
class SurfaceShadow;

namespace message {
inline qreal metric(const char *path) { return Appearance::token(path).toReal(); }
inline QColor ink(const char *path) { return Appearance::token(path).value<QColor>(); }
inline ColorPalette *palette() { return ThemeController::instance()->colors(); }
inline QObject *object(const char *path) { return Appearance::token(path).value<QObject *>(); }
inline TypeStyle *style(const char *path) { return qobject_cast<TypeStyle *>(object(path)); }
inline QQmlListProperty<QObject> data(QQuickItem *item)
{
    return item->property("data").value<QQmlListProperty<QObject>>();
}
inline bool isText(QQuickItem *item)
{
    return item && item->property("lineCount").isValid() && item->property("wrapMode").isValid();
}
QVariant field(const QVariant &object, const char *key);
void observe(QObject *object, QObject *receiver, const char *method);
void attached(QQuickItem *item, const char *property, const QVariant &value, QObject *owner = nullptr);
void motion(QVariantAnimation &animation, const char *path, const QVariant &from, const QVariant &to);
button::Corners corners(const QVariant &shape, bool rtl);

// LayoutMirroring is a Qt Quick attached property, not a public C++ type.
class Direction final : public QObject {
    Q_OBJECT
  public:
    explicit Direction(QQuickItem *item);
    void bind();
    bool rtl() const { return m_rtl; }
  signals:
    void changed();
  private slots:
    void refresh();
  private:
    QQuickItem *const m_owner;
    bool m_rtl;
    bool m_bound = false;
};

// Owns exactly one instance of a caller-supplied content component. Native
// content can instead be installed directly, including without a QML engine.
class Slot final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QColor contentColor READ contentColor NOTIFY contentColorChanged)
    Q_PROPERTY(QQuickItem *item READ item NOTIFY itemChanged)
    Q_PROPERTY(QObject *textStyle READ textStyle NOTIFY textStyleChanged)
  public:
    explicit Slot(QQuickItem *parent, const QString &name = {});
    ~Slot() override;
    QColor contentColor() const { return m_color; }
    QQuickItem *item() const { return m_item; }
    QObject *textStyle() const { return m_style; }
    void setColor(const QColor &color);
    void setStyle(TypeStyle *style);
    void load(QQmlComponent *component);
    void install(QQuickItem *item);
    void constrain(qreal maximum, bool stretch = false);
    void natural();
    QString label() const;
    bool usesColor() const { return m_usesColor; }
  signals:
    void contentColorChanged();
    void itemChanged();
    void textStyleChanged();
    void measureChanged();
  private slots:
    void measure();
  private:
    QPointer<QQmlComponent> m_component;
    QPointer<QQuickItem> m_item;
    QPointer<TypeStyle> m_style;
    md3e::style::TextStyle m_textStyle;
    QColor m_color;
    bool m_usesColor = false;
    bool m_constrained = false;
};

class Surface : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged)
    Q_PROPERTY(qreal radius READ radius NOTIFY cornersChanged)
    Q_PROPERTY(qreal topLeftRadius READ radius NOTIFY cornersChanged)
    Q_PROPERTY(qreal topRightRadius READ topRightRadius NOTIFY cornersChanged)
    Q_PROPERTY(qreal bottomRightRadius READ bottomRightRadius NOTIFY cornersChanged)
    Q_PROPERTY(qreal bottomLeftRadius READ bottomLeftRadius NOTIFY cornersChanged)
    Q_PROPERTY(qreal shadowElevation READ shadowElevation NOTIFY shadowElevationChanged)
    Q_PROPERTY(QVariantMap border READ border NOTIFY borderChanged)
  public:
    explicit Surface(QQuickItem *parent, const QString &name);
    void paint(QPainter *painter) override;
    QColor color() const { return m_color; }
    qreal radius() const { return m_corners[0]; }
    qreal topRightRadius() const { return m_corners[1]; }
    qreal bottomRightRadius() const { return m_corners[2]; }
    qreal bottomLeftRadius() const { return m_corners[3]; }
    qreal shadowElevation() const;
    QVariantMap border() const;
    void setFill(QColor color, qreal tone = 0, qreal elevation = 0, const QColor &shadow = {});
    void setBorder(const QVariant &border);
    void setRadius(qreal radius) { setCorners({radius, radius, radius, radius}); }
    void setCorners(const button::Corners &corners, bool animate = false);
  signals:
    void colorChanged();
    void cornersChanged();
    void shadowElevationChanged();
    void borderChanged();
  private:
    void apply(const button::Corners &corners);
    SurfaceShadow *m_shadow = nullptr;
    QColor m_color;
    QColor m_stroke;
    qreal m_width = 0;
    button::Corners m_corners{}, m_from{}, m_to{};
    QVariantAnimation m_morph;
};
} // namespace message
} // namespace md3e
