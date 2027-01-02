#pragma once

#include "../TooltipBox/MessageItems.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
namespace message {
bool moveFocus(QQuickItem *host, const char *marker, bool forward);
}
class ShortNavigationBar : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QVariantList _items READ items NOTIFY itemsChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets WRITE setWindowInsets NOTIFY windowInsetsChanged FINAL)
    Q_PROPERTY(int arrangement READ arrangement WRITE setArrangement NOTIFY arrangementChanged FINAL)
  public:
    explicit ShortNavigationBar(QQuickItem *parent = nullptr);
    ~ShortNavigationBar() override;
    QQmlListProperty<QObject> content() { return message::data(m_host); }
    QVariantList items() const;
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
    QRectF windowInsets() const { return m_windowInsets; }
    void setWindowInsets(const QRectF &value)
    {
        if (m_windowInsets == value)
            return;
        m_windowInsets = value;
        refresh();
        emit windowInsetsChanged();
    }
    int arrangement() const { return m_arrangement; }
    void setArrangement(int value)
    {
        if (m_arrangement == value)
            return;
        m_arrangement = value;
        refresh();
        emit arrangementChanged();
    }
  signals:
    void itemsChanged();
    void containerColorChanged();
    void contentColorChanged();
    void windowInsetsChanged();
    void arrangementChanged();
  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &now, const QRectF &old) override;
    void keyPressEvent(QKeyEvent *event) override;
  private:
    void refresh();
    void watch();
    message::Surface *const m_surface;
    QQuickItem *const m_host;
    message::Direction *const m_direction;
    QList<QPointer<QQuickItem>> m_items;
    bool m_busy = false;
    QColor m_containerColor;
    bool m_containerColorSet = false;
    QColor m_contentColor;
    bool m_contentColorSet = false;
    QRectF m_windowInsets;
    int m_arrangement = 0;
};
} // namespace md3e
