#pragma once

#include "../SheetState/SheetHost.h"

namespace md3e {

class AppBarLabel;
class ComponentSlot;
class HorizontalDivider;
class IconButton;
class VerticalDivider;

class SideSheetPanel : public SheetHost {
    Q_OBJECT
    Q_PROPERTY(QQmlComponent * headline READ headline WRITE setHeadline NOTIFY headlineChanged FINAL)
    Q_PROPERTY(QQmlComponent * navigationIcon READ navigationIcon WRITE setNavigationIcon NOTIFY navigationIconChanged FINAL)
    Q_PROPERTY(QQmlComponent * content READ content WRITE setContent NOTIFY contentChanged FINAL)
    Q_PROPERTY(QQmlComponent * actions READ actions WRITE setActions NOTIFY actionsChanged FINAL)
    Q_PROPERTY(qreal sheetWidth READ sheetWidth WRITE setSheetWidth NOTIFY sheetWidthChanged FINAL)
    Q_PROPERTY(bool detached READ detached WRITE setDetached NOTIFY detachedChanged FINAL)
    Q_PROPERTY(bool showDivider READ showDivider WRITE setShowDivider NOTIFY showDividerChanged FINAL)
    Q_PROPERTY(QColor headlineColor READ headlineColor WRITE setHeadlineColor NOTIFY headlineColorChanged FINAL)
    Q_PROPERTY(QColor iconColor READ iconColor WRITE setIconColor NOTIFY iconColorChanged FINAL)
    Q_PROPERTY(QColor dividerColor READ dividerColor WRITE setDividerColor NOTIFY dividerColorChanged FINAL)
  public:
    QQmlComponent *headline() const { return m_headline; }
    void setHeadline(QQmlComponent *value);
    QQmlComponent *navigationIcon() const { return m_navigationIcon; }
    void setNavigationIcon(QQmlComponent *value);

    QQmlComponent *actions() const { return m_actions; }
    void setActions(QQmlComponent *value);
    qreal sheetWidth() const { return m_sheetWidth; }
    void setSheetWidth(qreal value);
    bool detached() const { return m_detached; }
    void setDetached(bool value);
    bool showDivider() const { return m_showDivider; }
    void setShowDivider(bool value);
    QColor headlineColor() const { return m_headlineColor; }
    void setHeadlineColor(QColor value);
    QColor iconColor() const { return m_iconColor; }
    void setIconColor(QColor value);
    QColor dividerColor() const { return m_dividerColor; }
    void setDividerColor(QColor value);
  signals:
    void headlineChanged();
    void navigationIconChanged();

    void actionsChanged();
    void sheetWidthChanged();
    void detachedChanged();
    void showDividerChanged();
    void headlineColorChanged();
    void iconColorChanged();
    void dividerColorChanged();
  protected:
    SideSheetPanel(bool modal, QQuickItem *parent);
    void resolveVariant() override;
    void layoutPanel(qreal width, qreal height) override;
    bool detachedPanel() const override { return m_detached; }
    void completeSlots() override;
  private slots:
    void updateName();
  private:
    ComponentSlot *const m_nav;
    AppBarLabel *const m_title;
    IconButton *const m_close;
    HorizontalDivider *const m_divider;
    ComponentSlot *const m_buttons;
    VerticalDivider *const m_edge;
    QPointer<QQmlComponent> m_headline, m_navigationIcon, m_actions;
    bool m_detached = false, m_showDivider = true;
    qreal m_sheetWidth = 0;
    QColor m_headlineColor, m_iconColor, m_dividerColor;
    std::optional<qreal> m_sheetWidthOverride;
    std::optional<QColor> m_headlineColorOverride, m_iconColorOverride, m_dividerColorOverride;
};

} // namespace md3e
