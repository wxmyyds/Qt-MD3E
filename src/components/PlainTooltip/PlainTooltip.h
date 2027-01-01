#pragma once

#include "../Style/TextStyle.h"

#include <QtQml/qqmlregistration.h>

#include "../TooltipBox/MessageItems.h"

namespace md3e {
class TooltipBubble : public QQuickPaintedItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "contentData")
    Q_PROPERTY(QQmlListProperty<QObject> contentData READ contentData FINAL)
    Q_PROPERTY(bool caretEnabled READ caretEnabled WRITE setCaretEnabled NOTIFY caretEnabledChanged FINAL)
    Q_PROPERTY(QSizeF caretSize READ caretSize WRITE setCaretSize NOTIFY caretSizeChanged FINAL)
    Q_PROPERTY(qreal maxWidth READ maxWidth WRITE setMaxWidth NOTIFY maxWidthChanged FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(qreal tonalElevation READ tonalElevation WRITE setTonalElevation NOTIFY tonalElevationChanged FINAL)
    Q_PROPERTY(qreal shadowElevation READ shadowElevation WRITE setShadowElevation NOTIFY shadowElevationChanged FINAL)
    Q_PROPERTY(bool _caretAtTop READ caretAtTop WRITE setCaretAtTop NOTIFY caretAtTopChanged FINAL)
  public:
    QQmlListProperty<QObject> contentData() { return message::data(m_direct); }
    QQuickItem *contentHost() const { return m_direct; }
    void paint(QPainter *painter) override;
    bool caretEnabled() const { return m_caretEnabled; }
    void setCaretEnabled(bool value)
    {
        if (m_caretEnabled == value)
            return;
        m_caretEnabled = value;
        refresh();
        emit caretEnabledChanged();
    }
    QSizeF caretSize() const { return m_caretSize; }
    void setCaretSize(const QSizeF &value)
    {
        m_caretSizeSet = true;
        if (m_caretSize == value)
            return;
        m_caretSize = value;
        refresh();
        emit caretSizeChanged();
    }
    qreal maxWidth() const { return m_maxWidth; }
    void setMaxWidth(qreal value)
    {
        m_maxWidthSet = true;
        if (m_maxWidth == value)
            return;
        m_maxWidth = value;
        refresh();
        emit maxWidthChanged();
    }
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
    qreal tonalElevation() const { return m_tonalElevation; }
    void setTonalElevation(qreal value)
    {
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
    bool caretAtTop() const { return m_caretAtTop; }
    void setCaretAtTop(bool value)
    {
        if (m_caretAtTop == value)
            return;
        m_caretAtTop = value;
        refresh();
        emit caretAtTopChanged();
    }
  signals:
    void caretEnabledChanged();
    void caretSizeChanged();
    void maxWidthChanged();
    void shapeChanged();
    void tonalElevationChanged();
    void shadowElevationChanged();
    void caretAtTopChanged();
  protected:
    TooltipBubble(bool rich, QQuickItem *parent);
    void componentComplete() override;
    void geometryChange(const QRectF &now, const QRectF &old) override;
    virtual void sync() = 0;
    void layout(QQmlComponent *content, QColor container, QColor foreground);
    message::Surface *const m_surface;
    message::Slot *const m_body;
    message::Slot *const m_titleSlot;
    message::Slot *const m_actionSlot;
  protected slots:
    void refresh();
  private:
    QQuickItem *const m_direct;
    const bool m_rich;
    bool m_busy = false;
    QSet<QQuickItem *> m_tinted;
    QHash<QQuickItem *, style::TextStyle> m_textStyles;
    bool m_caretEnabled = false;
    QSizeF m_caretSize;
    bool m_caretSizeSet = false;
    qreal m_maxWidth = 0;
    bool m_maxWidthSet = false;
    qreal m_shape = 0;
    bool m_shapeSet = false;
    qreal m_tonalElevation = 0;
    qreal m_shadowElevation = 0;
    bool m_shadowElevationSet = false;
    bool m_caretAtTop = false;
};

class PlainTooltip : public TooltipBubble {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QQmlComponent *content READ content WRITE setContent NOTIFY contentChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
  public:
    explicit PlainTooltip(QQuickItem *parent = nullptr);
    QQmlComponent *content() const { return m_content; }
    void setContent(QQmlComponent* value)
    {
        if (m_content == value)
            return;
        m_content = value;
        refresh();
        emit contentChanged();
    }
    QColor contentColor() const { return m_contentColor; }
    void setContentColor(const QColor &value)
    {
        m_contentColorSet = true;
        if (m_contentColor == value)
            return;
        m_contentColor = value;
        refresh();
        emit contentColorChanged();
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
  signals:
    void contentChanged();
    void contentColorChanged();
    void containerColorChanged();
  private:
    void sync() override;
    QPointer<QQmlComponent> m_content;
    QColor m_contentColor;
    bool m_contentColorSet = false;
    QColor m_containerColor;
    bool m_containerColorSet = false;
};
} // namespace md3e
