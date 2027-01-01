#pragma once

#include <QQuickItem>
#include <QVariantAnimation>

namespace md3e {

class SheetHost;
class SheetScrim;

// Clips the animated panel. Modal hosts place this layer on the window's
// overlay, with an independent scrim behind the moving surface.
class SheetPopup final : public QQuickItem {
    Q_OBJECT
  public:
    explicit SheetPopup(SheetHost *owner, bool modal);
    void attach(QQuickItem *root);
    void configure(const QSizeF &size, QColor color, bool entered);
    void raise();
    bool topmost() const;
  private:
    SheetHost *const m_owner;
    SheetScrim *const m_scrim;
    QVariantAnimation m_fade;
    bool m_entered = false;
};

} // namespace md3e
