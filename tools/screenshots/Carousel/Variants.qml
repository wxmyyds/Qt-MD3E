pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    id: scene
    width: 512
    height: 444

    Component {
        id: tile
        Item {
            id: card
            readonly property int number: parent.itemIndex
            readonly property rect mask: parent.carouselItemDrawInfo.maskRect
            Rectangle {
                id: tileSurface
                x: card.mask.x
                width: card.mask.width
                height: card.height
                color: [Theme.colors.primaryContainer, Theme.colors.secondaryContainer, Theme.colors.tertiaryContainer][card.number % 3]
                radius: Appearance.carousel.radius
            }
            Text {
                anchors.centerIn: parent
                text: String(card.number + 1).padStart(2, "0")
                color: Appearance.contentColorFor(tileSurface.color)
                font.family: Typography.titleLarge.family
                font.pixelSize: Typography.titleLarge.pixelSize
            }
        }
    }
    Column {
        anchors.centerIn: parent
        spacing: 20
        M.HorizontalMultiBrowseCarousel {
            width: 464; height: 116
            state: M.CarouselState { itemCount: 8 }
            preferredItemWidth: 166
            itemSpacing: 8
            content: tile
        }
        M.HorizontalUncontainedCarousel {
            width: 464; height: 116
            state: M.CarouselState { itemCount: 8 }
            itemWidth: 130
            itemSpacing: 8
            content: tile
        }
        M.HorizontalCenteredHeroCarousel {
            width: 464; height: 116
            state: M.CarouselState { itemCount: 8; initialItem: 1 }
            itemSpacing: 8
            content: tile
        }
    }
}
