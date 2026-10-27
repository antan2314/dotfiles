/*
    dwm-style tags: one Nerd Font icon per virtual desktop, then the focused window's title.
    Current desktop = orange block, desktop with windows = cream icon, empty = muted icon.
    Occupied/title only count windows on this bar's screen, like dwm's per-monitor tags.
    With KWin's per-screen desktops on, each bar shows its own screen's current desktop.
*/
import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    readonly property color bg: "#1b1d22"
    readonly property color fg: "#d4be98"
    readonly property color muted: "#7c6f64"
    readonly property color accent: "#f39a4b"
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 13

    // Desktop order: terminal, browser, chat, music (Font Awesome glyphs in the Nerd Font).
    // Desktops past the end of this list show their number instead.
    readonly property var icons: ["", "", "", ""]

    property var occupied: ({}) // desktop id -> true
    property string title: ""

    // KWin 6.7 can give each screen its own current desktop; fall back to the global one.
    readonly property string currentDesktop: {
        desktops.currentDesktop; // dependency, so this re-evaluates when desktops change
        return desktops.currentDesktopByScreenName(Screen.name) || desktops.currentDesktop;
    }

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    TaskManager.VirtualDesktopInfo { id: desktops }
    TaskManager.ActivityInfo { id: activities }

    // Every window on this screen, across all desktops, one row per window (no grouping).
    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByScreen: true
        screenGeometry: Plasmoid.containment.screenGeometry
        filterByActivity: true
        activity: activities.currentActivity
        filterByVirtualDesktop: false

        onActiveTaskChanged: root.refresh()
        onDataChanged: root.refresh()
        onCountChanged: root.refresh()
    }

    function refresh() {
        const occ = {};
        for (let i = 0; i < tasks.count; i++) {
            const idx = tasks.makeModelIndex(i);
            if (tasks.data(idx, TaskManager.AbstractTasksModel.IsOnAllVirtualDesktops)) continue;
            for (const d of tasks.data(idx, TaskManager.AbstractTasksModel.VirtualDesktops) || []) {
                occ[d] = true;
            }
        }
        occupied = occ;
        title = tasks.activeTask.valid ? (tasks.data(tasks.activeTask, Qt.DisplayRole) || "") : "";
    }

    // Runs a shell command and forgets it.
    P5Support.DataSource {
        id: runner
        engine: "executable"
        onNewData: (source, data) => disconnectSource(source)
    }

    function switchTo(desktopId) {
        runner.connectSource("busctl --user set-property org.kde.KWin /VirtualDesktopManager "
            + "org.kde.KWin.VirtualDesktopManager current s '" + desktopId + "'");
    }

    Component.onCompleted: refresh()

    fullRepresentation: RowLayout {
        spacing: 0
        Layout.fillWidth: true // the title soaks up spare width, pushing the status widget right

        Repeater {
            model: desktops.desktopIds

            delegate: Rectangle {
                required property string modelData
                required property int index
                readonly property bool isCurrent: modelData === root.currentDesktop

                Layout.fillHeight: true
                Layout.preferredWidth: glyph.implicitWidth + 16
                color: isCurrent ? root.accent : "transparent"

                Text {
                    id: glyph
                    anchors.centerIn: parent
                    text: index < root.icons.length ? root.icons[index] : String(index + 1)
                    color: isCurrent ? root.bg : (root.occupied[modelData] ? root.fg : root.muted)
                    font.family: root.fontFamily
                    font.pixelSize: root.fontSize
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.switchTo(parent.modelData)
                }
            }
        }

        Text {
            text: root.title
            color: root.accent
            elide: Text.ElideRight
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            Layout.fillWidth: true
            Layout.leftMargin: 10
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
