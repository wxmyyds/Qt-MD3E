#pragma once

#include "../Button/ButtonReference.h"

#include "BarItem.h"
#include "../TopAppBarColors/TopAppBarColors.h"
#include <QQmlComponent>

namespace md3e {

class AppBarLabel;
class BarSurface;
class ComponentSlot;

class TitleAppBar : public BarItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QQmlComponent *title READ title WRITE setTitle NOTIFY titleChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *subtitle READ subtitle WRITE setSubtitle NOTIFY subtitleChanged FINAL)
    Q_PROPERTY(QQmlComponent *navigationIcon READ navigationIcon WRITE setNavigationIcon NOTIFY navigationIconChanged FINAL)
    Q_PROPERTY(QQmlComponent *actions READ actions WRITE setActions NOTIFY actionsChanged FINAL)
    Q_PROPERTY(int titleHorizontalAlignment READ titleHorizontalAlignment WRITE setTitleHorizontalAlignment NOTIFY titleHorizontalAlignmentChanged FINAL)
    Q_PROPERTY(qreal expandedHeight READ expandedHeight WRITE setExpandedHeight NOTIFY expandedHeightChanged FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets WRITE setWindowInsets NOTIFY windowInsetsChanged FINAL)
    Q_PROPERTY(QRectF contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(TopAppBarColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(md3e::AppBarScrollBehavior *scrollBehavior READ scrollBehavior WRITE setScrollBehavior NOTIFY scrollBehaviorChanged FINAL)

  public:
    QQmlComponent *title() const { return m_title; }
    void setTitle(QQmlComponent *component);
    QQmlComponent *subtitle() const { return m_subtitle; }
    void setSubtitle(QQmlComponent *component);
    QQmlComponent *navigationIcon() const { return m_navigation; }
    void setNavigationIcon(QQmlComponent *component);
    QQmlComponent *actions() const { return m_actions; }
    void setActions(QQmlComponent *component);
    int titleHorizontalAlignment() const { return m_alignment; }
    void setTitleHorizontalAlignment(int value);
    qreal expandedHeight() const { return m_expandedHeight.get(); }
    void setExpandedHeight(qreal value);
    QRectF windowInsets() const { return m_insets; }
    void setWindowInsets(const QRectF &value);
    QRectF contentPadding() const { return m_padding; }
    void setContentPadding(const QRectF &value);
    TopAppBarColors *colors() const { return m_colors; }
    void setColors(TopAppBarColors *colors);
    AppBarScrollBehavior *scrollBehavior() const { return behavior(); }
    void setScrollBehavior(AppBarScrollBehavior *value) { setBehavior(value); }
    qreal collapsedHeight() const { return m_collapsedHeight.get(); }
    void setCollapsedHeight(qreal value);

  signals:
    void titleChanged();
    void subtitleChanged();
    void navigationIconChanged();
    void actionsChanged();
    void titleHorizontalAlignmentChanged();
    void expandedHeightChanged();
    void collapsedHeightChanged();
    void windowInsetsChanged();
    void contentPaddingChanged();
    void colorsChanged();

  protected:
    enum Variant { Small, Centered, Medium, Large };
    TitleAppBar(Variant variant, QQuickItem *parent);
    void layout() override;
    void componentComplete() override;

  private:
    struct Labels {
        QQuickItem *column;
        AppBarLabel *title;
        AppBarLabel *subtitle;
        qreal measure(qreal width);
        void expose(bool exposed);
    };
    Labels createLabels(bool multiline);
    void refresh();
    void setBackground(const QColor &color);
    void styleIcons(ComponentSlot *host);
    bool flexible() const { return m_variant == Medium || m_variant == Large; }
    const Variant m_variant;
    BarSurface *const m_surface;
    ComponentSlot *const m_nav;
    ComponentSlot *const m_tail;
    Labels m_compact, m_expanded;
    QPointer<QQmlComponent> m_title, m_subtitle, m_navigation, m_actions;
    button::Reference<TopAppBarColors> m_colors;
    QHash<QQuickItem *, QColor> m_tinted;
    int m_alignment;
    QRectF m_insets, m_padding;
    style::Value<qreal> m_expandedHeight, m_collapsedHeight;
    QVariantAnimation m_colorAnimation;
    QColor m_colorTarget;
    bool m_ready = false;
};

} // namespace md3e
