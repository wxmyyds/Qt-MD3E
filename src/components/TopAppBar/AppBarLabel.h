#pragma once

#include "../Badge/ComponentSlot.h"
#include <QFont>

namespace md3e {

class AppBarLabel : public ComponentSlot {
    Q_OBJECT
    QML_ANONYMOUS

  public:
    AppBarLabel(QQuickItem *parent, bool headline, bool multiline);
    void setStyle(QObject *style, qreal lineHeight, const QColor &ink, bool centered);
    qreal measure(qreal width);
    qreal baselineInset() const;
    void setExposed(bool exposed);

  signals:
    void metricsChanged();

  private slots:
    void textChanged();

  private:
    void loaded();
    void applyStyle();
    QFont m_font;
    qreal m_lineHeight = 0;
    bool m_centered = false;
    bool m_text = false;
    bool m_exposed = true;
    bool m_autoName = false;
    const bool m_headline;
    const bool m_multiline;
};

} // namespace md3e
