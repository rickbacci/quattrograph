import QtQuick
import qs.Ui
import "Quattrograph.js" as Curve

BarWidget {
  id: root
  moduleName: "richardb-quattrograph"

  // Cross-axis is the bar thickness. The mark keeps its slot along the bar
  // and stays on fixedEdge: left, or the top edge of a left or right bar.
  implicitWidth: root.vertical ? root.barSize : button.implicitWidth
  implicitHeight: root.vertical ? button.implicitHeight : root.barSize

  BarIconButton {
    id: button
    bar: root.bar
    width: implicitWidth
    height: implicitHeight
    x: root.vertical || root.fixedEdge === "center" ? (parent.width - width) / 2
       : root.fixedEdge === "end" ? parent.width - width : 0
    y: !root.vertical || root.fixedEdge === "center" ? (parent.height - height) / 2
       : root.fixedEdge === "end" ? parent.height - height : 0
    tooltipText: "Quattrograph"
    iconComponent: Component {
      Canvas {
        id: mark
        anchors.fill: parent
        antialiasing: true

        property color ink: button.foreground
        onInkChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
          var ctx = getContext("2d")
          ctx.clearRect(0, 0, width, height)
          if (width < 2 || height < 2)
            return
          var stroke = Math.max(1.35, Math.min(width, height) * 0.1)
          var extent = 4
          var scale = (Math.min(width, height) / 2 - stroke) / extent
          var cx = width / 2
          var cy = height / 2
          var steps = 64
          ctx.strokeStyle = mark.ink.toString()
          ctx.lineWidth = stroke
          ctx.lineJoin = "round"
          ctx.lineCap = "round"
          ctx.beginPath()
          for (var i = 0; i <= steps; i++) {
            var pt = Curve.curvePoint(4, 1, 1, (Math.PI * 2 * i) / steps, false)
            var x = cx + pt.x * scale
            var y = cy + pt.y * scale
            if (i === 0)
              ctx.moveTo(x, y)
            else
              ctx.lineTo(x, y)
          }
          ctx.closePath()
          ctx.stroke()
        }
      }
    }
    onPressed: function(buttonCode) {
      if (buttonCode !== Qt.LeftButton || !root.bar || !root.bar.shell)
        return
      root.bar.shell.toggle("richardb-quattrograph", "{}")
    }
  }
}
