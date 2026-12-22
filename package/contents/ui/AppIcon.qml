// SPDX-FileCopyrightText: 2026 ARVV-source
// SPDX-License-Identifier: GPL-3.0-or-later
// One app: icon and indicator (dot = open, dash = in use).
// Icons grow in a wave near the mouse; without the mouse nothing animates.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

PlasmaCore.ToolTipArea {
    id: appIcon

    required property int index
    required property var model

    signal activateRequested()
    signal newWindowRequested()
    signal menuRequested()

    readonly property bool isOpen: model.IsWindow === true || model.IsGroupParent === true
    readonly property bool inUse: model.IsActive === true
    readonly property bool needsAttention: model.IsDemandingAttention === true
    readonly property int markSize: 3

    property bool separated: false // line on the left: unpinned apps start here
    property real distance: -1
    readonly property int slotWidth: Math.round(height * 0.86)
    readonly property int gap: separated ? Kirigami.Units.largeSpacing * 2 : 0
    readonly property real growth: 0.28 // how much the icon grows under the mouse
    readonly property real wave: distance < 0 ? 0 : Math.max(0, 1 - distance / (slotWidth * 2))

    width: slotWidth + gap
    mainText: model.AppName || model.display || ""
    subText: model.IsGroupParent ? i18np("%1 window", "%1 windows", model.ChildCount) : ""

    Accessible.role: Accessible.Button
    Accessible.name: mainText

    Rectangle {
        visible: appIcon.separated
        x: Math.round(appIcon.gap / 2)
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: parent.height * 0.5
        color: Kirigami.Theme.textColor
        opacity: 0.2
    }

    Kirigami.Icon {
        id: image
        property real bounce: 0
        x: appIcon.gap + Math.round((appIcon.slotWidth - width) / 2)
        y: appIcon.height - height - appIcon.markSize * 3 - bounce
        width: Math.round(appIcon.height * 0.66)
        height: width
        transformOrigin: Item.Bottom
        source: appIcon.model.decoration
        scale: 1 + appIcon.growth * appIcon.wave * appIcon.wave
        Behavior on scale { NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }

        // Bounces while the app opens
        SequentialAnimation {
            running: appIcon.model.IsStartup === true
            loops: Animation.Infinite
            onStopped: image.bounce = 0
            NumberAnimation { target: image; property: "bounce"; to: appIcon.height * 0.14; duration: 260; easing.type: Easing.OutQuad }
            NumberAnimation { target: image; property: "bounce"; to: 0; duration: 260; easing.type: Easing.InQuad }
        }
    }

    Rectangle {
        visible: appIcon.isOpen
        x: appIcon.gap + Math.round((appIcon.slotWidth - width) / 2)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 1
        width: appIcon.inUse ? appIcon.markSize * 5 : appIcon.markSize
        height: appIcon.markSize
        radius: appIcon.markSize / 2
        color: appIcon.needsAttention ? Kirigami.Theme.neutralTextColor
             : appIcon.inUse ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onPressed: e => { if (e.button === Qt.RightButton) appIcon.menuRequested(); }
        onClicked: e => {
            if (e.button === Qt.LeftButton) appIcon.activateRequested();
            else if (e.button === Qt.MiddleButton) appIcon.newWindowRequested();
        }
    }
}
