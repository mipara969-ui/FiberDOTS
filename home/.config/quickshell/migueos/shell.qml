import QtQuick
import Quickshell

ShellRoot {
    DesktopClock {}

    MusicPlayer {
        id: music
    }

    CavaVisualizer {
        playing: music.player !== null
            && music.player.isPlaying
    }

    Lyrics {
        player: music.player
    }
    ControlCenter {}
}
