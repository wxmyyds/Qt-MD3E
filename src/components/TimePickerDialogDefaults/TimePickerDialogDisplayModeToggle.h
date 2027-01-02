#pragma once

#include "../Button/ButtonInput.h"
#include "../IconButton/IconButtonContent.h"
#include "../IconButtonColors/IconButtonColors.h"
#include "../IconButtonShapes/IconButtonShapes.h"
#include "../TimePickerDisplayMode/TimePickerDisplayMode.h"

namespace md3e {
class MaterialSymbol;

// Reuse the standard IconButton's input and visual implementations. Its public
// type requires an externally supplied onClick; here the action is built in.
class TimePickerDialogToggle : public ButtonInput {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(int displayMode READ displayMode WRITE setDisplayMode NOTIFY displayModeChanged FINAL)
    Q_PROPERTY(QJSValue onDisplayModeChange READ onDisplayModeChange WRITE setOnDisplayModeChange NOTIFY onDisplayModeChangeChanged FINAL)
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged FINAL)
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(IconButtonShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged FINAL)
    Q_PROPERTY(IconButtonColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(QVariant border READ border WRITE setBorder NOTIFY borderChanged FINAL)
    Q_PROPERTY(QSizeF containerSize READ containerSize WRITE setContainerSize NOTIFY containerSizeChanged FINAL)

  public:
    int displayMode() const { return m_mode; }
    void setDisplayMode(int mode);
    QJSValue onDisplayModeChange() const { return m_callback; }
    void setOnDisplayModeChange(const QJSValue &callback);
    QJSValue onClick() const { return m_onClick; }
    void setOnClick(const QJSValue &callback);
    QQuickItem *contentItem() const { return m_content; }
    QQmlListProperty<QObject> content() { return m_content->content(); }
    QVariant shape() const { return m_content->shape(); }
    void setShape(const QVariant &value) { m_content->setShape(value); }
    IconButtonShapes *shapes() const { return qobject_cast<IconButtonShapes *>(m_content->shapes()); }
    void setShapes(IconButtonShapes *value) { m_content->setShapes(value); }
    IconButtonColors *colors() const { return qobject_cast<IconButtonColors *>(m_content->colors()); }
    void setColors(IconButtonColors *value) { m_content->setColors(value); }
    QVariant border() const { return m_content->border(); }
    void setBorder(const QVariant &value) { m_content->setBorder(value); }
    QSizeF containerSize() const { return m_content->containerSize(); }
    void setContainerSize(const QSizeF &value) { m_content->setContainerSize(value); }

  signals:
    void displayModeChanged();
    void onDisplayModeChangeChanged();
    void onClickChanged();
    void shapeChanged();
    void shapesChanged();
    void colorsChanged();
    void borderChanged();
    void containerSizeChanged();

  protected:
    TimePickerDialogToggle(int pickerMode, QQuickItem *parent);
    void componentComplete() override;
    bool event(QEvent *event) override;

  private:
    void updateMode();
    const int m_pickerMode;
    int m_mode;
    IconButtonContent *const m_content;
    MaterialSymbol *const m_symbol;
    QJSValue m_callback{QJSValue::NullValue};
    QJSValue m_onClick;
};

class TimePickerDialogDisplayModeToggle : public TimePickerDialogToggle {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit TimePickerDialogDisplayModeToggle(QQuickItem *parent = nullptr)
        : TimePickerDialogToggle(TimePickerDisplayMode::Picker, parent) {}
};

class TimePickerDialogScrollDisplayModeToggle : public TimePickerDialogToggle {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit TimePickerDialogScrollDisplayModeToggle(QQuickItem *parent = nullptr)
        : TimePickerDialogToggle(TimePickerDisplayMode::Scroll, parent) {}
};

} // namespace md3e
