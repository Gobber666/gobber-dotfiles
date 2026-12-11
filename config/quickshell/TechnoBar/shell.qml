//@ pragma UseQApplication
import Quickshell
import QtQuick

ShellRoot {
    // top bar
    Variants {
        model: Quickshell.screens
        Bar {}
    }

    // second bar, bottom of the screen
    Variants {
        model: Quickshell.screens
        BottomBar {}
    }
}
