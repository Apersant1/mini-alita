import QtQuick
import QtTest
import "../overlay/ui" as Overlay
TestCase {
    name: "Placement"
    QtObject {
        id: prefs
        property real zoom: 1
        property bool rightCorner: true
        property string positions: "{}"
        function sync() {}
    }
    Overlay.Placement {
        id: pos
        settings: prefs
        screenWidth: 1920
        screenHeight: 1080
        output: "A"
    }
    function test_move() {
        compare(pos.left, 1832)
        compare(pos.top, 926)
        pos.move(2, 3)
        verify(!pos.dragging)
        pos.move(-500, -400)
        pos.save(false)
        compare(pos.left, 1332)
        compare(pos.top, 526)
        pos.output = "B"
        compare(pos.left, 1832)
        pos.output = "A"
        compare(pos.left, 1332)
        prefs.zoom = 1.5
        pos.move(9000, 9000)
        pos.save(false)
        compare(pos.left + pos.width, 1920)
        compare(pos.top + pos.height, 1080)
        pos.save(true)
        compare(pos.top + pos.height, 1056)
    }
}
