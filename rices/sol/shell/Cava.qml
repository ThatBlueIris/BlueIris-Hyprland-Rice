pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// 32 loudness values from cava, bass first, 0 to 1. It only runs while something is playing and flares are on screen.
Singleton {
    id: root
    property int watchers: 0
    readonly property bool wanted: watchers > 0 && (Sys.media?.isPlaying ?? false)
    readonly property var silence: Array(32).fill(0)
    property var bars: silence
    property bool missing: false
    onWantedChanged: {
        feed.running = wanted;
        if (!wanted) bars = silence;
    }
    Process {
        id: feed
        command: [Theme.rice + "/assets/cava.sh"]
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => {
                const v = line.split(";");
                if (v.length >= 32 && root.wanted) root.bars = v.slice(0, 32).map(n => Number(n) / 100);
            }
        }
        onExited: code => { root.missing = code === 127; root.bars = root.silence; }
    }
}
