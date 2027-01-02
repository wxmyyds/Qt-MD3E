#include "FieldControl.h"

#include "FieldDecoration.h"
#include "FieldEditor.h"
#include "../Button/ButtonStyle.h"
#include "../StateLayer/StateLayer.h"

#include <QFontMetricsF>
#include <limits>

namespace md3e {

void FieldControl::layoutItems()
{
    const auto inset = button::padding(contentPadding());
    const auto x = [this](qreal start, qreal size) { return m_rtl ? width() - start - size : start; };
    const auto positive = [](qreal n) { return qMax<qreal>(0, n); };
    auto *caption = m_slots[Label];
    auto *hint = m_slots[Placeholder];
    auto *helper = m_slots[SupportingText];
    caption->setProgress(m_values[Caption]);
    hint->setProgress(m_values[Hint]);
    const qreal t = caption->progress();
    const auto mix = [t](qreal start, qreal end) { return start + (end - start) * t; };
    const qreal line = qMax(metric("inputLineHeight"), QFontMetricsF(m_font).height());
    const qreal labelHeight = metric("labelLineHeight");
    const qreal iconSize = metric("iconSize"), edge = metric("iconEdgePadding");
    const qreal iconSpace = edge + iconSize + metric("iconGap");
    m_start = leadingIcon() ? iconSpace : inset.left();
    const qreal end = trailingIcon() ? iconSpace : inset.right();
    const qreal available = positive(width() - m_start - end);
    const qreal top = inside() ? inset.top() + labelHeight : cutout() ? metric("inputPadding") : inset.top();
    const qreal bottom = cutout() ? metric("inputPadding") : inset.bottom();
    const qreal boxY = above() ? labelHeight + metric("aboveLabelBottomPadding") : cutout() ? qRound(labelHeight / 2) : 0;
    m_rowOpacity = floating() ? qBound<qreal>(0, 2 * t - 0.5, 1) : 1;
    for (auto slot : {Prefix, Suffix}) {
        auto *host = m_slots[slot];
        host->applyStyle(m_font);
        const qreal w = host->implicitWidth();
        host->fit({w, line});
        host->setPosition({x(slot == Prefix ? m_start : width() - end - w, w), top});
        host->setOpacity(m_values[Affix] * m_rowOpacity);
    }
    const qreal before = prefix() ? m_slots[Prefix]->width() + metric("affixGap") : 0;
    const qreal after = suffix() ? m_slots[Suffix]->width() + metric("affixGap") : 0;
    const qreal w = positive(available - before - after);
    m_editor->setWidth(w);
    const int count = m_editor->lineCount();
    const auto limits = lineLimits().toMap();
    const int minLines = limits.value(QStringLiteral("minHeightInLines"), 1).toInt();
    const int maxLines = limits.value(QStringLiteral("maxHeightInLines"), std::numeric_limits<int>::max()).toInt();
    const int lines = single() ? 1 : qMax(minLines, qMin(maxLines, count));
    const qreal spacing = single() ? line : m_editor->contentHeight() / count;
    const qreal viewportHeight = lines * spacing;
    const qreal extra = positive(line - spacing);
    m_viewport->setPosition({x(m_start + before, w), top + extra / 2});
    m_viewport->setOpacity(m_rowOpacity);
    m_viewport->resizeEditor({w, viewportHeight}, single());
    hint->applyStyle(m_font);
    hint->setPosition({m_viewport->x(), top});
    hint->fit({w, line});
    hint->setOpacity(empty() ? hint->progress() * m_rowOpacity : 0);

    const qreal h = qMax(metric("minHeight"), top + viewportHeight + extra + bottom);
    m_box->setY(boxY);
    m_box->setSize({width(), h});
    const qreal target = metric("actionSize");
    const qreal offset = edge + (iconSize - target) / 2;
    for (auto slot : {LeadingIcon, TrailingIcon}) {
        auto *host = m_slots[slot];
        host->fit({target, target});
        host->setPosition({x(slot == LeadingIcon ? offset : width() - target - offset, target), (h - target) / 2});
        if (host->item() && !host->interactive() && host->item()->property("iconSize").isValid())
            host->item()->setProperty("iconSize", iconSize);
    }

    const qreal size = mix(m_font.pixelSize(), m_small.pixelSize());
    QFont font = t == 1 ? m_small : m_font;
    font.setPixelSize(qMax(1, qRound(size)));
    font.setWeight(QFont::Weight(qRound(mix(m_font.weight(), m_small.weight()))));
    font.setLetterSpacing(QFont::AbsoluteSpacing, mix(m_font.letterSpacing(), m_small.letterSpacing()));
    const qreal scale = size / font.pixelSize();
    caption->applyStyle(font);
    caption->fit({caption->implicitWidth(), mix(line, labelHeight)});
    caption->setScale(scale);
    const qreal labelWidth = caption->width() * scale;
    const auto origin = [&](bool minimized) {
        const qreal padding = metric("aboveLabelHorizontalPadding");
        const bool border = minimized && cutout();
        const qreal start = above() ? padding : border ? inset.left() : m_start;
        const qreal space = above() ? positive(width() - 2 * padding)
            : border ? positive(width() - inset.left() - inset.right()) : available;
        const int align = button::field(labelPosition(), minimized ? "minimizedAlignment" : "expandedAlignment").toInt();
        return start + (space - labelWidth) * (align == Qt::AlignRight ? 1 : align == Qt::AlignHCenter ? 0.5 : 0);
    };
    const qreal minimizedY = above() ? -boxY : cutout() ? -caption->height() * scale / 2 : inset.top();
    caption->setPosition({x(mix(origin(false), origin(true)), labelWidth),
                          mix((h - caption->height() * scale) / 2, minimizedY)});

    const qreal limit = positive(qMin(width(), h) / 2);
    const auto radii = shape();
    const auto corner = [&](const char *key, const char *physical) {
        auto radius = button::field(radii, key);
        if (!radius.isValid()) radius = button::field(radii, physical);
        return qBound<qreal>(0, radius.isValid() ? radius.toReal() : radii.toReal(), limit);
    };
    const button::Corners corners{
        corner(m_rtl ? "topEnd" : "topStart", "topLeft"), corner(m_rtl ? "topStart" : "topEnd", "topRight"),
        corner(m_rtl ? "bottomStart" : "bottomEnd", "bottomRight"), corner(m_rtl ? "bottomEnd" : "bottomStart", "bottomLeft")};
    m_fill->configure(m_box->size(), corners);
    if (m_stateLayer) {
        m_stateLayer->setSize(m_box->size());
        m_stateLayer->setTopLeftRadius(corners[0]);
        m_stateLayer->setTopRightRadius(corners[1]);
        m_stateLayer->setBottomRightRadius(corners[2]);
        m_stateLayer->setBottomLeftRadius(corners[3]);
        m_border->configure({width(), strokeThickness()});
        m_border->setY(h - strokeThickness());
    } else {
        const qreal progress = cutout() ? t : 0;
        const bool gap = progress > 0.01 && labelWidth > 0;
        const qreal padding = metric("cutoutPadding");
        m_border->setVisible(strokeThickness() > 0);
        m_border->configure(m_box->size(), corners, strokeThickness(), progress,
            gap ? qMax(corners[0], caption->x() - padding) : 0,
            gap ? qMin(width() - corners[1], caption->x() + labelWidth + padding) : 0);
    }
    const qreal pad = metric("supportingPadding"), gap = metric("supportingGap");
    helper->applyStyle(m_small);
    helper->setPosition({pad, boxY + h + gap});
    helper->fit({positive(width() - 2 * pad), qMax(labelHeight, helper->implicitHeight())});
    setImplicitHeight(boxY + h + (supportingText() ? gap + helper->height() : 0));
}

} // namespace md3e
