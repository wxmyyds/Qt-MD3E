#pragma once

#include "../Style/TextStyle.h"

#include "../SnackbarData/SnackbarData.h"

#include <QQmlComponent>
#include <QQuickItem>
#include <QtQml/qqmlregistration.h>

#include <array>

namespace md3e {

class SnackbarSlot;
class SnackbarSurface;
class SnackbarText;

class Snackbar : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(SnackbarData *snackbarData READ snackbarData WRITE setSnackbarData NOTIFY snackbarDataChanged FINAL)
    Q_PROPERTY(QQmlComponent *content READ content WRITE setContent NOTIFY contentChanged FINAL)
    Q_PROPERTY(QQmlComponent *action READ action WRITE setAction NOTIFY actionChanged FINAL)
    Q_PROPERTY(QQmlComponent *dismissAction READ dismissAction WRITE setDismissAction NOTIFY dismissActionChanged FINAL)
    Q_PROPERTY(bool actionOnNewLine READ actionOnNewLine WRITE setActionOnNewLine NOTIFY actionOnNewLineChanged FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor actionColor READ actionColor WRITE setActionColor NOTIFY actionColorChanged FINAL)
    Q_PROPERTY(QColor actionContentColor READ actionContentColor WRITE setActionContentColor NOTIFY actionContentColorChanged FINAL)
    Q_PROPERTY(QColor dismissActionContentColor READ dismissActionContentColor WRITE setDismissActionContentColor NOTIFY dismissActionContentColorChanged FINAL)

  public:
    explicit Snackbar(QQuickItem *parent = nullptr);

    SnackbarData *snackbarData() const { return m_data; }
    void setSnackbarData(SnackbarData *data);
    QQmlComponent *content() const { return m_components[Body]; }
    void setContent(QQmlComponent *component) { setComponent(Body, component); }
    QQmlComponent *action() const { return m_components[Action]; }
    void setAction(QQmlComponent *component) { setComponent(Action, component); }
    QQmlComponent *dismissAction() const { return m_components[Dismiss]; }
    void setDismissAction(QQmlComponent *component) { setComponent(Dismiss, component); }
    bool actionOnNewLine() const { return m_actionOnNewLine; }
    void setActionOnNewLine(bool value);
    qreal shape() const { return m_shape; }
    void setShape(qreal value);
    QColor containerColor() const { return m_colors[Container]; }
    void setContainerColor(const QColor &color) { setColor(Container, color); }
    QColor contentColor() const { return m_colors[Content]; }
    void setContentColor(const QColor &color) { setColor(Content, color); }
    QColor actionColor() const { return m_colors[ActionLabel]; }
    void setActionColor(const QColor &color) { setColor(ActionLabel, color); }
    QColor actionContentColor() const { return m_colors[ActionContent]; }
    void setActionContentColor(const QColor &color) { setColor(ActionContent, color); }
    QColor dismissActionContentColor() const { return m_colors[DismissContent]; }
    void setDismissActionContentColor(const QColor &color) { setColor(DismissContent, color); }

  signals:
    void snackbarDataChanged();
    void contentChanged();
    void actionChanged();
    void dismissActionChanged();
    void actionOnNewLineChanged();
    void shapeChanged();
    void containerColorChanged();
    void contentColorChanged();
    void actionColorChanged();
    void actionContentColorChanged();
    void dismissActionContentColorChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;

  private slots:
    void updateMirroring();
    void layout();

  private:
    enum Slot { Body, Action, Dismiss, SlotCount };
    enum Color { Container, Content, ActionLabel, ActionContent, DismissContent, ColorCount };

    void setComponent(Slot slot, QQmlComponent *component);
    void setColor(Color role, const QColor &color);
    void updateColor(Color role, const QColor &color);
    void updateShape(qreal value);
    void refreshAppearance();
    void bindVisuals();
    void syncContent();
    void updateSlot(Slot slot);
    QQuickItem *createSlotItem(Slot slot);
    QQuickItem *createAction(QQuickItem *parent);
    QQuickItem *createDismiss(QQuickItem *parent);
    void styleMessage();
    void styleButtons();
    void applyButtonColor(QQuickItem *item, Slot slot, const QColor &color);
    void ensureMirroring();
    void setAccessible(QQuickItem *item, QAccessible::Role role, const QString &name);

    SnackbarSurface *const m_surface;
    const std::array<SnackbarSlot *, SlotCount> m_slots;
    std::array<QPointer<QQmlComponent>, SlotCount> m_components;
    std::array<QColor, ColorCount> m_colors;
    std::array<bool, ColorCount> m_explicitColors{};
    style::TextStyle m_textStyle;
    QPointer<SnackbarData> m_data;
    QPointer<SnackbarVisuals> m_visuals;
    QPointer<SnackbarText> m_actionText;
    QPointer<SnackbarText> m_tooltipText;
    QPointer<QQuickItem> m_dismissButton;
    QPointer<QQuickItem> m_dismissIcon;
    qreal m_shape = 0;
    qreal m_padding = 0;
    qreal m_actionPadding = 0;
    qreal m_actionBottom = 0;
    qreal m_lineHeight = 0;
    qreal m_singleLineHeight = 0;
    qreal m_twoLineHeight = 0;
    bool m_explicitShape = false;
    bool m_actionOnNewLine = false;
    bool m_mirroringConnected = false;
    bool m_mirrored = false;
    bool m_inLayout = false;
    bool m_syncing = false;
};

} // namespace md3e
