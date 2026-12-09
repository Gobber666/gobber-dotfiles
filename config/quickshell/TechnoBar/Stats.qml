pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root
    property int cpu: 0
    property int mem: 0
    property real prevTotal: 0
    property real prevIdle: 0

    Process {
        id: memProc
        command: ["sh", "-c", "free | awk '/Mem:/ {printf \"%d\", $3/$2*100}'"]
        stdout: StdioCollector {
            onStreamFinished: root.mem = parseInt(text) || 0
        }
    }

    Timer {
        interval: 1500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            memProc.running = true;
        }
    }
}
