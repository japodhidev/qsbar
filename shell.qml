//@ pragma UseQApplication
// Needed so system tray context menus (QMenu) can be shown.

import QtQuick
import Quickshell
import Quickshell.Io
import "./bars"

ShellRoot {
    id: root

    // One top bar and one bottom bar per screen. Both models follow
    // Quickshell.screens, so bars appear and disappear as screens are added
    // or removed. To pin the bars to a single output instead, replace the
    // model with e.g.
    //   model: Quickshell.screens.filter(s => s.name === "DP-1")

    Variants {
        model: Quickshell.screens
        MainBar {}
    }

    Variants {
        model: Quickshell.screens
        BottomBar {}
    }

    // ---- Diagnostics -------------------------------------------------------
    // Shows which screens Quickshell (i.e. Qt) is currently aware of:
    //   qs -c <config-name> ipc call screens list
    // The same listing is logged at startup and whenever the set changes.

    function describeScreens(): string {
        const screens = Quickshell.screens;
        let out = screens.length + " screen(s)";

        for (let i = 0; i < screens.length; i++) {
            const s = screens[i];
            out += "\n  " + s.name + ": " + s.width + "x" + s.height + "+" + s.x + "+" + s.y;
        }

        return out;
    }

    Component.onCompleted: console.log("screens at startup: " + root.describeScreens())

    Connections {
        target: Quickshell

        function onScreensChanged() {
            console.log("screens changed: " + root.describeScreens());
        }
    }

    IpcHandler {
        target: "screens"

        function list(): string {
            return root.describeScreens();
        }
    }
}
