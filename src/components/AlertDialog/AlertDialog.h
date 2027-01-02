#pragma once

#include "../TooltipBox/MessagePopup.h"
#include <QParallelAnimationGroup>
#include <QPropertyAnimation>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class DialogOverlay : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool visibleInOverlay READ visibleInOverlay WRITE setVisibleInOverlay NOTIFY visibleInOverlayChanged FINAL)
    Q_PROPERTY(bool opened READ opened NOTIFY openedChanged FINAL)
    Q_PROPERTY(QObject *properties READ properties WRITE setProperties NOTIFY propertiesChanged FINAL)
    Q_PROPERTY(QJSValue onDismissRequest READ onDismissRequest WRITE setOnDismissRequest NOTIFY onDismissRequestChanged FINAL)
  public:
    ~DialogOverlay() override;
    bool visibleInOverlay() const { return m_popup->isVisible(); }
    bool opened() const { return m_popup->opened(); }
    void setVisibleInOverlay(bool visible);
    Q_INVOKABLE void open() { setVisibleInOverlay(true); }
    Q_INVOKABLE void close() { setVisibleInOverlay(false); }
    QObject *properties() const { return m_properties; }
    void setProperties(QObject* value)
    {
        if (m_properties == value)
            return;
        m_properties = value;
        refresh();
        emit propertiesChanged();
    }
    QJSValue onDismissRequest() const { return m_onDismissRequest; }
    void setOnDismissRequest(const QJSValue &value)
    {
        if (m_onDismissRequest.strictlyEquals(value))
            return;
        m_onDismissRequest = value;
        refresh();
        emit onDismissRequestChanged();
    }
  signals:
    void visibleInOverlayChanged();
    void openedChanged();
    void propertiesChanged();
    void onDismissRequestChanged();
  protected:
    enum class Transition { Animated, Immediate };
    DialogOverlay(bool alert, QQuickItem *parent, Transition transition = Transition::Animated);
    void componentComplete() override;
    virtual QSizeF layout(qreal maximumWidth) = 0;
    message::Popup *const m_popup;
    message::Direction *const m_direction;
  protected slots:
    void refresh();
  private:
    void dismiss(const char *policy);
    void transition();
    void finished();
    QParallelAnimationGroup m_transition;
    QPropertyAnimation *const m_fade;
    QPropertyAnimation *const m_scale;
    bool m_busy = false;
    bool m_requested = false;
    bool m_pendingDismiss = false;
    QPointer<QObject> m_properties;
    QJSValue m_onDismissRequest;
};

class AlertDialog : public DialogOverlay {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QQmlComponent *confirmButton READ confirmButton WRITE setConfirmButton NOTIFY confirmButtonChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *dismissButton READ dismissButton WRITE setDismissButton NOTIFY dismissButtonChanged FINAL)
    Q_PROPERTY(QQmlComponent *icon READ icon WRITE setIcon NOTIFY iconChanged FINAL)
    Q_PROPERTY(QQmlComponent *title READ title WRITE setTitle NOTIFY titleChanged FINAL)
    Q_PROPERTY(QQmlComponent *text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor iconContentColor READ iconContentColor WRITE setIconContentColor NOTIFY iconContentColorChanged FINAL)
    Q_PROPERTY(QColor titleContentColor READ titleContentColor WRITE setTitleContentColor NOTIFY titleContentColorChanged FINAL)
    Q_PROPERTY(QColor textContentColor READ textContentColor WRITE setTextContentColor NOTIFY textContentColorChanged FINAL)
    Q_PROPERTY(qreal tonalElevation READ tonalElevation WRITE setTonalElevation NOTIFY tonalElevationChanged FINAL)
  public:
    explicit AlertDialog(QQuickItem *parent = nullptr);
    QQmlComponent *confirmButton() const { return m_confirmButton; }
    void setConfirmButton(QQmlComponent* value)
    {
        if (m_confirmButton == value)
            return;
        m_confirmButton = value;
        refresh();
        emit confirmButtonChanged();
    }
    QQmlComponent *dismissButton() const { return m_dismissButton; }
    void setDismissButton(QQmlComponent* value)
    {
        if (m_dismissButton == value)
            return;
        m_dismissButton = value;
        refresh();
        emit dismissButtonChanged();
    }
    QQmlComponent *icon() const { return m_icon; }
    void setIcon(QQmlComponent* value)
    {
        if (m_icon == value)
            return;
        m_icon = value;
        refresh();
        emit iconChanged();
    }
    QQmlComponent *title() const { return m_title; }
    void setTitle(QQmlComponent* value)
    {
        if (m_title == value)
            return;
        m_title = value;
        refresh();
        emit titleChanged();
    }
    QQmlComponent *text() const { return m_text; }
    void setText(QQmlComponent* value)
    {
        if (m_text == value)
            return;
        m_text = value;
        refresh();
        emit textChanged();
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
    QColor iconContentColor() const { return m_iconContentColor; }
    void setIconContentColor(const QColor &value)
    {
        m_iconContentColorSet = true;
        if (m_iconContentColor == value)
            return;
        m_iconContentColor = value;
        refresh();
        emit iconContentColorChanged();
    }
    QColor titleContentColor() const { return m_titleContentColor; }
    void setTitleContentColor(const QColor &value)
    {
        m_titleContentColorSet = true;
        if (m_titleContentColor == value)
            return;
        m_titleContentColor = value;
        refresh();
        emit titleContentColorChanged();
    }
    QColor textContentColor() const { return m_textContentColor; }
    void setTextContentColor(const QColor &value)
    {
        m_textContentColorSet = true;
        if (m_textContentColor == value)
            return;
        m_textContentColor = value;
        refresh();
        emit textContentColorChanged();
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
  signals:
    void confirmButtonChanged();
    void dismissButtonChanged();
    void iconChanged();
    void titleChanged();
    void textChanged();
    void shapeChanged();
    void containerColorChanged();
    void iconContentColorChanged();
    void titleContentColorChanged();
    void textContentColorChanged();
    void tonalElevationChanged();
  private:
    QSizeF layout(qreal maximumWidth) override;
    message::Surface *const m_surface;
    QQuickItem *const m_column;
    QQuickItem *const m_actions;
    message::Slot *const m_iconSlot;
    message::Slot *const m_titleSlot;
    message::Slot *const m_bodySlot;
    message::Slot *const m_confirm;
    message::Slot *const m_dismiss;
    QPointer<QQmlComponent> m_confirmButton;
    QPointer<QQmlComponent> m_dismissButton;
    QPointer<QQmlComponent> m_icon;
    QPointer<QQmlComponent> m_title;
    QPointer<QQmlComponent> m_text;
    qreal m_shape = 0;
    bool m_shapeSet = false;
    QColor m_containerColor;
    bool m_containerColorSet = false;
    QColor m_iconContentColor;
    bool m_iconContentColorSet = false;
    QColor m_titleContentColor;
    bool m_titleContentColorSet = false;
    QColor m_textContentColor;
    bool m_textContentColorSet = false;
    qreal m_tonalElevation = 0;
};
} // namespace md3e
