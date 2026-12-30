import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SddmComponents 2.0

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
    property color surfaceCol: withAlpha(palBackground, 0.90)
    property color inputBgCol: withAlpha(palColor4, 0.12)
    property color borderCol: withAlpha(palColor4, 0.35)
    property color accentCol: palColor12
    property color textCol: palForeground
    property color mutedCol: palColor8
    property color errorCol: palColor1

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string errorMessage: ""
    property date now: new Date()

    function currentUserName() {
        var idx = userModel.index(userIndex, 0)
        return userModel.data(idx, Qt.UserRole + 1) || userModel.data(idx, Qt.DisplayRole) || ""
    }

    function currentSessionName() {
        var idx = sessionModel.index(sessionIndex, 0)
        return sessionModel.data(idx, Qt.UserRole + 4) || sessionModel.data(idx, Qt.DisplayRole) || "Session"
    }

    function cycleUser(delta) {
        if (userModel.rowCount() <= 0) return
        userIndex = (userIndex + delta + userModel.rowCount()) % userModel.rowCount()
        errorMessage = ""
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
            root.errorMessage = "Contraseña incorrecta"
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

    // Subtle left-to-right scrim for readability while preserving the wallpaper on the right
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#aa000000" }
            GradientStop { position: 0.55; color: "#44000000" }
            GradientStop { position: 1.0; color: "#18000000" }
        }
    }

    // Left-side panel column
    ColumnLayout {
        anchors.left: parent.left
        anchors.leftMargin: 48
        anchors.verticalCenter: parent.verticalCenter
        width: 360
        spacing: 14

        // 1. Clock & Date Card
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: clockCol.implicitHeight + 44
            radius: 16
            color: root.surfaceCol
            border.width: 1
            border.color: root.borderCol

            ColumnLayout {
                id: clockCol
                anchors.fill: parent
                anchors.margins: 22
                spacing: 4

                Text {
                    text: Qt.formatTime(root.now, "HH:mm")
                    color: root.textCol
                    font.family: root.themeFont
                    font.pixelSize: 52
                    font.weight: Font.Bold
                }

                Text {
                    text: Qt.formatDate(root.now, "dddd, d MMMM")
                    color: root.mutedCol
                    font.family: root.themeFont
                    font.pixelSize: 14
                }
            }
        }

        // 2. Login Card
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
                spacing: 12

                // User switcher
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Button {
                        text: "<"
                        implicitWidth: 32
                        implicitHeight: 32
                        onClicked: root.cycleUser(-1)
                        background: Rectangle {
                            radius: 8
                            color: parent.hovered ? root.withAlpha(root.palColor4, 0.20) : root.inputBgCol
                            border.width: 1
                            border.color: root.borderCol
                        }
                        contentItem: Text {
                            text: parent.text
                            color: root.textCol
                            font.family: root.themeFont
                            font.pixelSize: 14
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: root.currentUserName()
                        color: root.accentCol
                        font.family: root.themeFont
                        font.pixelSize: 18
                        font.weight: Font.Bold
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }

                    Button {
                        text: ">"
                        implicitWidth: 32
                        implicitHeight: 32
                        onClicked: root.cycleUser(1)
                        background: Rectangle {
                            radius: 8
                            color: parent.hovered ? root.withAlpha(root.palColor4, 0.20) : root.inputBgCol
                            border.width: 1
                            border.color: root.borderCol
                        }
                        contentItem: Text {
                            text: parent.text
                            color: root.textCol
                            font.family: root.themeFont
                            font.pixelSize: 14
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                // Password field
                TextField {
                    id: passwordInput
                    Layout.fillWidth: true
                    implicitHeight: 40
                    echoMode: TextInput.Password
                    placeholderText: "Contraseña"
                    placeholderTextColor: root.mutedCol
                    color: root.textCol
                    font.family: root.themeFont
                    font.pixelSize: 14
                    leftPadding: 12
                    rightPadding: 12
                    focus: true

                    background: Rectangle {
                        radius: 8
                        color: root.inputBgCol
                        border.width: 1
                        border.color: passwordInput.activeFocus ? root.accentCol : root.borderCol
                    }

                    Keys.onReturnPressed: root.doLogin()
                    Keys.onEnterPressed: root.doLogin()
                }

                // Login button
                Button {
                    Layout.fillWidth: true
                    implicitHeight: 38
                    text: "Entrar"
                    onClicked: root.doLogin()

                    background: Rectangle {
                        radius: 8
                        color: parent.hovered ? root.withAlpha(root.palColor12, 0.85) : root.accentCol
                    }
                    contentItem: Text {
                        text: parent.text
                        color: root.palBackground
                        font.family: root.themeFont
                        font.pixelSize: 14
                        font.weight: Font.Bold
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: root.errorMessage.length > 0
                    text: root.errorMessage
                    color: root.errorCol
                    font.family: root.themeFont
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }

        // 3. Session & Power Bar
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: barRow.implicitHeight + 20
            radius: 16
            color: root.surfaceCol
            border.width: 1
            border.color: root.borderCol

            RowLayout {
                id: barRow
                anchors.fill: parent
                anchors.margins: 10
                spacing: 6

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 32
                    text: root.currentSessionName()
                    onClicked: root.cycleSession()
                    background: Rectangle {
                        radius: 8
                        color: parent.hovered ? root.withAlpha(root.palColor4, 0.20) : root.inputBgCol
                        border.width: 1
                        border.color: root.borderCol
                    }
                    contentItem: Text {
                        text: parent.text
                        color: root.textCol
                        font.family: root.themeFont
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                }

                Button {
                    text: "Susp"
                    implicitWidth: 52
                    implicitHeight: 32
                    onClicked: sddm.suspend()
                    background: Rectangle {
                        radius: 8
                        color: parent.hovered ? root.withAlpha(root.palColor4, 0.20) : root.inputBgCol
                        border.width: 1
                        border.color: root.borderCol
                    }
                    contentItem: Text {
                        text: parent.text
                        color: root.mutedCol
                        font.family: root.themeFont
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    text: "Reini"
                    implicitWidth: 52
                    implicitHeight: 32
                    onClicked: sddm.reboot()
                    background: Rectangle {
                        radius: 8
                        color: parent.hovered ? root.withAlpha(root.palColor4, 0.20) : root.inputBgCol
                        border.width: 1
                        border.color: root.borderCol
                    }
                    contentItem: Text {
                        text: parent.text
                        color: root.mutedCol
                        font.family: root.themeFont
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    text: "Apag"
                    implicitWidth: 52
                    implicitHeight: 32
                    onClicked: sddm.powerOff()
                    background: Rectangle {
                        radius: 8
                        color: parent.hovered ? root.withAlpha(root.palColor1, 0.25) : root.inputBgCol
                        border.width: 1
                        border.color: parent.hovered ? root.errorCol : root.borderCol
                    }
                    contentItem: Text {
                        text: parent.text
                        color: parent.hovered ? root.errorCol : root.mutedCol
                        font.family: root.themeFont
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
