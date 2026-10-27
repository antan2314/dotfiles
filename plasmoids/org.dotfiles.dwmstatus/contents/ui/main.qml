/*
    dwm-style status text: cpu | vol | mem | clock | now playing.
    Like dwmblocks: one shell command runs every 2s and each output line feeds one block.
    vol: scroll to change, click to mute. Now playing: click = play/pause, right-click = next.
*/
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    readonly property color fg: "#d4be98"
    readonly property color muted: "#7c6f64"
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 13

    property string cpu: "--"
    property string mem: "--"
    property string vol: "--"
    property bool volMuted: false
    property string playing: "" // empty when no media player is running
    property bool paused: false
    property string clock: ""
    property var prevCpu: null // last /proc/stat totals, to turn counters into a percentage

    readonly property string sink: "@DEFAULT_AUDIO_SINK@"
    readonly property string cpuCmd: "head -1 /proc/stat"
    readonly property string memCmd: "grep -E '^Mem(Total|Available):' /proc/meminfo"
    readonly property string volCmd: "wpctl get-volume " + sink + " 2>/dev/null"
    // Missing playerctl or no player just prints nothing; `|| true` keeps the exit code clean.
    readonly property string playerCmd: "playerctl metadata --format 'PLAYER {{status}}\t{{artist}}\t{{title}}' 2>/dev/null || true"

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    // The executable engine re-runs connected commands every `interval` ms.
    P5Support.DataSource {
        id: poll
        engine: "executable"
        interval: 2000
        connectedSources: [[root.cpuCmd, root.memCmd, root.volCmd, root.playerCmd].join("; ")]
        onNewData: (source, data) => root.parse(data["stdout"])
    }

    // One-shot commands (volume, play/pause), followed by a refresh of the blocks they change.
    P5Support.DataSource {
        id: runner
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            root.parse(data["stdout"]);
        }
    }

    function act(cmd) {
        // The timestamp comment makes each source name unique, so rapid scrolls aren't dropped.
        runner.connectSource(cmd + "; " + volCmd + "; " + playerCmd + " # " + Date.now());
    }

    function parse(out) {
        let memTotal = 0, memAvail = 0, sawPlayer = false, sawMem = false;
        for (const line of out.split("\n")) {
            if (line.startsWith("cpu ")) {
                // user nice system idle iowait irq softirq steal; idle time = idle + iowait
                const n = line.trim().split(/\s+/).slice(1, 9).map(Number);
                const total = n.reduce((a, b) => a + b, 0);
                const idle = n[3] + n[4];
                if (prevCpu && total > prevCpu.total) {
                    const busy = (total - prevCpu.total) - (idle - prevCpu.idle);
                    cpu = Math.round(100 * busy / (total - prevCpu.total)) + "%";
                }
                prevCpu = { total, idle };
            } else if (line.startsWith("MemTotal:")) {
                memTotal = parseInt(line.split(/\s+/)[1]);
                sawMem = true;
            } else if (line.startsWith("MemAvailable:")) {
                memAvail = parseInt(line.split(/\s+/)[1]);
            } else if (line.startsWith("Volume:")) {
                const m = line.match(/Volume:\s+([\d.]+)/);
                vol = m ? Math.round(parseFloat(m[1]) * 100) + "%" : "--";
                volMuted = line.includes("[MUTED]");
            } else if (line.startsWith("PLAYER ")) {
                const [status, artist, title] = line.slice(7).split("\t");
                const text = artist ? artist + " - " + title : (title || "");
                playing = text.length > 40 ? text.slice(0, 39) + "…" : text;
                paused = status !== "Playing";
                sawPlayer = true;
            }
        }
        if (sawMem) mem = ((memTotal - memAvail) / 1048576).toFixed(1) + "G"; // kB -> GiB
        if (!sawPlayer) playing = "";
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.clock = Qt.formatDateTime(new Date(), "ddd dd MMM HH:mm")
    }

    component Block: Text {
        color: root.fg
        font.family: root.fontFamily
        font.pixelSize: root.fontSize
        Layout.alignment: Qt.AlignVCenter
    }
    component Sep: Block {
        text: "|"
        color: root.muted
        leftPadding: 8
        rightPadding: 8
    }

    fullRepresentation: RowLayout {
        spacing: 0

        Block { text: "cpu " + root.cpu }
        Sep {}
        Block {
            text: "vol " + (root.volMuted ? "muted" : root.vol)
            color: root.volMuted ? root.muted : root.fg
            MouseArea {
                anchors.fill: parent
                onClicked: root.act("wpctl set-mute " + root.sink + " toggle")
                onWheel: wheel => root.act("wpctl set-volume -l 1.0 " + root.sink + " "
                    + (wheel.angleDelta.y > 0 ? "5%+" : "5%-"))
            }
        }
        Sep {}
        Block { text: "mem " + root.mem }
        Sep {}
        Block { text: root.clock }
        Sep { visible: root.playing !== "" }
        Block {
            visible: root.playing !== ""
            text: " " + root.playing
            color: root.paused ? root.muted : root.fg
            Layout.rightMargin: 4
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => root.act(mouse.button === Qt.RightButton ? "playerctl next" : "playerctl play-pause")
            }
        }
        Item { Layout.preferredWidth: 8 } // breathing room before the tray / screen edge
    }
}
