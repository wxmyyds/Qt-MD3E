#pragma once

#include "../Button/ButtonReference.h"
#include "../SearchBar/SearchBar.h"
#include "../SearchBarWidth/SearchBarWidth.h"
#include "../SearchTopAppBarColors/SearchTopAppBarColors.h"
#include "../TopAppBar/BarItem.h"

namespace md3e {

class SearchTopAppBar : public BarItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(SearchBarState *state READ searchState WRITE setSearchState NOTIFY searchStateChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *inputField READ inputField WRITE setInputField NOTIFY inputFieldChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *navigationIcon READ navigationIcon WRITE setNavigationIcon NOTIFY navigationIconChanged FINAL)
    Q_PROPERTY(QQmlComponent *actions READ actions WRITE setActions NOTIFY actionsChanged FINAL)
    Q_PROPERTY(int searchBarHorizontalAlignment READ searchBarHorizontalAlignment WRITE setSearchBarHorizontalAlignment NOTIFY searchBarHorizontalAlignmentChanged FINAL)
    Q_PROPERTY(QVariant searchBarWidth READ searchBarWidth WRITE setSearchBarWidth NOTIFY searchBarWidthChanged FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape RESET resetShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(qreal tonalElevation READ tonalElevation WRITE setTonalElevation NOTIFY tonalElevationChanged FINAL)
    Q_PROPERTY(qreal shadowElevation READ shadowElevation WRITE setShadowElevation NOTIFY shadowElevationChanged FINAL)
    Q_PROPERTY(QRectF contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets WRITE setWindowInsets NOTIFY windowInsetsChanged FINAL)
    Q_PROPERTY(SearchTopAppBarColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(md3e::AppBarScrollBehavior *scrollBehavior READ scrollBehavior WRITE setScrollBehavior NOTIFY scrollBehaviorChanged FINAL)

  public:
    explicit SearchTopAppBar(QQuickItem *parent = nullptr);
    ~SearchTopAppBar() override;
    SearchBarState *searchState() const { return m_entry->searchState(); }
    void setSearchState(SearchBarState *state) { m_entry->setSearchState(state); }
    QQmlComponent *inputField() const { return m_input; }
    void setInputField(QQmlComponent *value);
    QQmlComponent *navigationIcon() const { return m_navigation; }
    void setNavigationIcon(QQmlComponent *value);
    QQmlComponent *actions() const { return m_actions; }
    void setActions(QQmlComponent *value);
    int searchBarHorizontalAlignment() const { return m_alignment; }
    void setSearchBarHorizontalAlignment(int value);
    QVariant searchBarWidth() const { return m_width; }
    void setSearchBarWidth(const QVariant &value);
    qreal shape() const { return m_entry->shape(); }
    void setShape(qreal value) { m_entry->setShape(value); }
    void resetShape() { m_entry->resetShape(); }
    qreal tonalElevation() const { return m_tone; }
    void setTonalElevation(qreal value);
    qreal shadowElevation() const { return m_shadow; }
    void setShadowElevation(qreal value);
    QRectF contentPadding() const { return m_padding; }
    void setContentPadding(const QRectF &value);
    QRectF windowInsets() const { return m_insets; }
    void setWindowInsets(const QRectF &value);
    SearchTopAppBarColors *colors() const { return m_colors; }
    void setColors(SearchTopAppBarColors *value);
    AppBarScrollBehavior *scrollBehavior() const { return behavior(); }
    void setScrollBehavior(AppBarScrollBehavior *value) { setBehavior(value); }

  signals:
    void searchStateChanged();
    void inputFieldChanged();
    void navigationIconChanged();
    void actionsChanged();
    void searchBarHorizontalAlignmentChanged();
    void searchBarWidthChanged();
    void shapeChanged();
    void tonalElevationChanged();
    void shadowElevationChanged();
    void contentPaddingChanged();
    void windowInsetsChanged();
    void colorsChanged();

  protected:
    void classBegin() override;
    void componentComplete() override;
    void layout() override;

  private:
    void bindSearchColors();
    void updateColors();
    void paintBackground();
    message::Surface *const m_surface;
    ComponentSlot *const m_nav;
    QQuickItem *const m_middle;
    SearchBar *const m_entry;
    ComponentSlot *const m_tail;
    QPointer<QQmlComponent> m_input, m_navigation, m_actions;
    button::Reference<SearchTopAppBarColors> m_colors;
    button::Reference<SearchBarColors> m_searchColors;
    QVariant m_width = int(SearchBarWidth::Bounded);
    int m_alignment = Qt::AlignHCenter;
    qreal m_tone = 0, m_shadow = 0;
    QRectF m_insets, m_padding;
    QVariantAnimation m_colorAnimation;
    QColor m_background, m_target;
    bool m_ready = true, m_transparent = false;
};

} // namespace md3e
