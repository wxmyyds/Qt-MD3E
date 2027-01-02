#pragma once

#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonInput.h"
#include <QJSValue>

namespace md3e {

class SurfaceShadow;

class ToolbarFabHost : public ComponentSlot {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(qreal _toolbarFabProgress READ progress NOTIFY progressChanged FINAL)

  public:
    using ComponentSlot::ComponentSlot;
    qreal progress() const { return m_progress; }
    void setProgress(qreal progress);

  signals:
    void progressChanged();

  private:
    qreal m_progress = 1;
};

class ToolbarFabIcon : public ComponentSlot {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(qreal iconSize READ iconSize NOTIFY iconSizeChanged FINAL)

  public:
    using ComponentSlot::ComponentSlot;
    qreal iconSize() const { return m_iconSize; }
    void setIconSize(qreal size);

  signals:
    void iconSizeChanged();

  private:
    qreal m_iconSize = 0;
};

class ToolbarFab : public ButtonInput {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *content READ content WRITE setContent NOTIFY contentChanged REQUIRED FINAL)
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(qreal _elevation READ elevation NOTIFY elevationChanged FINAL)

  public:
    QJSValue onClick() const { return m_onClick; }
    void setOnClick(const QJSValue &callback);
    QQmlComponent *content() const { return m_content; }
    void setContent(QQmlComponent *component);
    QQuickItem *contentItem() const { return m_icon; }
    qreal shape() const { return m_shape; }
    void setShape(qreal radius);
    QColor containerColor() const { return m_container; }
    void setContainerColor(const QColor &color);
    QColor contentColor() const { return m_contentColor; }
    void setContentColor(const QColor &color);
    qreal elevation() const;

  signals:
    void onClickChanged();
    void contentChanged();
    void shapeChanged();
    void containerColorChanged();
    void contentColorChanged();
    void elevationChanged();

  protected:
    ToolbarFab(bool vibrant, QQuickItem *parent);
    void componentComplete() override;
    void geometryChange(const QRectF &rect, const QRectF &previous) override;

  private:
    void attachHost();
    void refresh();
    void styleIcon();
    QJSValue m_onClick;
    QPointer<QQmlComponent> m_content;
    ToolbarFabIcon *const m_icon;
    SurfaceShadow *const m_shadow;
    QMetaObject::Connection m_progressConnection;
    QColor m_container, m_contentColor;
    qreal m_shape = 0;
    const bool m_vibrant;
    bool m_customContainer = false;
    bool m_customContent = false;
    bool m_customShape = false;
};

class FloatingToolbarStandardFloatingActionButton : public ToolbarFab {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit FloatingToolbarStandardFloatingActionButton(QQuickItem *parent = nullptr) : ToolbarFab(false, parent) {}
};

class FloatingToolbarVibrantFloatingActionButton : public ToolbarFab {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit FloatingToolbarVibrantFloatingActionButton(QQuickItem *parent = nullptr) : ToolbarFab(true, parent) {}
};

} // namespace md3e
