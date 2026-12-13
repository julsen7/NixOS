import QtQuick
import QtQuick.Shapes
import qs.config

// Concave corner where a panel meets the screen frame (like caelestia).
// Unflipped: the panel is to the left of the corner and the frame above it.
// flipX mirrors that to the right, flipY puts the frame below.
Item {
    id: root

    property real radius: Theme.frameRadius
    property bool flipX: false
    property bool flipY: false
    property color color: Theme.surface

    function px(x: real): real { return flipX ? radius - x : x; }
    function py(y: real): real { return flipY ? radius - y : y; }

    width: radius
    height: radius
    visible: radius > 0.5

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // One pixel of overlap into panel and frame hides the seam.
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.color
            startX: root.px(-1); startY: root.py(-1)
            PathLine { x: root.px(root.radius); y: root.py(-1) }
            PathLine { x: root.px(root.radius); y: root.py(0) }
            PathArc {
                x: root.px(0); y: root.py(root.radius)
                radiusX: root.radius; radiusY: root.radius
                direction: root.flipX !== root.flipY ? PathArc.Clockwise : PathArc.Counterclockwise
            }
            PathLine { x: root.px(-1); y: root.py(root.radius) }
            PathLine { x: root.px(-1); y: root.py(-1) }
        }
    }
}
