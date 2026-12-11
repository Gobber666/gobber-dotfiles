import Quickshell
import Quickshell.Hyprland
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

PanelWindow {
    id: win
    required property var modelData
    screen: modelData

    anchors { top: true; left: true; right: true }
    margins { top: 0; left: 0; right: 0 }
    implicitHeight: Theme.barTop + Theme.barHeight + Theme.glowPad
    exclusiveZone: Theme.barTop + Theme.barHeight
    color: "transparent"
    mask: Region { item: frame }     // clicks in the glow margin fall through

    // ── audio ──
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property int vol: sink?.audio ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool muted: sink?.audio?.muted ?? false

    // ── bluetooth ──
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property bool btOn: bt?.enabled ?? false
    readonly property var btDevices: bt ? bt.devices.values.filter(d => d.connected) : []

    BtPanel {
        id: btPanel
        adapter: win.bt
        parentWindow: win
    }

    SystemClock { id: clock; precision: SystemClock.Seconds }

    component Label: Text {
        color: Theme.cyan
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.bold: true
        font.letterSpacing: 1
        renderType: Text.NativeRendering
    }

    // ── edge glow (pulses like a slow heartbeat) ──
    Item {
        id: glow
        anchors.fill: parent
        anchors.leftMargin: Theme.barSide
        anchors.rightMargin: Theme.barSide
        anchors.topMargin: Theme.barTop
        anchors.bottomMargin: Theme.glowPad
        property real pulse: 1.0
        opacity: pulse
        SequentialAnimation on pulse {
            loops: Animation.Infinite
            PauseAnimation  { duration: 600 }                                        // glowing
            NumberAnimation { to: 0.0; duration: 1100; easing.type: Easing.InOutSine } // fade out
            PauseAnimation  { duration: 500 }                                        // dark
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
            opacity: 1.0
            layer.enabled: true
            layer.effect: MultiEffect { blurEnabled: true; blur: 0.7; blurMax: 16 }
        }
        // hot core hugging the edge
        Rectangle {
            anchors.fill: parent
            color: Theme.cyan
            opacity: 1.0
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
        anchors.topMargin: Theme.barTop
        anchors.bottomMargin: Theme.glowPad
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

        // ── left: logo + workspaces ──
        RowLayout {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12

            Label {
                text: "◢◤ NODE//01"
                font.pixelSize: Theme.fontSize + 1
            }

            Rectangle { width: 1; height: 16; color: Theme.dim }

            Row {
                spacing: 4
                Repeater {
                    model: Hyprland.workspaces
                    delegate: Rectangle {
                        required property var modelData
                        visible: modelData.id > 0
                        width: 24; height: 22
                        color: modelData.focused ? Theme.cyan : Theme.panel
                        border.color: modelData.focused ? Theme.cyan : Theme.faint
                        border.width: 1

                        Label {
                            anchors.centerIn: parent
                            text: modelData.id
                            color: modelData.focused ? Theme.bg
                                 : modelData.active ? Theme.cyan : Theme.dim
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: modelData.activate()
                        }
                    }
                }
            }
        }

        // ── center: active window ──
        Row {
            anchors.centerIn: parent
            spacing: 6

            Label {
                text: ">"
                color: Theme.dim
            }
            Label {
                width: Math.min(implicitWidth, 380)
                elide: Text.ElideRight
                text: (Hyprland.activeToplevel?.title ?? "").toUpperCase() || "IDLE"
            }
            Label {
                id: cursor
                text: "█"
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0; duration: 500 }
                    NumberAnimation { to: 1; duration: 500 }
                    PauseAnimation { duration: 100 }
                }
            }
        }

        // ── right: tray + stats + clock ──
        RowLayout {
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Row {
                spacing: 6
                Repeater {
                    model: SystemTray.items
                    delegate: MouseArea {
                        required property var modelData
                        width: 16; height: 16
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.LeftButton) modelData.activate();
                            else modelData.secondaryActivate();
                        }
                        Image {
                            anchors.fill: parent
                            source: modelData.icon
                            sourceSize: Qt.size(32, 32)
                        }
                    }
                }
            }

            Chip {
                id: btChip
                accent: win.btOn ? Theme.cyan : Theme.dim
                onClicked: btPanel.toggle(btChip)
                onRightClicked: if (win.bt) win.bt.enabled = !win.bt.enabled
                Label { text: "BT"; color: Theme.dim }
                Label {
                    Layout.maximumWidth: 110
                    elide: Text.ElideRight
                    text: !win.btOn ? "OFF"
                        : win.bt?.discovering ? "SCANNING"
                        : win.btDevices.length === 0 ? "ON"
                        : win.btDevices.length === 1 ? win.btDevices[0].name.toUpperCase()
                        : win.btDevices.length + " DEV"
                    color: win.btOn ? Theme.cyan : Theme.dim
                }
            }

            Chip {
                Label { text: "MEM"; color: Theme.dim }
                Meter { value: Stats.mem }
                Label { text: Stats.mem.toString().padStart(2, "0") + "%" }
            }

            Chip {
                accent: win.muted ? Theme.alert : Theme.cyan
                onClicked: if (win.sink?.audio) win.sink.audio.muted = !win.sink.audio.muted
                onScrolled: dy => {
                    if (!win.sink?.audio) return;
                    const v = win.sink.audio.volume + (dy > 0 ? 0.02 : -0.02);
                    win.sink.audio.volume = Math.max(0, Math.min(1, v));
                }
                Label { text: "VOL"; color: Theme.dim }
                Meter { value: win.muted ? 0 : win.vol }
                Label {
                    text: win.muted ? "MUTE" : win.vol.toString().padStart(2, "0") + "%"
                    color: win.muted ? Theme.alert : Theme.cyan
                }
            }

            Chip {
                Label { text: Qt.formatDateTime(clock.date, "dd.MM.yy"); color: Theme.dim }
                Label { text: Qt.formatDateTime(clock.date, "HH:mm:ss") }
            }
        }
    }
}
