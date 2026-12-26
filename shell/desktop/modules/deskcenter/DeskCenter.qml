import Quickshell
import QtQuick
import qs.desktop.modules.common
import qs.desktop.modules.wallpaper

// A desktop surface is intentionally independent from application windows.
// ScreenLifecycle temporarily hides it while KWin has no real output.
Scope {
    id: root

    // Desktop files and context menus exist independently on every usable
    // output. DeskCenterWindow itself keeps widgets restricted to the elected
    // primary screen.
    Variants {
        model: ScreenLifecycle.usableScreens

        delegate: Component {
            Scope {
                id: outputScope
                required property var modelData

                // Keep this surface mapped before the widget surface. Both use
                // the Bottom layer so Plasma cannot cover the wallpaper.
                Loader {
                    id: wallpaperLoader
                    active: ScreenLifecycle.outputAvailable
                        && (WallpaperPreviewService.active || WallpaperService.takeoverEnabled || SpatialWallpaperService.ready)
                    sourceComponent: Component {
                        SpatialWallpaperWindow {
                            screen: outputScope.modelData
                            visible: wallpaperLoader.active
                            pointerX: WallpaperPreviewService.active
                                ? (previewLoader.item?.depthPointerX ?? 0) : widgetWindow.depthPointerX
                            pointerY: WallpaperPreviewService.active
                                ? (previewLoader.item?.depthPointerY ?? 0) : widgetWindow.depthPointerY
                        }
                    }
                }

                DeskCenterWindow {
                    id: widgetWindow
                    screen: outputScope.modelData
                    visible: ScreenLifecycle.outputAvailable
                    spatialWallpaperActive: wallpaperLoader.item?.active ?? false
                }

                Loader {
                    active: ScreenLifecycle.outputAvailable && ThemeWallpaperService.active
                    sourceComponent: Component {
                        ThemeForegroundWindow {
                            screen: outputScope.modelData
                        }
                    }
                }

                // Map after the ordinary desktop surfaces so the transient
                // scene covers every QML surface on this output.
                Loader {
                    active: ScreenLifecycle.outputAvailable && !WallpaperPreviewService.active
                        && outputScope.modelData === ScreenLifecycle.activeScreen
                        && (SpatialWallpaperService.preparationRequested || SpatialWallpaperService.errorMessage.length > 0)
                    sourceComponent: Component {
                        SpatialPreparationWindow {
                            screen: outputScope.modelData
                            visible: true
                        }
                    }
                }

                Loader {
                    id: previewLoader
                    active: ScreenLifecycle.outputAvailable && WallpaperPreviewService.active
                    sourceComponent: Component {
                        WallpaperPreviewBar {
                            screen: outputScope.modelData
                            visible: true
                        }
                    }
                }
            }
        }
    }
}
