//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Dark
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property color cyan: "#00f0ff"
    readonly property color dim: "#0a5c66"
    readonly property color bg: "#f005090c"
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property string terminal: "kitty"   // used for terminal apps

    property bool open: false
    property string query: ""
    property var results: {
        const q = query.trim().toLowerCase();
        const score = e => {
            const n = e.name.toLowerCase();
            if (n.startsWith(q)) return 0;
            if (n.includes(q)) return 1;
            const extra = [e.genericName, e.comment, ...(e.keywords || [])].join(" ").toLowerCase();
            return extra.includes(q) ? 2 : 3;
        };
        return [...DesktopEntries.applications.values]
            .filter(e => !e.noDisplay && score(e) < 3)
            .sort((a, b) => score(a) - score(b) || a.name.localeCompare(b.name));
    }

    function toggle() {
        query = "";
        open = !open;
    }

    function launch(entry) {
        if (!entry) return;
        if (entry.runInTerminal)
            Quickshell.execDetached([terminal, "-e", ...entry.command]);
        else
            entry.execute();
        open = false;
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.toggle(); }
    }

    LazyLoader {
        active: root.open

        PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "#99000000"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.namespace: "techno-launcher"

            MouseArea { anchors.fill: parent; onClicked: root.open = false }

            // breathing glow
            RectangularShadow {
                anchors.fill: panel
                color: root.cyan
                blur: 40
                spread: 2
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.25; to: 0.8; duration: 1400; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.8; to: 0.25; duration: 1400; easing.type: Easing.InOutSine }
                }
            }

            Rectangle {
                id: panel
                anchors.centerIn: parent
                width: 560
                height: 520
                color: root.bg
                border { color: root.cyan; width: 1 }

                MouseArea { anchors.fill: parent }   // swallow clicks

                // corner accents
                Repeater {
                    model: 4
                    Item {
                        required property int index
                        readonly property bool onRight: index % 2 === 1
                        readonly property bool onBottom: index > 1
                        x: onRight ? panel.width - 22 + 6 : -6
                        y: onBottom ? panel.height - 22 + 6 : -6
                        width: 22; height: 22
                        Rectangle { width: 22; height: 3; color: root.cyan; y: parent.onBottom ? 19 : 0 }
                        Rectangle { width: 3; height: 22; color: root.cyan; x: parent.onRight ? 19 : 0 }
                    }
                }

                Column {
                    anchors { fill: parent; margins: 20 }
                    spacing: 12

                    Text {
                        text: "// LAUNCH_SEQUENCE  39"
                        color: root.cyan
                        font { family: root.mono; pixelSize: 12; letterSpacing: 2 }
                    }

                    Rectangle {
                        width: parent.width; height: 44
                        color: "#1000f0ff"
                        border.color: root.dim

                        Text {
                            x: 12; anchors.verticalCenter: parent.verticalCenter
                            text: "🌐"; color: root.cyan
                            font { family: root.mono; pixelSize: 16; bold: true }
                        }
                        TextInput {
                            id: input
                            anchors { fill: parent; leftMargin: 44; rightMargin: 12 }
                            verticalAlignment: TextInput.AlignVCenter
                            color: "#e0fdff"
                            selectionColor: root.dim
                            font { family: root.mono; pixelSize: 16 }
                            clip: true
                            focus: true
                            Component.onCompleted: forceActiveFocus()
                            onTextChanged: { root.query = text; list.currentIndex = 0; }
                            onAccepted: root.launch(root.results[list.currentIndex])
                            Keys.onEscapePressed: root.open = false
                            Keys.onDownPressed: list.incrementCurrentIndex()
                            Keys.onUpPressed: list.decrementCurrentIndex()
                            Keys.onTabPressed: list.incrementCurrentIndex()
                        }
                    }

                    ListView {
                        id: list
                        width: parent.width
                        height: parent.height - y
                        clip: true
                        spacing: 2
                        model: root.results
                        highlightMoveDuration: 80
                        keyNavigationWraps: true

                        delegate: Rectangle {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property bool selected: ListView.isCurrentItem
                            width: list.width; height: 44
                            color: selected ? "#2600f0ff" : "transparent"

                            Rectangle { width: 3; height: parent.height; color: root.cyan; visible: row.selected }
                            Image {
                                x: 14; anchors.verticalCenter: parent.verticalCenter
                                width: 28; height: 28
                                sourceSize: Qt.size(56, 56)
                                source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                            }
                            Text {
                                x: 56; width: parent.width - 68
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.modelData.name
                                elide: Text.ElideRight
                                color: row.selected ? root.cyan : "#9fc9ce"
                                font { family: root.mono; pixelSize: 14 }
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onPositionChanged: list.currentIndex = row.index
                                onClicked: root.launch(row.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
