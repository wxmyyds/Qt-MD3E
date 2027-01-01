#pragma once

#include "ToolbarNavigation.h"
#include "../BottomAppBarScrollBehavior/BottomAppBarScrollBehavior.h"

namespace md3e {

class ToolbarItems;
class BarSurface;

class FlexibleBottomAppBar : public ToolbarNavigation {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(QVariant horizontalArrangement READ horizontalArrangement WRITE setHorizontalArrangement NOTIFY horizontalArrangementChanged FINAL)
    Q_PROPERTY(qreal expandedHeight READ expandedHeight WRITE setExpandedHeight NOTIFY expandedHeightChanged FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets WRITE setWindowInsets NOTIFY windowInsetsChanged FINAL)
    Q_PROPERTY(md3e::BottomAppBarScrollBehavior *scrollBehavior READ scrollBehavior WRITE setScrollBehavior NOTIFY scrollBehaviorChanged FINAL)

  public:
    explicit FlexibleBottomAppBar(QQuickItem *parent = nullptr);
    QQmlListProperty<QObject> content();
    QColor containerColor() const { return m_background; }
    void setContainerColor(const QColor &color);
    QColor contentColor() const { return m_ink; }
    void setContentColor(const QColor &color);
    QVariant contentPadding() const { return m_padding; }
    void setContentPadding(const QVariant &value);
    QVariant horizontalArrangement() const { return m_arrangement; }
    void setHorizontalArrangement(const QVariant &value);
    qreal expandedHeight() const { return m_height; }
    void setExpandedHeight(qreal value);
    QRectF windowInsets() const { return m_insets; }
    void setWindowInsets(const QRectF &insets);
    BottomAppBarScrollBehavior *scrollBehavior() const { return static_cast<BottomAppBarScrollBehavior *>(behavior()); }
    void setScrollBehavior(BottomAppBarScrollBehavior *value) { setBehavior(value); }

  signals:
    void containerColorChanged();
    void contentColorChanged();
    void contentPaddingChanged();
    void horizontalArrangementChanged();
    void expandedHeightChanged();
    void windowInsetsChanged();

  protected:
    void layout() override;

  private:
    void refresh();
    BarSurface *const m_surface;
    ToolbarItems *const m_items;
    QColor m_background, m_ink;
    QVariant m_padding;
    QVariant m_arrangement = QStringLiteral("spaceBetween");
    QRectF m_insets;
    qreal m_height = 0;
    bool m_customBackground = false;
    bool m_customInk = false;
    bool m_customHeight = false;
    bool m_customPadding = false;
};

} // namespace md3e
