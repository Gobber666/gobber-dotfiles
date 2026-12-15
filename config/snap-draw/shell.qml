import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
  PanelWindow {
    id: win
    screen: Quickshell.screens.find(s => s.name === Quickshell.env("SNAP_MON")) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "snap"
    color: "black"

    readonly property color cyan: "#00f0ff"
    readonly property string src: "file://" + Quickshell.env("SNAP_IMG")
    property string tool: "select"
    property color ink: cyan
    property int size: 4
    property var shapes: []
    property var live: null
    property rect sel: Qt.rect(0, 0, 0, 0)
    readonly property bool hasSel: sel.width > 4 && sel.height > 4
    readonly property var tools: [
      { id: "select", key: Qt.Key_S, label: "⛶ S" }, { id: "pen", key: Qt.Key_P, label: "✎ P" },
      { id: "mark", key: Qt.Key_H, label: "▍ H" },   { id: "line", key: Qt.Key_L, label: "╱ L" },
      { id: "arrow", key: Qt.Key_A, label: "➜ A" },  { id: "box", key: Qt.Key_R, label: "▭ R" },
      { id: "oval", key: Qt.Key_E, label: "◯ E" }
    ]

    function undo() { shapes = shapes.slice(0, -1); canvas.requestPaint() }

    function finish(toClipboard) {
      const scale = bg.implicitWidth / bg.width   // export at native resolution
      frame.grabToImage(result => {
        const stamp = Qt.formatDateTime(new Date(), "yyyyMMdd-HHmmss-zzz")
        const path = toClipboard ? Quickshell.env("SNAP_IMG") + ".out.png"
                                 : Quickshell.env("SNAP_DIR") + "/snap-" + stamp + ".png"
        if (!result.saveToFile(path)) { console.warn("save failed: " + path); return }
        if (toClipboard)
          Quickshell.execDetached(["sh", "-c", 'wl-copy -t image/png < "$1"', "sh", path])
        else
          Quickshell.execDetached(["notify-send", "Snap saved", path])
        Qt.quit()
      }, Qt.size(Math.round(frame.width * scale), Math.round(frame.height * scale)))
    }

    Image { id: bg; anchors.fill: parent; source: win.src; cache: false }
    Rectangle { anchors.fill: parent; color: "#99000a0f" }

    // Only this item gets exported: the selected area plus your drawings.
    Item {
      id: frame
      clip: true
      x: win.hasSel ? win.sel.x : 0
      y: win.hasSel ? win.sel.y : 0
      width: win.hasSel ? win.sel.width : bg.width
      height: win.hasSel ? win.sel.height : bg.height

      Image { x: -frame.x; y: -frame.y; width: bg.width; height: bg.height; source: win.src; cache: false }
      Canvas {
        id: canvas
        x: -frame.x; y: -frame.y; width: bg.width; height: bg.height
        onPaint: {
          const c = getContext("2d")
          c.reset()
          c.lineCap = "round"
          c.lineJoin = "round"
          for (const s of win.live ? win.shapes.concat([win.live]) : win.shapes) {
            const p = s.pts, a = p[0], b = p[p.length - 1]
            c.strokeStyle = s.color
            c.lineWidth = s.tool === "mark" ? s.size * 5 : s.size
            c.globalAlpha = s.tool === "mark" ? 0.35 : 1
            c.beginPath()
            if (s.tool === "box") c.rect(a.x, a.y, b.x - a.x, b.y - a.y)
            else if (s.tool === "oval")
              c.ellipse(Math.min(a.x, b.x), Math.min(a.y, b.y), Math.abs(b.x - a.x), Math.abs(b.y - a.y))
            else {
              c.moveTo(a.x, a.y)
              for (const q of p.slice(1)) c.lineTo(q.x, q.y)
              if (s.tool === "arrow") {
                const t = Math.atan2(b.y - a.y, b.x - a.x), h = 10 + s.size * 2
                for (const d of [-0.5, 0.5]) {
                  c.moveTo(b.x, b.y)
                  c.lineTo(b.x - h * Math.cos(t + d), b.y - h * Math.sin(t + d))
                }
              }
            }
            c.stroke()
          }
        }
      }
    }

    // Breathing cyan border with corner accents (not exported)
    Item {
      x: frame.x; y: frame.y; width: frame.width; height: frame.height
      SequentialAnimation on opacity {
        loops: Animation.Infinite
        NumberAnimation { to: 0.45; duration: 900; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: 900; easing.type: Easing.InOutSine }
      }
      Rectangle { anchors.fill: parent; anchors.margins: -3; color: "transparent"; border { width: 3; color: "#4000f0ff" } }
      Rectangle { anchors.fill: parent; color: "transparent"; border { width: 1; color: win.cyan } }
      Repeater {
        model: 4
        Item {
          required property int index
          x: index % 2 ? parent.width - 22 : 0
          y: index > 1 ? parent.height - 22 : 0
          width: 22; height: 22
          Rectangle { width: 22; height: 3; y: index > 1 ? 19 : 0; color: win.cyan }
          Rectangle { width: 3; height: 22; x: index % 2 ? 19 : 0; color: win.cyan }
        }
      }
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.CrossCursor
      property point start
      onPressed: m => {
        start = Qt.point(m.x, m.y)
        if (win.tool !== "select")
          win.live = { tool: win.tool, color: String(win.ink), size: win.size, pts: [start] }
      }
      onPositionChanged: m => {
        const p = Qt.point(Math.max(0, Math.min(m.x, width)), Math.max(0, Math.min(m.y, height)))
        if (win.tool === "select") {
          win.sel = Qt.rect(Math.min(start.x, p.x), Math.min(start.y, p.y),
                            Math.abs(p.x - start.x), Math.abs(p.y - start.y))
        } else if (win.live) {
          if (win.tool === "pen" || win.tool === "mark") win.live.pts.push(p)
          else win.live.pts = [start, p]
          canvas.requestPaint()
        }
      }
      onReleased: {
        if (win.tool === "select") { if (win.hasSel) win.tool = "pen" }
        else if (win.live && win.live.pts.length > 1) win.shapes = win.shapes.concat([win.live])
        win.live = null
        canvas.requestPaint()
      }
      onWheel: w => win.size = Math.max(1, Math.min(24, win.size + (w.angleDelta.y > 0 ? 1 : -1)))
    }

    component Btn: Rectangle {
      property alias text: label.text
      property bool active: false
      signal hit()
      width: Math.max(34, label.implicitWidth + 16); height: 34
      color: active ? win.cyan : area.containsMouse ? "#3300f0ff" : "transparent"
      border { width: 1; color: "#6600f0ff" }
      Text { id: label; anchors.centerIn: parent; color: parent.active ? "#02080a" : win.cyan; font { family: "monospace"; pixelSize: 14; bold: true } }
      MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: parent.hit() }
    }

    Rectangle {
      anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 32 }
      width: bar.width + 16; height: bar.height + 16
      color: "#ee02080a"
      border { width: 1; color: win.cyan }
      MouseArea { anchors.fill: parent }  // stop clicks drawing through the toolbar
      Row {
        id: bar
        anchors.centerIn: parent
        spacing: 4
        Repeater {
          model: win.tools
          Btn { required property var modelData; text: modelData.label; active: win.tool === modelData.id; onHit: win.tool = modelData.id }
        }
        Repeater {
          model: ["#00f0ff", "#ff2bd6", "#faff00", "#ffffff"]
          Rectangle {
            required property string modelData
            width: 26; height: 34; color: modelData
            border { width: Qt.colorEqual(win.ink, modelData) ? 4 : 0; color: "#006878" }
            MouseArea { anchors.fill: parent; onClicked: win.ink = parent.modelData }
          }
        }
        Btn { text: win.size + "px" }
        Btn { text: "↶"; onHit: win.undo() }
        Btn { text: "COPY"; onHit: win.finish(true) }
        Btn { text: "SAVE"; onHit: win.finish(false) }
        Btn { text: "✕"; onHit: Qt.quit() }
      }
    }

    Item {
      focus: true
      Keys.onPressed: e => {
        const ctrl = e.modifiers & Qt.ControlModifier
        if (e.key === Qt.Key_Escape) Qt.quit()
        else if (ctrl && e.key === Qt.Key_Z) win.undo()
        else if (ctrl && e.key === Qt.Key_S) win.finish(false)
        else if ((ctrl && e.key === Qt.Key_C) || e.key === Qt.Key_Return) win.finish(true)
        else if (!ctrl) { const t = win.tools.find(t => t.key === e.key); if (t) win.tool = t.id }
      }
    }
  }
}
