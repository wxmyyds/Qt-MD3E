#pragma once

#include <QColor>
#include <QFont>
#include <QQuickItem>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class MaterialSymbol : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(QFont font READ font WRITE setFont NOTIFY fontChanged FINAL)
    Q_PROPERTY(QString fontFamily READ fontFamily WRITE setFontFamily NOTIFY fontFamilyChanged FINAL)
    Q_PROPERTY(qreal iconSize READ iconSize WRITE setIconSize NOTIFY iconSizeChanged FINAL)
    Q_PROPERTY(qreal fill READ fill WRITE setFill NOTIFY fillChanged FINAL)
    Q_PROPERTY(qreal roundedFill READ roundedFill NOTIFY roundedFillChanged FINAL)
    Q_PROPERTY(int renderedIconSize READ renderedIconSize NOTIFY renderedIconSizeChanged FINAL)
    Q_PROPERTY(int opticalSize READ opticalSize NOTIFY opticalSizeChanged FINAL)

  public:
    explicit MaterialSymbol(QQuickItem *parent = nullptr);
    QString text() const { return m_text; }
    QColor color() const { return m_color; }
    QFont font() const { return m_font; }
    QString fontFamily() const { return m_family; }
    qreal iconSize() const { return m_size; }
    qreal fill() const { return m_fill; }
    qreal roundedFill() const { return m_rounded; }
    int renderedIconSize() const { return m_pixels; }
    int opticalSize() const;
    void setText(const QString &text);
    void setColor(const QColor &color);
    void setFont(const QFont &font);
    void setFontFamily(const QString &family);
    void setIconSize(qreal size);
    void setFill(qreal fill);

  signals:
    void textChanged();
    void colorChanged();
    void fontChanged();
    void fontFamilyChanged();
    void iconSizeChanged();
    void fillChanged();
    void roundedFillChanged();
    void renderedIconSizeChanged();
    void opticalSizeChanged();

  protected:
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;
    QSGNode *updatePaintNode(QSGNode *node, UpdatePaintNodeData *) override;

  private:
    void updateFont();
    QString m_text;
    QString m_family = QStringLiteral("Material Symbols Rounded");
    QColor m_color = Qt::black;
    QFont m_font;
    qreal m_size = 22, m_fill = 1, m_rounded = 1;
    int m_pixels = 22;
    bool m_explicitFont = false;
};

} // namespace md3e
