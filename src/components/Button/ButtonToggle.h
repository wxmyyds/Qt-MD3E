#pragma once

#include "ButtonInput.h"

#include <QJSValue>

namespace md3e {

// The focus scope is the controlled value. Only the inner input participates
// in traversal and accessibility; it never toggles the value automatically.
class ButtonToggle : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool checked READ checked WRITE setChecked NOTIFY checkedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onCheckedChange READ onCheckedChange WRITE setOnCheckedChange NOTIFY onCheckedChangeChanged REQUIRED FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
    Q_PROPERTY(QQuickItem *background READ backgroundItem CONSTANT FINAL)
    Q_PROPERTY(bool hovered READ hovered NOTIFY hoveredChanged FINAL)
    Q_PROPERTY(bool down READ down NOTIFY downChanged FINAL)
    Q_PROPERTY(bool visualFocus READ visualFocus NOTIFY visualFocusChanged FINAL)

  public:
    ~ButtonToggle() override;
    bool checked() const { return m_checked; }
    void setChecked(bool value);
    QJSValue onCheckedChange() const { return m_callback; }
    void setOnCheckedChange(const QJSValue &callback);
    QObject *interactionSource() const { return m_input->interactionSource(); }
    void setInteractionSource(QObject *value) { m_input->setInteractionSource(value); }
    QQuickItem *backgroundItem() const { return m_input->backgroundItem(); }
    ButtonSurface *background() const { return m_input->background(); }
    bool hovered() const { return m_input->hovered(); }
    bool down() const { return m_input->down(); }
    bool visualFocus() const { return m_input->visualFocus(); }
    bool mirrored() const { return m_input->mirrored(); }

  signals:
    void checkedChanged();
    void onCheckedChangeChanged();
    void interactionSourceChanged();
    void hoveredChanged();
    void downChanged();
    void visualFocusChanged();
    void mirroredChanged();

  protected:
    explicit ButtonToggle(const QString &inputName, QQuickItem *parent);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;
    ButtonInput *input() const { return m_input; }
    void setBackgroundInsets(const QMarginsF &insets) { m_input->setBackgroundInsets(insets); }
    void setInferredName(const QString &name);
    void updateMinimum();

  private slots:
    void updateAccessibleName();

  private:
    ButtonInput *m_input;
    bool m_checked = false;
    QJSValue m_callback;
    QString m_name;
};

} // namespace md3e
