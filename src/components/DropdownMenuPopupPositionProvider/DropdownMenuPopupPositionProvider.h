#pragma once
#include "../Button/ButtonReference.h"
#include <functional>
#include <QObject>
#include <QPointF>
#include <QRectF>
#include <QVariant>
#include <QtQml/qqmlregistration.h>

namespace md3e {
class DropdownMenuPopupPositionProvider : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QVariant _position READ position WRITE setPosition NOTIFY changed FINAL)
    Q_PROPERTY(QPointF _offset READ offset WRITE setOffset NOTIFY changed FINAL)
    Q_PROPERTY(qreal _horizontalMargin READ horizontalMargin WRITE setHorizontalMargin NOTIFY changed FINAL)
    Q_PROPERTY(QPointF transformOrigin READ transformOrigin NOTIFY transformOriginChanged FINAL)
  public:
    explicit DropdownMenuPopupPositionProvider(QObject *parent = nullptr);
    QVariant position() const { return m_position.get(); }
    void setPosition(const QVariant &value);
    QPointF offset() const { return m_offset; }
    void setOffset(QPointF offset);
    qreal horizontalMargin() const { return m_margin; }
    void setHorizontalMargin(qreal margin);
    QPointF transformOrigin() const { return m_origin; }
    Q_INVOKABLE QPointF calculatePosition(QRectF anchorBounds, QSizeF windowSize, int layoutDirection, QSizeF popupContentSize);
  signals:
    void changed();
    void transformOriginChanged();
  private:
    friend class MenuPopupBase;
    QPointF calculate(QRectF anchor, QSizeF screen, int direction, QSizeF size, const std::function<bool()> &active);
    button::SpecValue m_position;
    QPointF m_offset;
    QPointF m_origin{.5, .5};
    qreal m_margin = 0;
    bool m_customMargin = false;
};
} // namespace md3e
