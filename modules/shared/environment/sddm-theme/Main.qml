import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: palBackground

    property string themeFont: config.Font && config.Font.length > 0 ? config.Font : "JetBrainsMono Nerd Font"

    // Wallust palette with clean dark fallbacks
    property string palBackground: "#1e1e2e"
    property string palForeground: "#cdd6f4"
    property string palColor1: "#f38ba8"
    property string palColor4: "#89b4fa"
    property string palColor8: "#6c7086"
    property string palColor12: "#89b4fa"

    function withAlpha(hex, a) {
        var c = Qt.color(hex)
        return Qt.rgba(c.r, c.g, c.b, a)
    }

    // Derived style tokens (matching AGENTS.md)
    property color surfaceCol: withAlpha(palBackground, 0.88)
    property color inputBgCol: withAlpha(palColor4, 0.12)
    property color selectedBgCol: withAlpha(palColor4, 0.22)
    property color borderCol: withAlpha(palColor4, 0.35)
    property color accentCol: palColor12
    property color textCol: palForeground
    property color errorCol: palColor1

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string errorMessage: ""
    property string hoveredAction: ""
    property date now: new Date()

    function formatSpanishDate(d) {
        var days = ["domingo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado"]
        var months = ["enero", "febrero", "marzo", "abril", "mayo", "junio",
                      "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"]
        return days[d.getDay()] + ", " + d.getDate() + " de " + months[d.getMonth()]
    }

    function currentUserName() {
        var idx = userModel.index(userIndex, 0)
        return userModel.data(idx, Qt.UserRole + 1) || userModel.data(idx, Qt.DisplayRole) || ""
    }

    function currentSessionName() {
        var idx = sessionModel.index(sessionIndex, 0)
        return sessionModel.data(idx, Qt.UserRole + 4) || sessionModel.data(idx, Qt.DisplayRole) || "Sesión"
    }

    function selectUser(index) {
        if (index < 0 || index >= userModel.rowCount()) return
        userIndex = index
        errorMessage = ""
        passwordInput.forceActiveFocus()
    }

    function cycleSession() {
        if (sessionModel.rowCount() <= 0) return
        sessionIndex = (sessionIndex + 1) % sessionModel.rowCount()
    }

    function doLogin() {
        var u = currentUserName()
        if (u.length === 0) return
        errorMessage = ""
        sddm.login(u, passwordInput.text, sessionIndex)
    }

    function loadColors() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 0 || xhr.status === 200) {
                    try {
                        var data = JSON.parse(xhr.responseText)
                        if (data.background) root.palBackground = data.background
                        if (data.foreground) root.palForeground = data.foreground
                        if (data.color1) root.palColor1 = data.color1
                        if (data.color4) root.palColor4 = data.color4
                        if (data.color8) root.palColor8 = data.color8
                        if (data.color12) root.palColor12 = data.color12
                    } catch (e) {
                        // Keep fallback palette
                    }
                }
            }
        }
        xhr.open("GET", "file:///var/lib/sddm-sync/colors.json", true)
        xhr.send()
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.errorMessage = "Contraseña incorrecta. Inténtalo de nuevo."
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
        }
    }

    Component.onCompleted: {
        loadColors()
        passwordInput.forceActiveFocus()
    }

    // Fullscreen wallpaper (synced via /var/lib/sddm-sync/wallpaper, falls back to fallback.jpg)
    Image {
        id: wallpaper
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        cache: false
        source: "file:///var/lib/sddm-sync/wallpaper"
        onStatusChanged: {
            if (status === Image.Error && source !== Qt.resolvedUrl("fallback.jpg")) {
                source = Qt.resolvedUrl("fallback.jpg")
            }
        }
    }

    // Smooth left-to-right scrim: strong readability for open typography on the left,
    // clear unobstructed wallpaper on the right.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#c8000000" }
            GradientStop { position: 0.34; color: "#78000000" }
            GradientStop { position: 0.65; color: "#18000000" }
            GradientStop { position: 1.0; color: "#00000000" }
        }
    }

    // Left-side editorial column
    ColumnLayout {
        anchors.left: parent.left
        anchors.leftMargin: 64
        anchors.verticalCenter: parent.verticalCenter
        width: 340
        spacing: 28

        // 1. Open Editorial Clock & Date (no card box)
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Row {
                spacing: 0

                Text {
                    text: Qt.formatTime(root.now, "HH")
                    color: root.textCol
                    font.family: root.themeFont
                    font.pixelSize: 76
                    font.weight: Font.Bold
                    font.letterSpacing: -2
                }

                Text {
                    text: ":"
                    color: root.accentCol
                    font.family: root.themeFont
                    font.pixelSize: 76
                    font.weight: Font.Light
                    font.letterSpacing: -2
                }

                Text {
                    text: Qt.formatTime(root.now, "mm")
                    color: root.withAlpha(root.palForeground, 0.90)
                    font.family: root.themeFont
                    font.pixelSize: 76
                    font.weight: Font.Light
                    font.letterSpacing: -2
                }
            }

            Text {
                text: root.formatSpanishDate(root.now)
                color: root.withAlpha(root.palForeground, 0.78)
                font.family: root.themeFont
                font.pixelSize: 14
                font.letterSpacing: 0.6
            }
        }

        // 2. Single Refined Login Surface
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: loginCol.implicitHeight + 44
            radius: 16
            color: root.surfaceCol
            border.width: 1
            border.color: root.borderCol

            ColumnLayout {
                id: loginCol
                anchors.fill: parent
                anchors.margins: 22
                spacing: 16

                // Segmented User Selector Pills
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: userModel

                        delegate: Rectangle {
                            id: userPill
                            readonly property bool isActive: index === root.userIndex
                            readonly property string userName: model.name || ""

                            Layout.fillWidth: true
                            implicitHeight: 34
                            radius: 8
                            color: isActive
                                ? root.selectedBgCol
                                : (pillMouse.containsMouse ? root.inputBgCol : "transparent")
                            border.width: isActive ? 1 : 0
                            border.color: root.accentCol

                            Behavior on color {
                                ColorAnimation { duration: 150 }
                            }

                            Text {
                                anchors.centerIn: parent
                                width: parent.width - 12
                                text: userPill.userName
                                color: userPill.isActive
                                    ? root.accentCol
                                    : (pillMouse.containsMouse
                                        ? root.withAlpha(root.palForeground, 0.90)
                                        : root.withAlpha(root.palForeground, 0.68))
                                font.family: root.themeFont
                                font.pixelSize: 13
                                font.weight: userPill.isActive ? Font.Bold : Font.Normal
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                            }

                            MouseArea {
                                id: pillMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.selectUser(index)
                            }
                        }
                    }
                }

                // Password Input with Integrated Submit Button
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 46
                    radius: 10
                    color: root.inputBgCol
                    border.width: 1
                    border.color: passwordInput.activeFocus ? root.accentCol : root.borderCol

                    Behavior on border.color {
                        ColorAnimation { duration: 180 }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 6
                        spacing: 6

                        TextField {
                            id: passwordInput
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            echoMode: TextInput.Password
                            placeholderText: "Contraseña"
                            placeholderTextColor: root.withAlpha(root.palForeground, 0.45)
                            color: root.textCol
                            selectionColor: root.selectedBgCol
                            selectedTextColor: root.textCol
                            font.family: root.themeFont
                            font.pixelSize: 14
                            leftPadding: 0
                            rightPadding: 4
                            verticalAlignment: TextInput.AlignVCenter
                            focus: true
                            background: null

                            Keys.onReturnPressed: root.doLogin()
                            Keys.onEnterPressed: root.doLogin()
                        }

                        Rectangle {
                            id: submitBtn
                            implicitWidth: 34
                            implicitHeight: 34
                            radius: 8
                            color: root.accentCol
                            opacity: submitMouse.containsMouse ? 0.85 : 1.0

                            Behavior on opacity {
                                NumberAnimation { duration: 120 }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: "→"
                                color: root.palBackground
                                font.family: root.themeFont
                                font.pixelSize: 17
                                font.weight: Font.Bold
                            }

                            MouseArea {
                                id: submitMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.doLogin()
                            }
                        }
                    }
                }

                // Error feedback
                Text {
                    Layout.fillWidth: true
                    visible: root.errorMessage.length > 0
                    text: root.errorMessage
                    color: root.errorCol
                    font.family: root.themeFont
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }
    }

    // Minimal Ghost Footer (no card box, no nested borders)
    ColumnLayout {
        anchors.left: parent.left
        anchors.leftMargin: 64
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 36
        width: 340
        spacing: 6

        Text {
            Layout.fillWidth: true
            height: 16
            text: root.hoveredAction
            color: root.withAlpha(root.palForeground, 0.65)
            font.family: root.themeFont
            font.pixelSize: 11
            horizontalAlignment: Text.AlignRight
            opacity: root.hoveredAction.length > 0 ? 1.0 : 0.0

            Behavior on opacity {
                NumberAnimation { duration: 140 }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            // Ghost session selector
            Rectangle {
                implicitWidth: sessionRow.implicitWidth + 20
                implicitHeight: 36
                radius: 10
                color: sessionMouse.containsMouse ? root.withAlpha(root.palColor4, 0.16) : "transparent"

                Behavior on color {
                    ColorAnimation { duration: 150 }
                }

                Row {
                    id: sessionRow
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "󰖲"
                        color: sessionMouse.containsMouse
                            ? root.accentCol
                            : root.withAlpha(root.palForeground, 0.65)
                        font.family: root.themeFont
                        font.pixelSize: 14
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: root.currentSessionName()
                        color: sessionMouse.containsMouse
                            ? root.textCol
                            : root.withAlpha(root.palForeground, 0.78)
                        font.family: root.themeFont
                        font.pixelSize: 12
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: sessionMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.cycleSession()
                    onEntered: root.hoveredAction = "Cambiar sesión"
                    onExited: root.hoveredAction = ""
                }
            }

            Item { Layout.fillWidth: true }

            // Suspend
            Rectangle {
                implicitWidth: 36
                implicitHeight: 36
                radius: 10
                color: suspendMouse.containsMouse ? root.withAlpha(root.palColor4, 0.16) : "transparent"

                Behavior on color {
                    ColorAnimation { duration: 150 }
                }

                Text {
                    anchors.centerIn: parent
                    text: "󰤄"
                    color: suspendMouse.containsMouse
                        ? root.textCol
                        : root.withAlpha(root.palForeground, 0.68)
                    font.family: root.themeFont
                    font.pixelSize: 16
                }

                MouseArea {
                    id: suspendMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.suspend()
                    onEntered: root.hoveredAction = "Suspender"
                    onExited: root.hoveredAction = ""
                }
            }

            // Reboot
            Rectangle {
                implicitWidth: 36
                implicitHeight: 36
                radius: 10
                color: rebootMouse.containsMouse ? root.withAlpha(root.palColor4, 0.16) : "transparent"

                Behavior on color {
                    ColorAnimation { duration: 150 }
                }

                Text {
                    anchors.centerIn: parent
                    text: "󰜉"
                    color: rebootMouse.containsMouse
                        ? root.textCol
                        : root.withAlpha(root.palForeground, 0.68)
                    font.family: root.themeFont
                    font.pixelSize: 16
                }

                MouseArea {
                    id: rebootMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.reboot()
                    onEntered: root.hoveredAction = "Reiniciar"
                    onExited: root.hoveredAction = ""
                }
            }

            // Poweroff
            Rectangle {
                implicitWidth: 36
                implicitHeight: 36
                radius: 10
                color: powerMouse.containsMouse ? root.withAlpha(root.palColor1, 0.22) : "transparent"

                Behavior on color {
                    ColorAnimation { duration: 150 }
                }

                Text {
                    anchors.centerIn: parent
                    text: "󰐥"
                    color: powerMouse.containsMouse
                        ? root.errorCol
                        : root.withAlpha(root.palForeground, 0.68)
                    font.family: root.themeFont
                    font.pixelSize: 16
                }

                MouseArea {
                    id: powerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.powerOff()
                    onEntered: root.hoveredAction = "Apagar"
                    onExited: root.hoveredAction = ""
                }
            }
        }
    }
}
