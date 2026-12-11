import Quickshell
import Quickshell.Hyprland
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts

// Dropdown panel: power, scan, and connect/pair/disconnect devices
PopupWindow {
    id: panel
    required property var adapter
    required property var parentWindow
    property real closedAt: 0

    anchor.window: parentWindow
    implicitWidth: 330
    implicitHeight: frame.implicitHeight
    color: "transparent"
    visible: false

    // connected first, then paired, then newly discovered
    readonly property var devices: adapter
        ? adapter.devices.values.slice().sort((a, b) => {
            const rank = d => d.connected ? 0 : d.paired ? 1 : 2;
            const r = rank(a) - rank(b);
            return r !== 0 ? r : (a.name || "").localeCompare(b.name || "");
        })
        : []

    function toggle(item) {
        if (Date.now() - closedAt < 250) return;   // click that just dismissed the grab
        if (visible) { visible = false; return; }
        const p = item.mapToItem(null, 0, 0);
        const x = Math.max(0, p.x + item.width - width);
        if (parentWindow.atTop) {
            anchor.gravity = Edges.Bottom | Edges.Right;                 // drops down
            anchor.rect = Qt.rect(x, Theme.barTop + Theme.barHeight + 6, 1, 1);
        } else {
            anchor.gravity = Edges.Top | Edges.Right;                    // opens upward
            anchor.rect = Qt.rect(x, Theme.glowPad - 6, 1, 1);
        }
        visible = true;
    }

    onVisibleChanged: if (!visible && adapter) adapter.discovering = false

    HyprlandFocusGrab {
        windows: [panel]
        active: panel.visible
        onCleared: {
            panel.closedAt = Date.now();
            panel.visible = false;
        }
    }

    component T: Text {
        color: Theme.cyan
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.bold: true
        font.letterSpacing: 1
        renderType: Text.NativeRendering
    }

    component Btn: Rectangle {
        id: btn
        property string label: ""
        property bool on: false
        signal clicked()
        implicitWidth: lbl.implicitWidth + 18
        implicitHeight: 22
        color: on ? Theme.cyan : (hover.containsMouse ? Theme.faint : Theme.panel)
        border.color: on ? Theme.cyan : Theme.dim
        border.width: 1
        T {
            id: lbl
            anchors.centerIn: parent
            text: btn.label
            color: btn.on ? Theme.bg : Theme.cyan
        }
        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            onClicked: btn.clicked()
        }
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        implicitHeight: col.implicitHeight + 24
        color: Theme.bg
        border.color: Theme.dim
        border.width: 1

        Rectangle {
            width: parent.width; height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.5; color: Theme.cyan }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        ColumnLayout {
            id: col
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            // header
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                T { text: "◢ BLUETOOTH"; font.pixelSize: Theme.fontSize + 1 }
                Item { Layout.fillWidth: true }
                Btn {
                    label: panel.adapter?.enabled ? "PWR:ON" : "PWR:OFF"
                    on: panel.adapter?.enabled ?? false
                    onClicked: if (panel.adapter) panel.adapter.enabled = !panel.adapter.enabled
                }
                Btn {
                    label: panel.adapter?.discovering ? "SCANNING" : "SCAN"
                    on: panel.adapter?.discovering ?? false
                    onClicked: if (panel.adapter && panel.adapter.enabled)
                        panel.adapter.discovering = !panel.adapter.discovering
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.faint }

            // status / empty states
            T {
                visible: !panel.adapter || !panel.adapter.enabled || panel.devices.length === 0
                color: Theme.dim
                text: !panel.adapter ? "NO ADAPTER FOUND"
                    : !panel.adapter.enabled ? "ADAPTER OFFLINE // PWR TO ENABLE"
                    : panel.adapter.discovering ? "SCANNING FOR DEVICES..."
                    : "NO DEVICES // PRESS SCAN"
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, 266)
                visible: panel.adapter?.enabled && panel.devices.length > 0
                clip: true
                spacing: 3
                boundsBehavior: Flickable.StopAtBounds
                model: panel.devices

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    readonly property var dev: modelData
                    property bool wantConnect: false
                    readonly property bool busy:
                        dev.state === BluetoothDeviceState.Connecting
                        || dev.state === BluetoothDeviceState.Disconnecting
                        || dev.pairing

                    width: ListView.view.width
                    height: 38
                    color: ma.containsMouse ? Theme.faint : Theme.panel
                    border.color: dev.connected ? Theme.cyan : Theme.faint
                    border.width: 1

                    // finish the pair -> trust -> connect chain
                    Connections {
                        target: row.dev
                        function onPairedChanged() {
                            if (row.wantConnect && row.dev.paired) {
                                row.wantConnect = false;
                                row.dev.trusted = true;
                                row.dev.connect();
                            }
                        }
                    }

                    Rectangle {
                        width: 2; height: parent.height
                        color: row.dev.connected ? Theme.cyan : row.dev.paired ? Theme.dim : Theme.faint
                    }

                    ColumnLayout {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1

                        T {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: (row.dev.name || row.dev.address).toUpperCase()
                            color: row.dev.connected ? Theme.cyan : row.dev.paired ? Theme.cyan : Theme.dim
                        }
                        RowLayout {
                            spacing: 8
                            T {
                                font.pixelSize: Theme.fontSize - 2
                                color: row.busy ? Theme.cyan : Theme.dim
                                text: row.dev.state === BluetoothDeviceState.Connecting ? "CONNECTING..."
                                    : row.dev.state === BluetoothDeviceState.Disconnecting ? "DISCONNECTING..."
                                    : row.dev.pairing ? "PAIRING..."
                                    : row.dev.connected ? "CONNECTED"
                                    : row.dev.paired ? "PAIRED"
                                    : "NEW"
                            }
                            T {
                                visible: row.dev.batteryAvailable
                                font.pixelSize: Theme.fontSize - 2
                                text: "BAT " + Math.round(row.dev.battery * 100) + "%"
                            }
                        }
                    }

                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton) {
                                if (row.dev.paired) row.dev.forget();
                                return;
                            }
                            if (row.busy) return;
                            if (row.dev.connected) row.dev.disconnect();
                            else if (row.dev.paired) row.dev.connect();
                            else { row.wantConnect = true; row.dev.pair(); }
                        }
                    }
                }
            }
        }
    }
}
