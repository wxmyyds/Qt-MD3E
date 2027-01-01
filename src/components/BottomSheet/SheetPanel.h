#pragma once

#include "../SheetState/SheetHost.h"

namespace md3e {

class SheetHandle;

class SheetPanel : public SheetHost {
    Q_OBJECT
    Q_PROPERTY(QQmlComponent *content READ content WRITE setContent NOTIFY contentChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *dragHandle READ dragHandle WRITE setDragHandle NOTIFY dragHandleChanged FINAL)
    Q_PROPERTY(QRectF contentWindowInsets READ contentWindowInsets WRITE setContentWindowInsets NOTIFY contentWindowInsetsChanged FINAL)
  public:
    QQmlComponent *dragHandle() const { return m_handleSource; }
    void setDragHandle(QQmlComponent *source);
    QRectF contentWindowInsets() const { return m_insets; }
    void setContentWindowInsets(const QRectF &value);
    qreal maxWidth() const { return m_width; }
    void setMaxWidth(qreal width);
    bool gestures() const override { return m_gestures; }
    void setGestures(bool enabled);
    qreal shadow() const override { return m_shadow; }
    void setShadow(qreal value);
  signals:
    void dragHandleChanged();
    void contentWindowInsetsChanged();
    void widthLimitChanged();
    void gesturePolicyChanged();
    void shadowElevationChanged();
  protected:
    SheetPanel(bool modal, QQuickItem *parent);
    void resolveVariant() override;
    void layoutPanel(qreal width, qreal height) override;
    void completeSlots() override;
  private:
    SheetHandle *const m_handle;
    QPointer<QQmlComponent> m_handleSource;
    QRectF m_insets;
    bool m_customHandle = false, m_gestures = true;
    qreal m_width = 0, m_shadow = 0;
    std::optional<qreal> m_limit;
};

} // namespace md3e
