#pragma once

#include "../Button/ButtonInput.h"
#include "IconButtonContent.h"
#include "../IconButtonColors/IconButtonColors.h"
#include "../IconButtonShapes/IconButtonShapes.h"

#include <QJSValue>

namespace md3e {

class IconButtonBase : public ButtonInput {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT FINAL)
    Q_PROPERTY(QVariant shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(IconButtonShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged FINAL)
    Q_PROPERTY(IconButtonColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(QVariant border READ border WRITE setBorder NOTIFY borderChanged FINAL)
    Q_PROPERTY(QSizeF containerSize READ containerSize WRITE setContainerSize NOTIFY containerSizeChanged FINAL)
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(qreal _cw READ containerWidth NOTIFY containerSizeChanged FINAL)
    Q_PROPERTY(qreal _ch READ containerHeight NOTIFY containerSizeChanged FINAL)
    Q_PROPERTY(qreal _defaultIconSize READ defaultIconSize NOTIFY defaultIconSizeChanged FINAL)
    Q_PROPERTY(QColor _resolvedContentColor READ resolvedContentColor NOTIFY resolvedContentColorChanged FINAL)
    Q_PROPERTY(QColor _resolvedContainerColor READ resolvedContainerColor NOTIFY resolvedContainerColorChanged FINAL)
    Q_PROPERTY(QVariant _targetShape READ targetShape NOTIFY targetShapeChanged FINAL)
    Q_PROPERTY(QVariantList _styledItems READ styledItems NOTIFY styledItemsChanged FINAL)

  public:
    ~IconButtonBase() override;
    QJSValue onClick() const { return m_callback; }
    void setOnClick(const QJSValue &callback);
    QQuickItem *contentItem() const { return m_content; }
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
    QQmlListProperty<QObject> content() { return m_content->content(); }
    qreal containerWidth() const { return containerSize().width(); }
    qreal containerHeight() const { return containerSize().height(); }
    qreal defaultIconSize() const { return m_content->iconSize(); }
    QColor resolvedContentColor() const { return m_content->contentColor(); }
    QColor resolvedContainerColor() const { return m_content->containerColor(); }
    QVariant targetShape() const { return m_content->targetShape(); }
    QVariantList styledItems() const { return m_content->styledItems(); }

  signals:
    void onClickChanged();
    void shapeChanged();
    void shapesChanged();
    void colorsChanged();
    void borderChanged();
    void containerSizeChanged();
    void defaultIconSizeChanged();
    void resolvedContentColorChanged();
    void resolvedContainerColorChanged();
    void targetShapeChanged();
    void styledItemsChanged();

  protected:
    using Variant = IconButtonContent::Variant;
    explicit IconButtonBase(Variant variant, QQuickItem *parent);
    void classBegin() override;
    void componentComplete() override;

  private:
    IconButtonContent *const m_content;
    QJSValue m_callback;
};

} // namespace md3e
