#pragma once

#include "../Button/ButtonReference.h"

#include "../Card/InkSurface.h"
#include "ListItemColors.h"
#include "ListItemElevation.h"
#include "ListItemShapes.h"
#include <QQmlComponent>

namespace md3e {

class ListSlot;

class ListItemBase : public InkSurface {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "_inlineData")
    Q_PROPERTY(QQmlListProperty<QObject> _inlineData READ inlineData FINAL)
    Q_PROPERTY(QQmlComponent *headlineContent READ headlineContent WRITE setHeadlineContent NOTIFY headlineContentChanged FINAL)
    Q_PROPERTY(QQmlComponent *content READ content WRITE setContent NOTIFY contentChanged FINAL)
    Q_PROPERTY(QQmlComponent *leadingContent READ leadingContent WRITE setLeadingContent NOTIFY leadingContentChanged FINAL)
    Q_PROPERTY(QQmlComponent *trailingContent READ trailingContent WRITE setTrailingContent NOTIFY trailingContentChanged FINAL)
    Q_PROPERTY(QQmlComponent *overlineContent READ overlineContent WRITE setOverlineContent NOTIFY overlineContentChanged FINAL)
    Q_PROPERTY(QQmlComponent *supportingContent READ supportingContent WRITE setSupportingContent NOTIFY supportingContentChanged FINAL)
    Q_PROPERTY(QJSValue onLongClick READ onLongClick WRITE setOnLongClick NOTIFY onLongClickChanged FINAL)
    Q_PROPERTY(QString onLongClickLabel READ onLongClickLabel WRITE setOnLongClickLabel NOTIFY onLongClickLabelChanged FINAL)
    Q_PROPERTY(QJSValue selected READ selected WRITE setSelected NOTIFY selectedChanged FINAL)
    Q_PROPERTY(QJSValue checked READ checked WRITE setChecked NOTIFY checkedChanged FINAL)
    Q_PROPERTY(QJSValue onCheckedChange READ onCheckedChange WRITE setOnCheckedChange NOTIFY onCheckedChangeChanged FINAL)
    Q_PROPERTY(QVariant verticalAlignment READ verticalAlignment WRITE setVerticalAlignment NOTIFY verticalAlignmentChanged FINAL)
    Q_PROPERTY(ListItemColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(ListItemElevation *elevation READ elevation WRITE setElevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(bool _isToggle READ isToggle NOTIFY actionChanged FINAL)
    Q_PROPERTY(bool _isSelect READ isSelect NOTIFY actionChanged FINAL)
    Q_PROPERTY(bool _selectedState READ selectedState NOTIFY actionChanged FINAL)

  public:
    QQmlListProperty<QObject> inlineData();
    QQmlComponent *headlineContent() const { return m_components[Headline]; }
    QQmlComponent *content() const { return m_components[Content]; }
    QQmlComponent *leadingContent() const { return m_components[Leading]; }
    QQmlComponent *trailingContent() const { return m_components[Trailing]; }
    QQmlComponent *overlineContent() const { return m_components[Overline]; }
    QQmlComponent *supportingContent() const { return m_components[Supporting]; }
    void setHeadlineContent(QQmlComponent *c) { setComponent(Headline, c); }
    void setContent(QQmlComponent *c) { setComponent(Content, c); }
    void setLeadingContent(QQmlComponent *c) { setComponent(Leading, c); }
    void setTrailingContent(QQmlComponent *c) { setComponent(Trailing, c); }
    void setOverlineContent(QQmlComponent *c) { setComponent(Overline, c); }
    void setSupportingContent(QQmlComponent *c) { setComponent(Supporting, c); }
    QJSValue onLongClick() const { return m_longClick; }
    void setOnLongClick(const QJSValue &value);
    QString onLongClickLabel() const { return m_longLabel; }
    void setOnLongClickLabel(const QString &value);
    QJSValue selected() const { return m_selected; }
    void setSelected(const QJSValue &value);
    QJSValue checked() const { return m_checked; }
    void setChecked(const QJSValue &value);
    QJSValue onCheckedChange() const { return m_onChecked; }
    void setOnCheckedChange(const QJSValue &value);
    QVariant verticalAlignment() const { return m_alignment; }
    void setVerticalAlignment(const QVariant &value);
    ListItemColors *colors() const { return m_colors; }
    void setColors(ListItemColors *value);
    ListItemElevation *elevation() const { return m_elevation; }
    void setElevation(ListItemElevation *value);
    ListItemShapes *shapes() const { return m_shapes; }
    void setShapes(ListItemShapes *value);
    QVariant contentPadding() const { return m_padding.get(); }
    void setContentPadding(const QVariant &value);
    bool isToggle() const { return m_checked.isBool() && m_onChecked.isCallable(); }
    bool isSelect() const { return m_selected.isBool() && onClick().isCallable(); }
    bool selectedState() const { return isToggle() ? m_checked.toBool() : isSelect() && m_selected.toBool(); }

  signals:
    void headlineContentChanged();
    void contentChanged();
    void leadingContentChanged();
    void trailingContentChanged();
    void overlineContentChanged();
    void supportingContentChanged();
    void onLongClickChanged();
    void onLongClickLabelChanged();
    void selectedChanged();
    void checkedChanged();
    void onCheckedChangeChanged();
    void verticalAlignmentChanged();
    void colorsChanged();
    void elevationChanged();
    void shapesChanged();
    void contentPaddingChanged();
    void actionChanged();

  protected:
    explicit ListItemBase(bool segmented, QQuickItem *parent);
    void componentComplete() override;
    void updateAction() override;
    void updateVisuals() override;
    void activate() override;
    bool hasLongPress() const override { return m_longClick.isCallable(); }
    void longPress() override;

  private:
    enum Slot { Leading, Overline, Headline, Supporting, Trailing, Content };
    void setComponent(Slot slot, QQmlComponent *value);
    void reload(Slot slot);
    void arrange();
    void defaultShapes();
    void applyShapes(ListItemShapes *value);
    void applyPadding(const QVariant &value);
    std::array<ListSlot *, Content> m_slots;
    std::array<QPointer<QQmlComponent>, Content + 1> m_components;
    std::array<QMetaObject::Connection, Content + 1> m_status, m_destroyed;
    button::Reference<ListItemColors> m_colors;
    button::Reference<ListItemElevation> m_elevation;
    button::Reference<ListItemShapes> m_shapes;
    QVariant m_alignment = QStringLiteral("auto");
    button::Spec m_padding;
    QMetaObject::Connection m_paddingDestroyed;
    QJSValue m_longClick{QJSValue::NullValue};
    QString m_longLabel;
    QJSValue m_selected, m_checked;
    QJSValue m_onChecked{QJSValue::NullValue};
    bool m_explicitShapes;
    bool m_explicitPadding = false;
    bool m_baseline = false;
};

} // namespace md3e
