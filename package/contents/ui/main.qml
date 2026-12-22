// SPDX-FileCopyrightText: 2026 ARVV-source
// SPDX-License-Identifier: GPL-3.0-or-later
// Dock: pinned apps first, then the other open ones.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    TaskManager.TasksModel {
        id: tasks
        sortMode: TaskManager.TasksModel.SortManual
        groupMode: TaskManager.TasksModel.GroupApplications
        separateLaunchers: false
        launchInPlace: true
        Component.onCompleted: {
            launcherList = Plasmoid.configuration.launchers;
            launcherListChanged.connect(() => Plasmoid.configuration.launchers = launcherList);
        }
    }

    // If the list changes from outside (a script, for example), reflect it here
    Connections {
        target: Plasmoid.configuration
        function onLaunchersChanged() { tasks.launcherList = Plasmoid.configuration.launchers; }
    }

    // Open, bring to front or minimize. With several windows, go to the next one.
    function activateTask(row, m, item) {
        const i = tasks.makeModelIndex(row);
        if (m.IsGroupParent) {
            const total = tasks.rowCount(i);
            let active = -1;
            for (let n = 0; n < total; n++) {
                if (tasks.data(tasks.makeModelIndex(row, n), TaskManager.AbstractTasksModel.IsActive)) active = n;
            }
            tasks.requestActivate(tasks.makeModelIndex(row, (active + 1) % total));
        } else if (m.IsActive) {
            const p = item.mapToGlobal(0, 0);
            tasks.requestPublishDelegateGeometry(i, Qt.rect(p.x, p.y, item.width, item.height), item);
            tasks.requestToggleMinimized(i);
        } else {
            tasks.requestActivate(i);
        }
    }

    function newWindow(row) { tasks.requestNewInstance(tasks.makeModelIndex(row)); }

    function openMenu(item, row, m) {
        menu.row = row;
        menu.launcherUrl = m.LauncherUrlWithoutIcon || "";
        menu.pinned = tasks.launcherPosition(menu.launcherUrl) !== -1;
        menu.isOpen = m.IsWindow === true || m.IsGroupParent === true;
        menu.several = m.IsGroupParent === true;
        menu.canOpenNew = m.CanLaunchNewInstance === true || m.IsLauncher === true;
        menu.visualParent = item;
        menu.openRelative();
    }

    PlasmaExtras.Menu {
        id: menu
        property int row: -1
        property url launcherUrl
        property bool pinned: false
        property bool isOpen: false
        property bool several: false
        property bool canOpenNew: false
        placement: PlasmaExtras.Menu.TopPosedLeftAlignedPopup

        PlasmaExtras.MenuItem {
            text: menu.isOpen ? i18n("New window") : i18n("Open")
            icon: "window-new"
            visible: menu.canOpenNew
            onClicked: root.newWindow(menu.row)
        }
        PlasmaExtras.MenuItem {
            text: menu.pinned ? i18n("Unpin from dock") : i18n("Pin to dock")
            icon: menu.pinned ? "window-unpin" : "window-pin"
            visible: menu.launcherUrl.toString() !== ""
            onClicked: menu.pinned ? tasks.requestRemoveLauncher(menu.launcherUrl) : tasks.requestAddLauncher(menu.launcherUrl)
        }
        PlasmaExtras.MenuItem {
            text: menu.several ? i18n("Close all") : i18n("Close")
            icon: "window-close"
            visible: menu.isOpen
            onClicked: tasks.requestClose(tasks.makeModelIndex(menu.row))
        }
    }

    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        id: dock
        Layout.minimumWidth: iconRow.implicitWidth
        Layout.preferredWidth: iconRow.implicitWidth
        Layout.maximumWidth: iconRow.implicitWidth

        HoverHandler { id: pointer }

        Row {
            id: iconRow
            height: parent.height

            Repeater {
                model: tasks
                AppIcon {
                    id: app
                    height: iconRow.height
                    separated: app.index > 0 && app.index === tasks.launcherList.length
                    // Mouse distance to the center of this icon; -1 = no mouse
                    distance: pointer.hovered ? Math.abs(pointer.point.position.x - (app.x + app.width - app.slotWidth / 2)) : -1
                    onActivateRequested: root.activateTask(app.index, app.model, app)
                    onNewWindowRequested: root.newWindow(app.index)
                    onMenuRequested: root.openMenu(app, app.index, app.model)
                }
            }
        }
    }
}
