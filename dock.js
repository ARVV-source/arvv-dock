// SPDX-License-Identifier: GPL-3.0-or-later
// Creates the dock at the bottom. If it exists, only applies the settings. Does not touch other panels.
var p = panels().find(p => p.widgets("terreverte.dock").length > 0);
var isNew = !p;
if (isNew) {
    p = new Panel;
    p.addWidget(knownWidgetTypes.includes("terreverte.launcher") ? "terreverte.launcher" : "org.kde.plasma.kickoff");
    p.addWidget("terreverte.dock");
}
p.location = "bottom";
p.height = 64;
p.alignment = "center";
p.lengthMode = "fit";
p.opacity = "translucent";
p.floating = true;
p.hiding = "dodgewindows"; // hides when a window covers it
print(isNew ? "created" : "updated");
