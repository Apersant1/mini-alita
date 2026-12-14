import QtQuick

Item {
    id: pet

    implicitWidth: 64
    implicitHeight: 130

    property bool playing: visible
    property bool reduceMotion: false
    property bool working: false

    readonly property list<int> idleDurations: [280, 110, 110, 140, 140, 320]
    readonly property list<int> waveDurations: [140, 140, 140, 280]
    readonly property list<int> readyDurations: [140, 140, 140, 140, 280]
    readonly property list<int> workingDurations: [120, 120, 120, 120, 120, 220]
    readonly property var sequences: [
        { name: "idle", durations: idleDurations },
        { name: "wave", durations: waveDurations },
        { name: "ready", durations: readyDurations },
        { name: "working", durations: workingDurations }
    ]

    property int gesture: 0
    property int frameIndex: 0
    property real sparkProgress: 1

    readonly property int sequenceIndex: reduceMotion ? 0 : (gesture || (working ? 3 : 0))
    readonly property list<int> durations: sequences[sequenceIndex].durations

    function wave(): void {
        if (playing && !reduceMotion) {
            gesture = 1;
            frameIndex = 0;
            animation.restart();
            sparks.restart();
        }
    }

    function celebrate(): void {
        if (playing && !reduceMotion) {
            gesture = 2;
            frameIndex = 0;
            animation.restart();
        }
    }

    onSequenceIndexChanged: frameIndex = 0
    onReduceMotionChanged: {
        if (reduceMotion) {
            sparks.stop();
            sparkProgress = 1;
            gesture = 0;
            frameIndex = 0;
        }
    }

    Timer {
        id: animation

        running: pet.playing && !pet.reduceMotion
        repeat: true
        interval: pet.durations[pet.frameIndex] ?? 140

        onTriggered: {
            if (pet.frameIndex + 1 < pet.durations.length) {
                pet.frameIndex++;
            } else {
                pet.frameIndex = 0;
                pet.gesture = 0;
            }
        }
    }

    Repeater {
        model: pet.sequences

        delegate: Item {
            id: sequence

            required property int index
            required property var modelData

            anchors.fill: parent
            visible: index === pet.sequenceIndex

            Repeater {
                model: sequence.modelData.durations.length

                delegate: Image {
                    required property int index

                    anchors.fill: parent
                    source: "frames/" + sequence.modelData.name + "-" + index + ".png"
                    visible: index === pet.frameIndex
                    fillMode: Image.PreserveAspectFit
                    smooth: false
                }
            }
        }
    }

    NumberAnimation {
        id: sparks

        target: pet
        property: "sparkProgress"
        from: 0
        to: 1
        duration: 720
    }

    Repeater {
        model: [
            { x: 0.13, y: 0.36, dx: -0.07, dy: -0.06, size: 3, color: "#ff524d" },
            { x: 0.18, y: 0.33, dx: -0.10, dy: -0.04, size: 2, color: "#ff9480" },
            { x: 0.17, y: 0.32, dx: -0.03, dy: -0.06, size: 2, color: "#ffe2c9" }
        ]
        delegate: Rectangle {
            required property var modelData

            x: (modelData.x + modelData.dx * pet.sparkProgress) * pet.width
            y: (modelData.y + modelData.dy * pet.sparkProgress) * pet.height
            width: modelData.size
            height: width
            color: modelData.color
            opacity: Math.sin(Math.PI * pet.sparkProgress) * 0.9
            visible: opacity > 0.01
        }
    }
}
