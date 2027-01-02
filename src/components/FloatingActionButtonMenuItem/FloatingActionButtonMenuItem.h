#pragma once

#include "../Button/ButtonReference.h"

#include <QQmlComponent>
#include <QQuickItem>
#include <QVariantAnimation>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ButtonRow;
class ComponentSlot;
class FabItemIcon;
class FabMenuButton;
namespace message { class Direction; }

class FloatingActionButtonMenuItem : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *text READ text WRITE setText NOTIFY textChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *icon READ icon WRITE setIcon NOTIFY iconChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor RESET resetContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor RESET resetContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
    Q_PROPERTY(bool _revealed READ revealed NOTIFY revealedChanged FINAL)
    Q_PROPERTY(qreal _extent READ extent NOTIFY extentChanged FINAL)
    Q_PROPERTY(qreal _alpha READ alpha NOTIFY alphaChanged FINAL)

  public:
    explicit FloatingActionButtonMenuItem(QQuickItem *parent = nullptr);
    ~FloatingActionButtonMenuItem() override;
    QJSValue onClick() const { return m_callback; }
    void setOnClick(const QJSValue &callback);
    QQmlComponent *text() const { return m_text; }
    void setText(QQmlComponent *component);
    QQmlComponent *icon() const { return m_icon; }
    void setIcon(QQmlComponent *component);
    QColor containerColor() const { return m_container; }
    void setContainerColor(const QColor &color);
    void resetContainerColor();
    QColor contentColor() const { return m_ink; }
    void setContentColor(const QColor &color);
    void resetContentColor();
    QObject *interactionSource() const;
    void setInteractionSource(QObject *source);
    bool revealed() const { return m_revealed; }
    qreal extent() const { return m_extent; }
    qreal alpha() const { return m_alpha; }

  signals:
    void onClickChanged();
    void textChanged();
    void iconChanged();
    void containerColorChanged();
    void contentColorChanged();
    void interactionSourceChanged();
    void revealedChanged();
    void extentChanged();
    void alphaChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;

  private slots:
    void updateLabel();

  private:
    friend class FloatingActionButtonMenu;
    void present(bool revealed, int alignment, bool animate);
    void setExtent(qreal value);
    void setAlpha(qreal value);
    void refresh();
    void measure();
    void layout();
    void applyColors(const QColor &container, const QColor &ink);
    message::Direction *const m_direction;
    FabMenuButton *const m_button;
    QQuickItem *const m_clip;
    ButtonRow *const m_row;
    FabItemIcon *const m_iconSlot;
    ComponentSlot *const m_textSlot;
    QPointer<QQuickItem> m_label;
    button::Reference<QQmlComponent> m_text, m_icon;
    QMetaObject::Connection m_textDestroyed, m_iconDestroyed;
    QJSValue m_callback;
    QColor m_container, m_ink;
    bool m_explicitContainer = false;
    bool m_explicitInk = false;
    bool m_revealed = true;
    int m_alignment = Qt::AlignRight;
    qreal m_alpha = 1, m_extent = 1;
    qreal m_pad = 0, m_gap = 0, m_iconSize = 0, m_height = 0;
    QVariantAnimation m_widthMotion, m_alphaMotion;
};

} // namespace md3e
