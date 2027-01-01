#pragma once

#include "../FloatingActionButton/FabSurfaceBase.h"
#include <QQmlComponent>
#include <QVariantAnimation>

namespace md3e {

class ComponentSlot;

class ExtendedFabBase : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QQmlComponent *text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(QQmlComponent *icon READ icon WRITE setIcon NOTIFY iconChanged FINAL)
    Q_PROPERTY(bool expanded READ expanded WRITE setExpanded NOTIFY expandedChanged FINAL)
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(FloatingActionButtonElevation * elevation READ elevation WRITE setElevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(QObject * interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
    Q_PROPERTY(bool hovered READ hovered NOTIFY hoveredChanged FINAL)
    Q_PROPERTY(bool down READ down NOTIFY downChanged FINAL)
    Q_PROPERTY(bool visualFocus READ visualFocus NOTIFY visualFocusChanged FINAL)

  public:
    ~ExtendedFabBase() override;
    QQmlListProperty<QObject> content() { return m_input->content(); }
    QQmlComponent *text() const { return m_text; }
    QQmlComponent *icon() const { return m_icon; }
    bool expanded() const { return m_expanded; }
    void setText(QQmlComponent *value);
    void setIcon(QQmlComponent *value);
    void setExpanded(bool value);
    QJSValue onClick() const { return m_input->onClick(); }
    void setOnClick(QJSValue value) { m_input->setOnClick(value); }
    QVariant shape() const { return m_input->shape(); }
    void setShape(QVariant value) { m_input->setShape(value); }
    QColor containerColor() const { return m_input->containerColor(); }
    void setContainerColor(QColor value) { m_input->setContainerColor(value); }
    QColor contentColor() const { return m_input->contentColor(); }
    void setContentColor(QColor value) { m_input->setContentColor(value); }
    FloatingActionButtonElevation * elevation() const { return m_input->elevation(); }
    void setElevation(FloatingActionButtonElevation * value) { m_input->setElevation(value); }
    QObject * interactionSource() const { return m_input->interactionSource(); }
    void setInteractionSource(QObject * value) { m_input->setInteractionSource(value); }
    bool hovered() const { return m_input->hovered(); }
    bool down() const { return m_input->down(); }
    bool visualFocus() const { return m_input->visualFocus(); }

  signals:
    void iconChanged();
    void textChanged();
    void expandedChanged();
    void onClickChanged();
    void shapeChanged();
    void containerColorChanged();
    void contentColorChanged();
    void elevationChanged();
    void interactionSourceChanged();
    void hoveredChanged();
    void downChanged();
    void visualFocusChanged();

  protected:
    explicit ExtendedFabBase(const char *path, QQuickItem *parent);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &old) override;

  private slots:
    void updateName();

  private:
    void refresh();
    void layout();
    void updateExpansion();
    FabSurfaceBase *const m_input;
    ComponentSlot *const m_iconSlot;
    QQuickItem *const m_clip;
    ComponentSlot *const m_textSlot;
    ButtonRow *const m_textStyle;
    QPointer<QQmlComponent> m_text, m_icon;
    QVariantAnimation m_spatial, m_alpha;
    qreal m_progress = 1;
    bool m_expanded = true, m_target = true, m_ready = true, m_busy = false;
};

} // namespace md3e
