#pragma once

#include "../Button/ButtonReference.h"

#include "../FlexibleBottomAppBar/ToolbarNavigation.h"
#include "../FloatingToolbarColors/FloatingToolbarColors.h"
#include "../FloatingToolbarScrollBehavior/FloatingToolbarScrollBehavior.h"
#include <QQmlComponent>

namespace md3e {

class BarSurface;
class ComponentSlot;
class SurfaceShadow;
class ToolbarFabHost;
class ToolbarItems;
class ToolbarTranslation;

class FloatingToolbarLayout : public ToolbarNavigation {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(bool expanded READ expanded WRITE setExpanded NOTIFY expandedChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QQmlComponent *leadingContent READ leadingContent WRITE setLeadingContent NOTIFY leadingContentChanged FINAL)
    Q_PROPERTY(QQmlComponent *trailingContent READ trailingContent WRITE setTrailingContent NOTIFY trailingContentChanged FINAL)
    Q_PROPERTY(QQmlComponent *floatingActionButton READ floatingActionButton WRITE setFloatingActionButton NOTIFY floatingActionButtonChanged FINAL)
    Q_PROPERTY(int floatingActionButtonPosition READ floatingActionButtonPosition WRITE setFloatingActionButtonPosition NOTIFY floatingActionButtonPositionChanged FINAL)
    Q_PROPERTY(FloatingToolbarColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(md3e::FloatingToolbarScrollBehavior *scrollBehavior READ scrollBehavior WRITE setScrollBehavior NOTIFY scrollBehaviorChanged FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QObject *animationSpec READ animationSpec WRITE setAnimationSpec NOTIFY animationSpecChanged FINAL)
    Q_PROPERTY(qreal expandedShadowElevation READ expandedShadowElevation WRITE setExpandedShadowElevation NOTIFY expandedShadowElevationChanged FINAL)
    Q_PROPERTY(qreal collapsedShadowElevation READ collapsedShadowElevation WRITE setCollapsedShadowElevation NOTIFY collapsedShadowElevationChanged FINAL)
    Q_PROPERTY(qreal _progress READ progress NOTIFY progressChanged FINAL)
    Q_PROPERTY(QObject *_motion READ motion NOTIFY motionChanged FINAL)

  public:
    bool expanded() const { return m_expanded; }
    void setExpanded(bool value);
    QQmlListProperty<QObject> content();
    QQmlComponent *leadingContent() const { return m_leadingSource; }
    void setLeadingContent(QQmlComponent *component);
    QQmlComponent *trailingContent() const { return m_trailingSource; }
    void setTrailingContent(QQmlComponent *component);
    QQmlComponent *floatingActionButton() const { return m_fabSource; }
    void setFloatingActionButton(QQmlComponent *component);
    int floatingActionButtonPosition() const { return m_position; }
    void setFloatingActionButtonPosition(int value);
    FloatingToolbarColors *colors() const { return m_colors; }
    void setColors(FloatingToolbarColors *colors);
    QVariant contentPadding() const { return m_padding.get(); }
    void setContentPadding(const QVariant &value);
    FloatingToolbarScrollBehavior *scrollBehavior() const { return static_cast<FloatingToolbarScrollBehavior *>(behavior()); }
    void setScrollBehavior(FloatingToolbarScrollBehavior *value);
    qreal shape() const { return m_shape.get(); }
    void setShape(qreal value);
    QObject *animationSpec() const { return m_spec; }
    void setAnimationSpec(QObject *spec);
    qreal expandedShadowElevation() const { return m_expandedElevation.get(); }
    void setExpandedShadowElevation(qreal value);
    qreal collapsedShadowElevation() const { return m_collapsedElevation.get(); }
    void setCollapsedShadowElevation(qreal value);
    qreal progress() const { return m_progress; }
    QObject *motion() const;

  signals:
    void expandedChanged();
    void leadingContentChanged();
    void trailingContentChanged();
    void floatingActionButtonChanged();
    void floatingActionButtonPositionChanged();
    void colorsChanged();
    void shapeChanged();
    void contentPaddingChanged();
    void animationSpecChanged();
    void expandedShadowElevationChanged();
    void collapsedShadowElevationChanged();
    void progressChanged();
    void motionChanged();

  protected:
    FloatingToolbarLayout(bool vertical, QQuickItem *parent);
    void layout() override;
    void componentComplete() override;

  private:
    struct Edge {
        QQuickItem *mask;
        ComponentSlot *slot;
    };
    Edge createEdge(const QString &name);
    void refresh();
    void watchParent(QQuickItem *item);
    void updateProgress(qreal value);
    bool updateTranslation();
    const bool m_vertical;
    BarSurface *const m_surface;
    SurfaceShadow *const m_shadow;
    QQuickItem *const m_viewport;
    const Edge m_leading;
    ToolbarItems *const m_items;
    const Edge m_trailing;
    ToolbarFabHost *const m_fab;
    ToolbarTranslation *const m_translation;
    QMetaObject::Connection m_parentWidth, m_parentHeight;
    QPointer<QQmlComponent> m_leadingSource, m_trailingSource, m_fabSource;
    button::Reference<FloatingToolbarColors> m_colors;
    QPointer<QObject> m_spec;
    QVariantAnimation m_animation;
    style::Value<qreal> m_shape, m_expandedElevation, m_collapsedElevation;
    style::Value<QVariant> m_padding;
    qreal m_progress = 0;
    int m_position;
    bool m_expanded = false;
    bool m_initial = true;
};

} // namespace md3e
