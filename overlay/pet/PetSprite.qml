import QtQuick

Item {
    id: pet

    implicitWidth: 64
    implicitHeight: 130

    property bool playing: visible
    property bool reduceMotion: false
    property bool working: false
    property bool available: !working
    property bool hovered: false
    property bool music: false
    property bool night: false
    readonly property bool listening: music && playing && !reduceMotion
    readonly property int noteCount: notes.count
    property bool dancePreview: false
    readonly property bool dancing: (listening || dancePreview) && expressive && !mood.active
    // Pass through a centered stance between each dip and knee lift.
    readonly property list<int> choreography: [0, 1, 3, 2, 3, 0, 4, 5, 7, 6, 7, 4]
    readonly property list<int> cues: [0, 100, 220, 300, 450, 530, 620, 720, 840, 920, 1070, 1150]
    property real danceTime
    property int pulseLength: 0
    property bool alternate: false
    function pulse(ms: int): void {
        if (!dancing || !listening || ms < 230 || ms > 1550) return;
        const period = ms < 360 ? ms * 2 : ms > 820 ? Math.round(ms / 2) : ms;
        if (pulseLength && Date.now() - beatAge.last < period * 0.6) return;
        pulseLength = period;
        alternate = !alternate;
        beatAge.last = Date.now();
        beatAge.restart();
        stepClock.restart();
    }
    Timer {
        id: beatAge
        property double last: 0
        interval: 1800
        onTriggered: { stepClock.stop(); pet.pulseLength = 0; }
    }
    onDancingChanged: if (!dancing) {
        stepClock.stop();
        pulseLength = 0;
    }
    NumberAnimation {
        id: stepClock
        target: pet
        property: "danceTime"
        from: pet.alternate ? 300 : 920
        to: from + 1240
        duration: 2 * (pet.pulseLength || 620)
        loops: Animation.Infinite
    }
    property int beat: {
        for (let i = cues.length - 1; i >= 0; --i)
            if ((danceTime % 1240) >= cues[i]) return choreography[i];
        return 0;
    }

    function previewDance(): bool {
        if (!playing || reduceMotion || gesture)
            return false;
        resting = false;
        yawnFrame = -1;
        mood.stop();
        dancePreview = true;
        previewEnd.restart();
        return true;
    }
    Timer { id: previewEnd; interval: 6000; onTriggered: pet.dancePreview = false }
    NumberAnimation on danceTime {
        running: pet.dancing && !pet.pulseLength
        from: 0
        to: 1240
        duration: 1240
        loops: Animation.Infinite
    }
    Item {
        visible: pet.dancing
        anchors.fill: parent
        clip: true
        Image {
            source: "frames/dance.png"
            width: parent.height * 1254 / 550
            height: width
            x: Math.round(parent.width / 2 - (pet.beat % 4 + 0.5) * width / 4)
            y: Math.round(-(pet.beat >= 4 ? 656 : 31) * height / 1254)
        }
    }
    onMusicChanged: {
        if (music) {
            resting = false;
            yawnFrame = -1;
        }
    }

    Repeater {
        id: notes
        model: pet.listening ? 2 : 0
        delegate: Text {
            required property int index
            id: note
            property real phase
            z: 2
            text: index ? "♪" : "♫"
            font.bold: true
            font.pixelSize: 14
            color: index ? "#ffb8a9" : "#80eaff"
            style: Text.Outline
            styleColor: "#36263b"
            x: index ? 49 : 1
            y: (index ? 69 : 47) - 46 * phase
            opacity: Math.min(1, Math.sin(Math.PI * phase) * 1.5)
            NumberAnimation on phase {
                from: 0; to: 1
                duration: note.index ? 2050 : 1600
                loops: Animation.Infinite
            }
        }
    }

    property int workDelay: 14000
    property int breakDelay: 30000
    readonly property bool expressive: playing && !reduceMotion && !gesture && !resting
    readonly property string moodName: mood.active ? mood.names[mood.row] : ""
    property bool nextThink: false

    function preview(name, manual) {
        if (name === "dance") return previewDance();
        if (!playing || reduceMotion || gesture || (!manual && !working && !available) || !mood.names.includes(name))
            return false;
        resting = false;
        yawnFrame = -1;
        return mood.start(name);
    }

    onExpressiveChanged: if (!expressive) mood.stop()
    onWorkingChanged: {
        mood.stop();
        nextThink = false;
    }
    onAvailableChanged: mood.stop()

    Timer {
        interval: pet.workDelay
        repeat: true
        running: pet.expressive && pet.working && !pet.listening && !pet.dancePreview
        onTriggered: {
            pet.preview(pet.nextThink ? "think" : "typing");
            pet.nextThink = !pet.nextThink;
        }
    }

    Timer {
        interval: pet.breakDelay
        running: !pet.dancePreview && !pet.music && !pet.night && pet.expressive && pet.available && !pet.working && !pet.hovered
        onTriggered: pet.preview(Math.random() < 0.65 ? "coffee" : "think")
    }

    property int napDelay: 90000
    property int hoverDelay: 550
    readonly property bool canRest: playing && available && !working && !reduceMotion && !gesture
    readonly property bool sleeping: canRest && !hovered && resting && !yawning
    readonly property bool yawning: yawnFrame >= 0
    property int yawnFrame: -1
    readonly property list<int> yawnTimes: [240, 260, 680, 300]

    function yawn(): void {
        if (canRest && !hovered && !yawning) {
            yawnFrame = 0;
            resting = true;
        }
    }

    Timer {
        running: pet.yawning
        repeat: true
        interval: pet.yawnTimes[pet.yawnFrame] ?? 240
        onTriggered: pet.yawnFrame = pet.yawnFrame < 3 ? pet.yawnFrame + 1 : -1
    }
    property bool resting: false
    property real affection: 1
    property real dream

    onCanRestChanged: {
        if (!canRest) {
            resting = false;
            yawnFrame = -1;
            heart.stop();
            affection = 1;
        }
    }
    onHoveredChanged: {
        if (hovered) {
            if (!working) mood.stop();
            resting = false;
            yawnFrame = -1;
        }
    }

    Timer {
        interval: pet.night ? Math.min(20000, pet.napDelay) : pet.napDelay
        running: !pet.dancePreview && !pet.music && pet.canRest && !pet.hovered && !pet.resting
        onTriggered: pet.yawn()
    }

    Timer {
        interval: pet.hoverDelay
        running: pet.canRest && pet.hovered
        onTriggered: heart.restart()
    }

    NumberAnimation on dream {
        running: pet.sleeping
        loops: Animation.Infinite
        from: 0
        to: 1
        duration: 2800
    }

    NumberAnimation {
        id: heart
        target: pet
        property: "affection"
        from: 0
        to: 1
        duration: 1100
    }

    property int blinkPause: 1650
    readonly property list<int> idleDurations: [blinkPause, 220, 320, 95, 85, 460]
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

        running: pet.playing && !pet.reduceMotion && !pet.sleeping && !pet.yawning && !mood.active && !pet.dancing
        repeat: true
        interval: pet.durations[pet.frameIndex] ?? 140

        onTriggered: {
            if (pet.frameIndex + 1 < pet.durations.length) {
                pet.frameIndex++;
            } else {
                if (pet.sequenceIndex === 0)
                    pet.blinkPause = Math.round(1200 + Math.random() * 3100);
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
            // The idle poses have matching feet. Blend only the shoulder lift.
            property real lift
            SequentialAnimation on lift {
                running: sequence.visible && sequence.index === 0 && pet.playing && !pet.reduceMotion && !pet.sleeping && !mood.active
                loops: Animation.Infinite
                NumberAnimation { from: 0; to: 1; duration: 1450; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1; to: 0; duration: 1850; easing.type: Easing.InOutSine }
            }
            opacity: 1 - mood.opacity
            visible: !pet.dancing && !pet.yawning && index === pet.sequenceIndex

            Repeater {
                model: sequence.modelData.durations.length

                delegate: Image {
                    required property int index

                    anchors.fill: parent
                    source: "frames/" + sequence.modelData.name + "-" + index + ".png"
                    readonly property bool breathing: sequence.index === 0 && pet.frameIndex < 3 && !pet.sleeping && !pet.reduceMotion
                    visible: breathing ? index <= 1 : index === (pet.sleeping ? 3 : pet.frameIndex)
                    opacity: !breathing ? 1 : index === 1 ? sequence.lift : Math.min(1, (1 - sequence.lift) * 3)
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

    Image {
        visible: pet.yawning
        anchors.fill: parent
        source: "frames/yawn.png"
        sourceClipRect: Qt.rect(35 + Math.max(0, pet.yawnFrame) * 443, 24, 374, 828)
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    Mood {
        id: mood
        anchors.fill: parent
        instant: pet.reduceMotion || !pet.playing || pet.gesture !== 0 || !pet.available && !pet.working
    }

    // Pixel art stays inside the existing pointer region.
    Repeater {
        model: pet.sleeping ? 2 : 0
        delegate: Item {
            id: letter
            required property int index
            readonly property real phase: (pet.dream + index * 0.5) % 1
            x: Math.round(2 + phase * 6)
            y: Math.round(28 - phase * 27)
            opacity: Math.min(1, phase * 5, (1 - phase) * 5)
            Repeater {
                model: [0,1,2,3,4,8,12,16,20,21,22,23,24]
                delegate: Rectangle {
                    required property int modelData
                    x: (modelData % 5) * 2
                    y: Math.floor(modelData / 5) * 2
                    width: 2
                    height: 2
                    color: "#b9dfff"
                }
            }
        }
    }

    Item {
        visible: pet.affection < 1
        x: 1
        y: Math.round(27 - 26 * pet.affection)
        opacity: Math.min(1, pet.affection * 6, (1 - pet.affection) * 4)
        Repeater {
            model: ["0110110", "1211111", "1111111", "0111110", "0011100", "0001000"]
            delegate: Row {
                id: line
                required property string modelData
                required property int index
                y: index * 2
                Repeater {
                    model: line.modelData.length
                    delegate: Rectangle {
                        required property int index
                        width: 2
                        height: 2
                        color: ["transparent", "#ff506d", "#ffe4da"][Number(line.modelData[index])]
                    }
                }
            }
        }
    }
}
