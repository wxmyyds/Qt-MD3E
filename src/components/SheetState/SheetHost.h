#pragma once

#include "SheetState.h"
#include "../ModalBottomSheetProperties/ModalBottomSheetProperties.h"

#include <QQmlComponent>
#include <QQuickItem>
#include <optional>

namespace md3e {

class SheetPopup;
class SheetScroll;
class SheetSurface;

class SheetHost : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(SheetState *sheetState READ sheetState WRITE setSheetState NOTIFY sheetStateChanged FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(qreal tonalElevation READ tonalElevation WRITE setTonalElevation NOTIFY tonalElevationChanged FINAL)
    Q_PROPERTY(QQuickItem *_panel READ panelItem CONSTANT FINAL)
    Q_PROPERTY(bool _rtl READ rtl NOTIFY mirroringChanged FINAL)
  public:
    ~SheetHost() override;
    SheetState *sheetState() const { return m_state; }
    void setSheetState(SheetState *state);
    QQmlComponent *content() const { return m_content; }
    void setContent(QQmlComponent *value);
    qreal shape() const { return m_shape; }
    void setShape(qreal value);
    QColor containerColor() const { return m_container; }
    void setContainerColor(QColor value);
    QColor contentColor() const { return m_ink; }
    void setContentColor(QColor value);
    qreal tonalElevation() const { return m_tone; }
    void setTonalElevation(qreal value);
    bool backHandlerEnabled() const;
    void setBackHandlerEnabled(bool enabled);
    QColor scrimColor() const { return m_scrim; }
    void setScrimColor(QColor value);
    ModalBottomSheetProperties *properties() const { return m_properties; }
    void setProperties(ModalBottomSheetProperties *value);
    QQuickItem *panelItem() const;
    bool rtl() const { return m_rtl; }
    bool modal() const { return m_modal; }
    bool horizontal() const { return m_side; }
    QObject *spec() const { return m_spec; }
    qreal metric(const char *key) const { return m_spec->property(key).toReal(); }
    QColor ink(const char *key) const { return m_spec->property(key).value<QColor>(); }
    virtual bool gestures() const { return false; }
    virtual qreal shadow() const { return 0; }

  signals:
    void dismissRequest();
    void sheetStateChanged();
    void contentChanged();
    void shapeChanged();
    void containerColorChanged();
    void contentColorChanged();
    void tonalElevationChanged();
    void backHandlerEnabledChanged();
    void scrimColorChanged();
    void propertiesChanged();
    void mirroringChanged();

  protected:
    SheetHost(bool side, bool modal, QQuickItem *parent);
    void initialize(SheetScroll *scroll);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &old) override;
    bool eventFilter(QObject *watched, QEvent *event) override;
    virtual void resolveVariant() = 0;
    virtual void layoutPanel(qreal width, qreal height) = 0;
    virtual bool detachedPanel() const { return false; }
    virtual void completeSlots() = 0;
    void layout();
    void refresh();
    SheetSurface *const m_panel;
    SheetScroll *m_scroll = nullptr;
    bool m_complete = false;

  private slots:
    void mirror();

  private:
    void setupWindow(QQuickWindow *window);
    void setupParent();
    void connectState();
    void releaseState();
    void syncAvailability();
    void present(bool visible);
    void focusChanged();
    void restoreFocus();
    bool topmost() const;
    bool containsFocus() const;
    void focusFirst();
    void layoutOnce();
    const bool m_side, m_modal;
    QObject *const m_spec;
    SheetPopup *const m_view;
    QPointer<SheetState> m_state;
    QPointer<QQmlComponent> m_content;
    QPointer<ModalBottomSheetProperties> m_properties;
    QPointer<QQuickItem> m_opener;
    QPointer<QQuickWindow> m_window;
    QMetaObject::Connection m_roomChange;
    std::optional<qreal> m_shapeOverride, m_toneOverride;
    std::optional<QColor> m_containerOverride, m_inkOverride, m_scrimOverride;
    QColor m_container, m_ink, m_scrim;
    qreal m_shape = 0, m_tone = 0;
    bool m_inLayout = false, m_pending = false, m_rtl = false, m_back = true;
    bool m_presented = false, m_available = false, m_keyboard = false, m_restoring = false;
};

} // namespace md3e
