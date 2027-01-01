#pragma once

#include <QJSValue>
#include <QQuickItem>
#include <QVariantAnimation>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class FabMenuButton;
class SurfaceShadow;
class ToggleFabContent;
namespace message { class Direction; }

class ToggleFloatingActionButton : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(bool checked READ checked WRITE setChecked NOTIFY checkedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onCheckedChange READ onCheckedChange WRITE setOnCheckedChange NOTIFY onCheckedChangeChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue containerColor READ qmlContainerColor WRITE setQmlContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(int contentAlignment READ contentAlignment WRITE setContentAlignment NOTIFY contentAlignmentChanged FINAL)
    Q_PROPERTY(QJSValue containerSize READ qmlContainerSize WRITE setQmlContainerSize NOTIFY containerSizeChanged FINAL)
    Q_PROPERTY(QJSValue containerCornerRadius READ qmlContainerCornerRadius WRITE setQmlContainerCornerRadius NOTIFY containerCornerRadiusChanged FINAL)
    Q_PROPERTY(QJSValue iconColor READ qmlIconColor WRITE setQmlIconColor NOTIFY iconColorChanged FINAL)
    Q_PROPERTY(QJSValue iconSize READ qmlIconSize WRITE setQmlIconSize NOTIFY iconSizeChanged FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(qreal checkedProgress READ checkedProgress WRITE setCheckedProgress RESET resetCheckedProgress NOTIFY checkedProgressChanged FINAL)

  public:
    explicit ToggleFloatingActionButton(QQuickItem *parent = nullptr);
    ~ToggleFloatingActionButton() override;
    bool checked() const { return m_checked; }
    void setChecked(bool checked);
    QJSValue onCheckedChange() const { return m_callback; }
    void setOnCheckedChange(const QJSValue &callback);
    QVariant containerColor() const { return m_container.value; }
    void setContainerColor(const QVariant &value);
    int contentAlignment() const { return m_alignment; }
    void setContentAlignment(int alignment);
    QVariant containerSize() const { return m_size.value; }
    void setContainerSize(const QVariant &value);
    QVariant containerCornerRadius() const { return m_radius.value; }
    void setContainerCornerRadius(const QVariant &value);
    QVariant iconColor() const { return m_iconColor.value; }
    void setIconColor(const QVariant &value);
    QVariant iconSize() const { return m_iconSize.value; }
    void setIconSize(const QVariant &value);
    QObject *interactionSource() const;
    void setInteractionSource(QObject *source);
    QQmlListProperty<QObject> content();
    qreal checkedProgress() const { return m_progress; }
    void setCheckedProgress(qreal progress);
    void resetCheckedProgress();

  signals:
    void checkedChanged();
    void onCheckedChangeChanged();
    void containerColorChanged();
    void contentAlignmentChanged();
    void containerSizeChanged();
    void containerCornerRadiusChanged();
    void iconColorChanged();
    void iconSizeChanged();
    void interactionSourceChanged();
    void checkedProgressChanged();

  protected:
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;

  private:
    struct Spec {
        explicit Spec(const QVariant &initial) : value(initial) {}
        QJSValue read(const QObject *host) const;
        QVariant at(qreal progress, QObject *host) const;
        bool assign(const QVariant &next);
        QVariant value;
        mutable QJSValue wrapper;
    };
    QJSValue qmlContainerSize() const { return m_size.read(this); }
    void setQmlContainerSize(const QJSValue &value) { setContainerSize(QVariant::fromValue(value)); }
    QJSValue qmlContainerCornerRadius() const { return m_radius.read(this); }
    void setQmlContainerCornerRadius(const QJSValue &value) { setContainerCornerRadius(QVariant::fromValue(value)); }
    QJSValue qmlContainerColor() const { return m_container.read(this); }
    void setQmlContainerColor(const QJSValue &value) { setContainerColor(QVariant::fromValue(value)); }
    QJSValue qmlIconSize() const { return m_iconSize.read(this); }
    void setQmlIconSize(const QJSValue &value) { setIconSize(QVariant::fromValue(value)); }
    QJSValue qmlIconColor() const { return m_iconColor.read(this); }
    void setQmlIconColor(const QJSValue &value) { setIconColor(QVariant::fromValue(value)); }
    void animateTo(qreal progress);
    void applyProgress(qreal progress);
    void refresh();
    void layout();
    void updateElevation();
    message::Direction *const m_direction;
    FabMenuButton *const m_button;
    ToggleFabContent *const m_content;
    SurfaceShadow *const m_shadow;
    QJSValue m_callback;
    Spec m_container, m_size, m_radius, m_iconColor, m_iconSize;
    QVariantAnimation m_animation;
    int m_alignment = Qt::AlignBottom | Qt::AlignRight;
    qreal m_progress = 0;
    bool m_checked = false;
    bool m_explicitProgress = false;
};

} // namespace md3e
