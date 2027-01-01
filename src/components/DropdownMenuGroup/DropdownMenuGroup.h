#pragma once

#include "../Button/ButtonReference.h"

#include "../MenuGroupShapes/MenuGroupShapes.h"
#include "../DropdownMenuPopup/MenuViewport.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class DropdownMenuGroup : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(bool _isMenuGroup READ isMenuGroup CONSTANT FINAL)
    Q_PROPERTY(MenuGroupShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged REQUIRED FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(qreal tonalElevation READ tonalElevation WRITE setTonalElevation NOTIFY tonalElevationChanged FINAL)
    Q_PROPERTY(qreal shadowElevation READ shadowElevation WRITE setShadowElevation NOTIFY shadowElevationChanged FINAL)
    Q_PROPERTY(QVariant border READ border WRITE setBorder NOTIFY borderChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
  public:
    explicit DropdownMenuGroup(QQuickItem *parent = nullptr);
    bool isMenuGroup() const { return true; }
    QQmlListProperty<QObject> content() { return message::data(m_column); }
    MenuGroupShapes *shapes() const { return m_shapes; }
    void setShapes(MenuGroupShapes* value);
    QColor containerColor() const { return m_containerColor; }
    void setContainerColor(const QColor &value)
    {
        m_containerColorSet = true;
        if (m_containerColor == value)
            return;
        m_containerColor = value;
        refresh();
        emit containerColorChanged();
    }
    qreal tonalElevation() const { return m_tonalElevation; }
    void setTonalElevation(qreal value)
    {
        m_tonalElevationSet = true;
        if (m_tonalElevation == value)
            return;
        m_tonalElevation = value;
        refresh();
        emit tonalElevationChanged();
    }
    qreal shadowElevation() const { return m_shadowElevation; }
    void setShadowElevation(qreal value)
    {
        m_shadowElevationSet = true;
        if (m_shadowElevation == value)
            return;
        m_shadowElevation = value;
        refresh();
        emit shadowElevationChanged();
    }
    QVariant border() const { return m_border; }
    void setBorder(const QVariant &value)
    {
        if (m_border == value)
            return;
        m_border = value;
        refresh();
        emit borderChanged();
    }
    QVariant contentPadding() const { return m_contentPadding; }
    void setContentPadding(const QVariant &value)
    {
        m_contentPaddingSet = true;
        if (m_contentPadding == value)
            return;
        m_contentPadding = value;
        refresh();
        emit contentPaddingChanged();
    }
    QObject *interactionSource() const { return m_interactionSource; }
    void setInteractionSource(QObject* value);
  signals:
    void shapesChanged();
    void containerColorChanged();
    void tonalElevationChanged();
    void shadowElevationChanged();
    void borderChanged();
    void contentPaddingChanged();
    void interactionSourceChanged();
  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &now, const QRectF &old) override;
    void hoverEnterEvent(QHoverEvent *event) override;
    void hoverLeaveEvent(QHoverEvent *event) override;
  private slots:
    void refresh();
  private:
    message::Surface *const m_surface;
    message::Column *const m_column;
    message::Direction *const m_direction;
    QPointer<message::Viewport> m_view;
    bool m_visited = false;
    bool m_hovered = false;
    bool m_busy = false;
    button::Reference<MenuGroupShapes> m_shapes;
    QColor m_containerColor;
    bool m_containerColorSet = false;
    qreal m_tonalElevation = 0;
    bool m_tonalElevationSet = false;
    qreal m_shadowElevation = 0;
    bool m_shadowElevationSet = false;
    QVariant m_border;
    QVariant m_contentPadding;
    bool m_contentPaddingSet = false;
    QPointer<QObject> m_interactionSource;
};
} // namespace md3e
