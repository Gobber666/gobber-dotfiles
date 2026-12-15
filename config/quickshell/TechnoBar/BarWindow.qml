import Quickshell
import QtQuick
import QtQuick.Effects

// Shared bar shell: transparent window + pulsing edge glow + framed bar.
// Anything declared inside a BarWindow ends up inside the frame.
PanelWindow {
    id: win
    property bool atTop: true
    default property alias content: frame.data

    // gap to the screen edge on the bar's own side, glow room on the other
    readonly property int gapTop:    atTop ? Theme.barTop : Theme.glowPad
    readonly property int gapBottom: atTop ? Theme.glowPad : Theme.barTop

    anchors { top: win.atTop; bottom: !win.atTop; left: true; right: true }
    implicitHeight: Theme.barTop + Theme.barHeight + Theme.glowPad
    exclusiveZone: Theme.barTop + Theme.barHeight
    color: "transparent"
    mask: Region { item: frame }     // clicks in the glow margin fall through

    // ── edge glow (fades fully on and off) ──
    Item {
        id: glow
        anchors.fill: parent
        anchors.leftMargin: Theme.barSide
        anchors.rightMargin: Theme.barSide
        anchors.topMargin: win.gapTop
        anchors.bottomMargin: win.gapBottom
        property real pulse: 1.0
        opacity: pulse
        SequentialAnimation on pulse {
            loops: Animation.Infinite
            PauseAnimation  { duration: 600 }                                          // glowing
            NumberAnimation { to: 0.0; duration: 1100; easing.type: Easing.InOutSine } // fade out
            PauseAnimation  { duration: 500 }                                          // dark
            NumberAnimation { to: 1.0; duration: 1100; easing.type: Easing.InOutSine } // fade in
        }

        // wide halo
        Rectangle {
            anchors.fill: parent
            color: Theme.cyan
            opacity: 0.7
            layer.enabled: true
            layer.effect: MultiEffect { blurEnabled: true; blur: 1.0; blurMax: 28 }
        }
        // mid halo
        Rectangle {
            anchors.fill: parent
            color: Theme.cyan
            layer.enabled: true
            layer.effect: MultiEffect { blurEnabled: true; blur: 0.7; blurMax: 16 }
        }
        // hot core hugging the edge
        Rectangle {
            anchors.fill: parent
            color: Theme.cyan
            layer.enabled: true
            layer.effect: MultiEffect { blurEnabled: true; blur: 0.4; blurMax: 8 }
        }
    }

    // ── frame ──
    Rectangle {
        id: frame
        anchors.fill: parent
        anchors.leftMargin: Theme.barSide
        anchors.rightMargin: Theme.barSide
        anchors.topMargin: win.gapTop
        anchors.bottomMargin: win.gapBottom
        color: Theme.bg
        border.color: Qt.tint(Theme.dim, Qt.rgba(0, 0.94, 1, glow.pulse))
        border.width: 1

        // inner edge glow (lit from the border inward), fades with the pulse
        Item {
            anchors.fill: parent
            opacity: glow.pulse
            Rectangle {   // top
                width: parent.width; height: 9
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(0, 0.94, 1, 0.45) }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0.94, 1, 0.0) }
                }
            }
            Rectangle {   // bottom
                y: parent.height - height
                width: parent.width; height: 9
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(0, 0.94, 1, 0.0) }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0.94, 1, 0.45) }
                }
            }
            Rectangle {   // left
                width: 14; height: parent.height
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Qt.rgba(0, 0.94, 1, 0.4) }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0.94, 1, 0.0) }
                }
            }
            Rectangle {   // right
                x: parent.width - width
                width: 14; height: parent.height
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Qt.rgba(0, 0.94, 1, 0.0) }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0.94, 1, 0.4) }
                }
            }
        }

        // glowing top edge
        Rectangle {
            width: parent.width; height: 1
            opacity: glow.pulse
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.5; color: Theme.cyan }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        // corner brackets
        Repeater {
            model: [{ cx: 0, cy: 0 }, { cx: 1, cy: 0 }, { cx: 0, cy: 1 }, { cx: 1, cy: 1 }]
            delegate: Item {
                required property var modelData
                width: 10; height: 10
                x: modelData.cx ? frame.width - width : 0
                y: modelData.cy ? frame.height - height : 0
                Rectangle {
                    width: parent.width; height: 2; color: Theme.cyan
                    y: modelData.cy ? parent.height - 2 : 0
                }
                Rectangle {
                    width: 2; height: parent.height; color: Theme.cyan
                    x: modelData.cx ? parent.width - 2 : 0
                }
            }
        }
    }
}
