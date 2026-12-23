# Terreverte Dock

A short, light dock for KDE Plasma 6. No fixed theme: it uses the system colors. It hides when a window covers it.

- **Click:** open, bring to front or minimize. With several windows, it goes to the next one.
- **Middle click:** new window.
- **Right click:** pin or unpin, new window and close.
- **On hover:** the icons grow in a wave. **When an app opens:** its icon bounces.
- **Line:** separates pinned apps from the rest.
- **Dot:** open. **Dash:** in use.

The panel that holds it comes from KDE. If you have [Terreverte Launcher](https://github.com/ARVV-source/terreverte-launcher) installed, the dock uses it as its menu; if not, it uses the KDE one.

## Usage

    ./install.sh      # install, or update if you changed something
    ./uninstall.sh    # remove the dock

It does not remove your old panel: do that by hand once the dock wins you over.

The interface is in English, with a Spanish translation. To add a language, copy `po/es.po` to `po/<code>.po` and translate it.

License: GPL-3.0-or-later
