#pragma once

#include "../Button/ButtonReference.h"

#include <QQmlComponent>
#include <QQuickItem>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ComponentSlot;

class SplitButtonLayout : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QQmlComponent *leadingButton READ leadingButton WRITE setLeadingButton NOTIFY leadingButtonChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *trailingButton READ trailingButton WRITE setTrailingButton NOTIFY trailingButtonChanged REQUIRED FINAL)
    Q_PROPERTY(qreal spacing READ spacing WRITE setSpacing NOTIFY spacingChanged FINAL)

  public:
    explicit SplitButtonLayout(QQuickItem *parent = nullptr);
    ~SplitButtonLayout() override;
    QQmlComponent *leadingButton() const { return m_leadingButton; }
    void setLeadingButton(QQmlComponent *value);
    QQmlComponent *trailingButton() const { return m_trailingButton; }
    void setTrailingButton(QQmlComponent *value);
    qreal spacing() const { return m_spacing; }
    void setSpacing(qreal value);

  signals:
    void leadingButtonChanged();
    void trailingButtonChanged();
    void spacingChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private slots:
    void updateMirroring();
    void updateStacking();

  private:
    void applySpacing(qreal value);
    void updateLayout();
    ComponentSlot *const m_leading;
    ComponentSlot *const m_trailing;
    button::Reference<QQmlComponent> m_leadingButton;
    button::Reference<QQmlComponent> m_trailingButton;
    qreal m_spacing;
    bool m_explicitSpacing = false;
    bool m_mirrored = false;
    bool m_layingOut = false;
};

} // namespace md3e
