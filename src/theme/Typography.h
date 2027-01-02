#pragma once

#include <QFont>
#include <QObject>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

namespace md3e {

class TypeStyle : public QObject {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QString family READ family NOTIFY familyChanged FINAL)
    Q_PROPERTY(int pixelSize READ pixelSize CONSTANT FINAL)
    Q_PROPERTY(int lineHeight READ lineHeight CONSTANT FINAL)
    Q_PROPERTY(int weight READ weight CONSTANT FINAL)
    Q_PROPERTY(qreal letterSpacing READ letterSpacing CONSTANT FINAL)

  public:
    TypeStyle(int size, int height, QFont::Weight weight, qreal spacing, QObject *parent);
    QString family() const;
    int pixelSize() const { return m_size; }
    int lineHeight() const { return m_height; }
    int weight() const { return m_weight; }
    qreal letterSpacing() const { return m_spacing; }
    QFont font() const;

  signals:
    void familyChanged();

  private:
    const int m_size, m_height;
    const QFont::Weight m_weight;
    const qreal m_spacing;
};

class Typography : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(TypeStyle *displayLarge READ displayLarge CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *displayMedium READ displayMedium CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *displaySmall READ displaySmall CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *headlineLarge READ headlineLarge CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *headlineMedium READ headlineMedium CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *headlineSmall READ headlineSmall CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *titleLarge READ titleLarge CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *titleMedium READ titleMedium CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *titleSmall READ titleSmall CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *bodyLarge READ bodyLarge CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *bodyMedium READ bodyMedium CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *bodySmall READ bodySmall CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *labelLarge READ labelLarge CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *labelMedium READ labelMedium CONSTANT FINAL)
    Q_PROPERTY(TypeStyle *labelSmall READ labelSmall CONSTANT FINAL)

  public:
    static Typography *instance();
    static Typography *create(QQmlEngine *, QJSEngine *);
    TypeStyle *displayLarge() { return &m_displayLarge; }
    TypeStyle *displayMedium() { return &m_displayMedium; }
    TypeStyle *displaySmall() { return &m_displaySmall; }
    TypeStyle *headlineLarge() { return &m_headlineLarge; }
    TypeStyle *headlineMedium() { return &m_headlineMedium; }
    TypeStyle *headlineSmall() { return &m_headlineSmall; }
    TypeStyle *titleLarge() { return &m_titleLarge; }
    TypeStyle *titleMedium() { return &m_titleMedium; }
    TypeStyle *titleSmall() { return &m_titleSmall; }
    TypeStyle *bodyLarge() { return &m_bodyLarge; }
    TypeStyle *bodyMedium() { return &m_bodyMedium; }
    TypeStyle *bodySmall() { return &m_bodySmall; }
    TypeStyle *labelLarge() { return &m_labelLarge; }
    TypeStyle *labelMedium() { return &m_labelMedium; }
    TypeStyle *labelSmall() { return &m_labelSmall; }

  private:
    Typography() = default;
    TypeStyle m_displayLarge{57, 64, QFont::Normal, -0.25, this};
    TypeStyle m_displayMedium{45, 52, QFont::Normal, 0, this};
    TypeStyle m_displaySmall{36, 44, QFont::Normal, 0, this};
    TypeStyle m_headlineLarge{32, 40, QFont::Normal, 0, this};
    TypeStyle m_headlineMedium{28, 36, QFont::Normal, 0, this};
    TypeStyle m_headlineSmall{24, 32, QFont::Normal, 0, this};
    TypeStyle m_titleLarge{22, 28, QFont::Normal, 0, this};
    TypeStyle m_titleMedium{16, 24, QFont::Medium, 0.15, this};
    TypeStyle m_titleSmall{14, 20, QFont::Medium, 0.1, this};
    TypeStyle m_bodyLarge{16, 24, QFont::Normal, 0.5, this};
    TypeStyle m_bodyMedium{14, 20, QFont::Normal, 0.25, this};
    TypeStyle m_bodySmall{12, 16, QFont::Normal, 0.4, this};
    TypeStyle m_labelLarge{14, 20, QFont::Medium, 0.1, this};
    TypeStyle m_labelMedium{12, 16, QFont::Medium, 0.5, this};
    TypeStyle m_labelSmall{11, 16, QFont::Medium, 0.5, this};
};

} // namespace md3e
