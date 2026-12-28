import QtQuick
import Quickshell.Io

Item {
    id: service
    property var pluginApi
    readonly property string mode: pluginApi?.pluginSettings?.visibility ?? "agents"
    readonly property string directory: pluginApi?.stateDir ?? ""
    onModeChanged: publish.restart()
    onDirectoryChanged: publish.restart()

    FileView {
        id: state
        path: service.directory ? service.directory + "/visibility" : ""
        printErrors: false
    }

    // Ryoku creates the state directory asynchronously when mounting the slot.
    Timer {
        id: publish
        interval: 150
        onTriggered: {
            if (service.directory && ["agents", "music", "always", "hidden"].includes(service.mode))
                state.setText(service.mode)
        }
    }
}
