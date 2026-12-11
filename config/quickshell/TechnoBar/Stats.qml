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
        id: cpuProc
        command: ["sh", "-c", "head -n1 /proc/stat"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim().split(/\s+/).slice(1).map(Number);
                const idle = p[3] + p[4];
                const total = p.reduce((a, b) => a + b, 0);
                if (root.prevTotal > 0) {
                    const dt = total - root.prevTotal;
                    const di = idle - root.prevIdle;
                    root.cpu = dt > 0 ? Math.round(100 * (dt - di) / dt) : 0;
                }
                root.prevTotal = total;
                root.prevIdle = idle;
            }
        }
    }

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
            cpuProc.running = true;
            memProc.running = true;
        }
    }
}
