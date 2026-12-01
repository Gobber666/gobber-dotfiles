import Quickshell
import Quickshell.Hyprland
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: win
    required property var modelData
    screen: modelData

    anchors { top: true; left: true; right: true }
    margins { top: 6; left: 8; right: 8 }
    implicitHeight: Theme.barHeight
    color: "transparent"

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

    // ── frame ──
    Rectangle {
        id: frame
        anchors.fill: parent
        color: Theme.bg
        border.color: Theme.dim
        border.width: 1

        // glowing top edge
        Rectangle {
            width: parent.width; height: 1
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
                width: Math.min(implicitWidth, 200)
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
