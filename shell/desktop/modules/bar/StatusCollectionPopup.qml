import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import qs.desktop.modules.common
import qs.desktop.modules.dock
import "../../../shared/qml/i18n"
import "../../../Kos/Ui"
import "StatusCollection.mjs" as StatusCollection

AnimatedPopupWindow {
    id: popup
    required property var coordinator
    required property Item anchorItem
    property bool dockHosted: false
    property string dockEdge: "bottom"
    readonly property var targetScreen: popup.anchorItem ? (popup.anchorItem.QsWindow.window?.screen ?? ScreenLifecycle.activeScreen) : ScreenLifecycle.activeScreen
    readonly property var layoutMetrics: StatusCollection.popupGeometry(coordinator.previewCollectionKeys.length,
        (targetScreen?.height ?? 900) - 120)
    readonly property alias grid: collectionGrid
    requestedOpen: coordinator.collectionExpanded
    readonly property var movableKeys: (coordinator.orderedKeys || [])
        .filter(k => k && k !== "cell:controlcenter" && k.indexOf("tray:#") !== 0)
    readonly property int managerHeight: movableKeys.length > 0 ? managerBlock.implicitHeight + 18 : 32
    function shortLabel(key) {
        let s = String(key || "")
        if (s.indexOf("tray:") === 0) s = s.slice(5)
        else if (s.indexOf("cell:") === 0) s = s.slice(5)
        s = s.replace(/#\d+$/, "").replace(/_status_icon_\d+$/i, "").replace(/_/g, " ")
        return s.length > 16 ? s.slice(0, 15) + "…" : (s.charAt(0).toUpperCase() + s.slice(1))
    }
    implicitWidth: 300
    implicitHeight: layoutMetrics.padding * 2 + layoutMetrics.viewportHeight + managerHeight
    color: "transparent"
    // Native DnD owns its pointer grab; opening the destination must not
    // acquire keyboard focus or scale the drop coordinates beneath it.
    grabFocus: interactive && coordinator.draggedKey === ""
    contentItem.scale: 1
    motionOrigin: !dockHosted ? Item.Top
        : dockEdge === "left" ? Item.Left
        : dockEdge === "right" ? Item.Right : Item.Bottom
    PopupAnchorBinding { popupAnchor: popup.anchor; sourceItem: popup.anchorItem }
    anchor {
        edges: !popup.dockHosted ? Edges.Bottom
            : popup.dockEdge === "left" ? Edges.Right
            : popup.dockEdge === "right" ? Edges.Left : Edges.Top
        gravity: !popup.dockHosted ? Edges.Bottom
            : popup.dockEdge === "left" ? Edges.Right
            : popup.dockEdge === "right" ? Edges.Left : Edges.Top
        adjustment: PopupAdjustment.Slide
        margins.top: popup.dockHosted && popup.dockEdge === "bottom" ? -8 : 0
        margins.bottom: popup.dockHosted ? 0 : -8
        margins.left: popup.dockHosted && popup.dockEdge === "right" ? -8 : 0
        margins.right: popup.dockHosted && popup.dockEdge === "left" ? -8 : 0
    }
    onClosed: coordinator.closeCollection()
    BackgroundEffect.blurRegion: popup.visible && popup.revealProgress > 0
        && AppearanceTokens.surface.usesKwinBlur ? surface.blurRegion : null

    LiquidGlassPanel {
        id: surface
        anchors.fill: parent
        radius: 16
        cornerExponent: 2.35
        baseColor: ThemeService.backgroundColor
        surfaceOpacity: 0.98
        scrimEnabled: AppearanceTokens.surface.usesBackdrop
        scrimLevel: AppearanceTokens.bar.popupScrimLevel
    }
    Flickable {
        id: viewport
        x: popup.layoutMetrics.padding
        y: popup.layoutMetrics.padding
        width: popup.width - 2 * x
        height: popup.layoutMetrics.viewportHeight
        contentWidth: width
        contentHeight: popup.layoutMetrics.contentHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height && popup.coordinator.draggedKey === ""
        onVisibleChanged: if (visible) contentY = 0
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        Item {
            id: collectionGrid
            x: (viewport.width - popup.layoutMetrics.columns * popup.layoutMetrics.cellSize
                - (popup.layoutMetrics.columns - 1) * popup.layoutMetrics.spacing) / 2
            width: viewport.width - 2 * x
            height: popup.layoutMetrics.contentHeight
        }
        Text {
            anchors.fill: parent
            visible: popup.coordinator.previewCollectionKeys.length === 0
            text: I18n.tr("No icons in drawer yet")
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: ThemeService.foregroundColor
            opacity: 0.6
            font.pixelSize: 12
        }
        // DnD move events continue while this timer scrolls a tall collection.
        Timer {
            interval: 30
            repeat: true
            running: popup.coordinator.dragTarget === "collection"
                && popup.coordinator.dragScrollDirection !== 0
            onTriggered: viewport.contentY = Math.max(0, Math.min(viewport.contentHeight - viewport.height,
                viewport.contentY + popup.coordinator.dragScrollDirection * 8))
        }
        onContentYChanged: popup.coordinator.refreshCollectionDrop()
    }
    Column {
        id: managerBlock
        x: 12
        y: viewport.y + viewport.height + 6
        width: popup.width - 24
        spacing: 6

        Rectangle {
            width: parent.width
            height: 1
            color: ThemeService.foregroundColor
            opacity: 0.12
        }

        Text {
            width: parent.width
            text: I18n.tr("Click to hide in drawer / show on bar")
            horizontalAlignment: Text.AlignHCenter
            color: ThemeService.foregroundColor
            opacity: 0.62
            font.pixelSize: 10
        }

        Flow {
            width: parent.width
            spacing: 5
            Repeater {
                model: popup.movableKeys
                delegate: Rectangle {
                    required property string modelData
                    readonly property bool collected: SysTrayOrderService.isCollected(modelData)
                    width: chipLabel.implicitWidth + 16
                    height: 22
                    radius: 11
                    color: collected
                        ? Qt.rgba(0.796, 0.651, 0.969, chipMouse.containsMouse ? 0.34 : 0.24)
                        : Qt.rgba(1, 1, 1, chipMouse.containsMouse ? 0.16 : 0.08)
                    border.width: 1
                    border.color: collected
                        ? Qt.rgba(0.796, 0.651, 0.969, 0.72)
                        : Qt.rgba(1, 1, 1, 0.14)
                    Text {
                        id: chipLabel
                        anchors.centerIn: parent
                        text: (parent.collected ? "‹ " : "› ") + popup.shortLabel(parent.modelData)
                        color: ThemeService.foregroundColor
                        font.pixelSize: 10
                        font.weight: parent.collected ? Font.DemiBold : Font.Normal
                    }
                    MouseArea {
                        id: chipMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: SysTrayOrderService.toggleCollected(parent.modelData)
                    }
                }
            }
        }
    }
    StatusCollectionDropArea {
        id: popupDropArea
        anchors.fill: parent
        coordinator: popup.coordinator
        section: "collection"
        z: 100
    }
}
