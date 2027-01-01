#pragma once

#include "../Button/ButtonReference.h"

#include "../DropdownMenuPopup/MenuViewport.h"
#include "../WideNavigationRailColors/WideNavigationRailColors.h"
#include "../WideNavigationRailState/WideNavigationRailState.h"
#include "../WideNavigationRailValue/WideNavigationRailValue.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class ComponentSlot;

class RailBase : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(WideNavigationRailState *state READ state WRITE setState NOTIFY stateChanged FINAL)
    Q_PROPERTY(WideNavigationRailColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(QQmlComponent *header READ header WRITE setHeader NOTIFY headerChanged FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets WRITE setWindowInsets NOTIFY windowInsetsChanged FINAL)
    Q_PROPERTY(int arrangement READ arrangement WRITE setArrangement NOTIFY arrangementChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
  public:
    WideNavigationRailState *state() const { return m_state; }
    void setState(WideNavigationRailState* value);
    WideNavigationRailColors *colors() const { return m_colors; }
    void setColors(WideNavigationRailColors* value);
    QQmlComponent *header() const { return m_header; }
    void setHeader(QQmlComponent* value)
    {
        if (m_header == value)
            return;
        m_header = value;
        refresh();
        emit headerChanged();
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
  signals:
    void stateChanged();
    void colorsChanged();
    void headerChanged();
    void windowInsetsChanged();
    void arrangementChanged();
    void contentPaddingChanged();
  protected:
    explicit RailBase(QQuickItem *parent);
    ~RailBase() override;
    void componentComplete() override;
    void geometryChange(const QRectF &now, const QRectF &old) override;
    virtual void arrange() = 0;
    void layoutPanel(const QVariant &shape, bool modal, qreal extra, qreal availableHeight);
    message::Direction *const m_direction;
    QQuickItem *const m_panel;
    message::Column *const m_column;
    bool expanded() const { return m_state && m_state->targetValue() == WideNavigationRailValue::Expanded; }
    qreal progress() const { return m_state ? qBound<qreal>(0, m_state->progress(), 1) : 0; }
  protected slots:
    void refresh();
  private:
    message::Surface *const m_surface;
    ComponentSlot *const m_headerSlot;
    message::Viewport *const m_view;
    bool m_busy = false;
    QPointer<WideNavigationRailState> m_state;
    button::Reference<WideNavigationRailColors> m_colors;
    QPointer<QQmlComponent> m_header;
    QRectF m_windowInsets;
    int m_arrangement = Qt::AlignTop;
    QVariant m_contentPadding;
    bool m_contentPaddingSet = false;
};

class WideNavigationRail : public RailBase {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QQuickItem *_itemsHost READ itemsHost CONSTANT FINAL)
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
  public:
    explicit WideNavigationRail(QQuickItem *parent = nullptr);
    QQmlListProperty<QObject> content() { return message::data(m_column); }
    QQuickItem *itemsHost() const { return m_column; }
    QVariant shape() const { return m_shape; }
    void setShape(const QVariant &value)
    {
        if (m_shape == value)
            return;
        m_shape = value;
        refresh();
        emit shapeChanged();
    }
  signals:
    void shapeChanged();
  private:
    void arrange() override;
    QVariant m_shape = 0;
};
} // namespace md3e
