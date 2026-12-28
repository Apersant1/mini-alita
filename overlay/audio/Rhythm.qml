import QtQuick
import Quickshell
import Quickshell.Io

// Only opt in while the visible pet is reacting to media playback.
Item {
    id: rhythm
    enabled: false
    readonly property bool active: enabled && analyzer.running && heartbeat.running
    signal pulse(int intervalMs)

    Timer {
        id: heartbeat
        interval: 2200
    }

    Process {
        id: analyzer
        command: ["python3", "-I", "-B", Quickshell.shellPath("audio/rhythm.py")]
        running: rhythm.enabled
        onExited: heartbeat.stop()
        stdout: SplitParser {
            onRead: data => {
                if (!rhythm.enabled)
                    return;
                const period = Number(data);
                if (period === 0)
                    heartbeat.restart();
                else if (period >= 300 && period <= 1000)
                    rhythm.pulse(period);
            }
        }
    }
}
