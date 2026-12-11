pragma Singleton
import Quickshell
import QtQuick

Singleton {
    // ── cyan / black palette ──
    readonly property color bg:      "#05080a"
    readonly property color panel:   "#0a1316"
    readonly property color faint:   "#0c2c31"
    readonly property color dim:     "#0d7f88"
    readonly property color cyan:    "#00f0ff"
    readonly property color alert:   "#00f0ff"   // only used for critical load / mute

    readonly property string font:   "JetBrains Mono"
    readonly property int fontSize:  11
    readonly property int barHeight: 36
    readonly property int barTop:    6    // original gap above the bar
    readonly property int barSide:   8    // original gap left/right of the bar
    readonly property int glowPad:   14   // transparent room below the bar for the glow
}
