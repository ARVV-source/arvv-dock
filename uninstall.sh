#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Removes the dock. Does not touch other panels.
set -euo pipefail
qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
  'panels().filter(p => p.widgets("terreverte.dock").length > 0).forEach(p => p.remove());'
kpackagetool6 -t Plasma/Applet -r terreverte.dock
