import QtQuick
import QtTest
import "../overlay/ui" as Overlay

TestCase {
    name: "Controls"
    when: windowShown
    visible: true
    width: 320
    height: 475
    QtObject {
        id: prefs
        property bool night: true
        property bool music: true
        property bool rhythm: false
        property bool speech: true
        property bool quiet: false
        property real zoom: 1
        property int writes: 0
        function sync() { writes++ }
    }
    Overlay.ControlCard { id: card; settings: prefs; summary: "На связи"; runningCount: 2 }
    SignalSpy { id: closeSpy; target: card; signalName: "closeRequested" }
    SignalSpy { id: resetSpy; target: card; signalName: "resetRequested" }
    SignalSpy { id: previewSpy; target: card; signalName: "previewRequested" }
    function init() {
        prefs.quiet = false
        prefs.writes = 0
        previewSpy.clear()
    }
    function test_switches() {
        for (const y of [138, 178, 218, 252, 286])
            mouseClick(card, 180, y)
        compare(prefs.writes, 5)
        verify(!prefs.music && prefs.rhythm && !prefs.speech && !prefs.night && prefs.quiet)
        mouseClick(card, 264, 31)
        compare(closeSpy.count, 1)
    }
    function test_zoom() {
        for (let i = 0; i < 6; ++i) mouseClick(card, 258, 91)
        compare(prefs.zoom, 1.5)
        for (let j = 0; j < 8; ++j) mouseClick(card, 152, 91)
        compare(prefs.zoom, 0.75)
        compare(prefs.writes, 10)
    }
    function test_previews() {
        const names = ["dance", "coffee", "typing", "think"]
        for (let i = 0; i < 4; ++i) {
            mouseClick(card, 44 + 69 * i, 351)
            compare(previewSpy.signalArguments[i][0], names[i])
        }
        prefs.quiet = true
        mouseClick(card, 44, 351)
        compare(previewSpy.count, 4)
        mouseClick(card, 148, 404)
        compare(resetSpy.count, 1)
    }
}
