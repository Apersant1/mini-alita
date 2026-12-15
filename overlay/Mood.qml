import QtQuick

Item {
    id: mood
    property int row: -1
    property int step: 0
    property int cycle: 0
    readonly property bool active: row >= 0
    readonly property var timings: [[140, 150, 145, 180], [250, 520, 960, 340], [420, 320, 920, 480]]
    readonly property var names: ["typing", "think", "coffee"]
    property bool instant: false
    opacity: active ? 1 : 0
    visible: opacity > 0
    Behavior on opacity {
        enabled: !mood.instant
        NumberAnimation { duration: 110; easing.type: Easing.InOutQuad }
    }

    function start(name: string): bool {
        const index = names.indexOf(name);
        if (index < 0)
            return false;
        step = cycle = 0;
        row = index;
        sheet.lastRow = row;
        clock.restart();
        return true;
    }

    function stop(): void {
        clock.stop();
        row = -1;
    }

    Timer {
        id: clock
        interval: mood.timings[mood.row]?.[mood.step] ?? 150
        repeat: true
        onTriggered: {
            if (mood.step < 3)
                mood.step++;
            else if (mood.row === 0 && ++mood.cycle < 6)
                mood.step = 0;
            else
                mood.stop();
        }
    }

    Item {
        anchors.fill: parent
        clip: true
        Image {
            id: sheet
            property int lastRow: 0
            source: "frames/moods.png"
            // Align each cell with the idle sprite's boot line.
            width: parent.height * 1024 / 432
            height: parent.height * 1536 / 432
            x: Math.round(parent.width / 2 - (128 + 256 * mood.step) * width / 1024)
            y: Math.round(-(18 + 512 * lastRow) * height / 1536)
            smooth: true
        }
    }
}
