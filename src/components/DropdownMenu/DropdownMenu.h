#pragma once

#include "../DropdownMenuPopup/DropdownMenuPopup.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class DropdownMenu : public MenuPopupBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QPointF offset READ offset WRITE setOffset NOTIFY offsetChanged FINAL)
    Q_PROPERTY(QObject *scrollState READ scrollState WRITE setScrollState NOTIFY scrollStateChanged FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(qreal tonalElevation READ tonalElevation WRITE setTonalElevation NOTIFY tonalElevationChanged FINAL)
    Q_PROPERTY(qreal shadowElevation READ shadowElevation WRITE setShadowElevation NOTIFY shadowElevationChanged FINAL)
    Q_PROPERTY(QVariant border READ border WRITE setBorder NOTIFY borderChanged FINAL)
  public:
    explicit DropdownMenu(QQuickItem *parent = nullptr);
    QPointF offset() const { return m_offset; }
    void setOffset(const QPointF &value)
    {
        if (m_offset == value)
            return;
        m_offset = value;
        refresh();
        emit offsetChanged();
    }
    QObject *scrollState() const { return m_scrollState; }
    void setScrollState(QObject* value);
    qreal shape() const { return m_shape; }
    void setShape(qreal value)
    {
        m_shapeSet = true;
        if (m_shape == value)
            return;
        m_shape = value;
        refresh();
        emit shapeChanged();
    }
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
  signals:
    void offsetChanged();
    void scrollStateChanged();
    void shapeChanged();
    void containerColorChanged();
    void tonalElevationChanged();
    void shadowElevationChanged();
    void borderChanged();
  private:
    void styleSurface() override;
    QPointF m_offset;
    qreal m_shape = 0;
    bool m_shapeSet = false;
    QColor m_containerColor;
    bool m_containerColorSet = false;
    qreal m_tonalElevation = 0;
    bool m_tonalElevationSet = false;
    qreal m_shadowElevation = 0;
    bool m_shadowElevationSet = false;
    QVariant m_border;
};
} // namespace md3e
