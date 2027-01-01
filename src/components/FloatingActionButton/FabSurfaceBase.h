#pragma once

#include "../Button/ButtonInput.h"
#include "../FloatingActionButtonElevation/FloatingActionButtonElevation.h"

namespace md3e {

class ButtonRow;
class SurfaceShadow;

// Used directly by icon FABs and as the single input inside an extended FAB.
class FabSurfaceBase : public ButtonInput {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(FloatingActionButtonElevation *elevation READ elevation WRITE setElevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT FINAL)
    Q_PROPERTY(qreal _targetElevation READ targetElevation NOTIFY targetElevationChanged FINAL)
    Q_PROPERTY(QVariantList _styledItems READ styledItems NOTIFY styledItemsChanged FINAL)

  public:
    QJSValue onClick() const { return m_callback; }
    void setOnClick(const QJSValue &callback);
    QVariant shape() const;
    void setShape(const QVariant &shape);
    QColor containerColor() const;
    void setContainerColor(const QColor &color);
    QColor contentColor() const;
    void setContentColor(const QColor &color);
    FloatingActionButtonElevation *elevation() const { return m_elevation; }
    void setElevation(FloatingActionButtonElevation *value);
    QQmlListProperty<QObject> content();
    QQuickItem *contentItem() const { return m_content; }
    qreal targetElevation() const;
    QVariantList styledItems() const;

  signals:
    void onClickChanged();
    void shapeChanged();
    void containerColorChanged();
    void contentColorChanged();
    void elevationChanged();
    void targetElevationChanged();
    void styledItemsChanged();

  protected:
    explicit FabSurfaceBase(const char *tokenPath, QQuickItem *parent, bool extended = false);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;

  private slots:
    void updateElevation();

  private:
    friend class ExtendedFabBase;
    void refresh();
    void updateContentColor();
    void applyContentColor(const QColor &color);

    const char *const m_tokenPath;
    QQuickItem *const m_content;
    ButtonRow *const m_row;
    SurfaceShadow *const m_shadow;
    QJSValue m_callback;
    button::Reference<FloatingActionButtonElevation> m_elevation;
    QMetaObject::Connection m_elevationDestroyed;
    QVariantMap m_token;
    bool m_customShape = false;
    bool m_customContainer = false;
    bool m_customContent = false;
};

} // namespace md3e
