// ╔═══════════════════════════════════════════════════════════════════════════════╗
// ║Edit carefully, I’ve included title and description tags to make the editing   ║
// ║process easier for you. Also, don’t forget to include the copyright information║
// ║in the “copyright” tag. For example, if you’re creating a theme based on an    ║
// ║anime or game, be sure to mention the title and the character name.            ║
// ║                                                                               ║
// ║                     ©13atm01 alias Andi Trisna Mukti                         ║
// ╚═══════════════════════════════════════════════════════════════════════════════╝
import QtQuick 2.15
import QtQuick.Layouts 1.15
import SddmComponents 2.0
import "components"

Rectangle {
    id: root
    width: 1920
    height: 1080

    property color cPanel:  (config && config.panelColor)  ? config.panelColor  : "#ffffff"
    property color cAccent: (config && config.accentColor) ? config.accentColor : "#00d4ff"
    property color cText:   (config && config.textColor)   ? config.textColor   : "#000000"
    property color cMuted:  (config && config.textMuted)   ? config.textMuted   : "#7f8c8d"
    property string fMain:  (config && config.fontMain)    ? config.fontMain    : "HarmonyOS Sans"
    property string fInput: (config && config.fontInput)   ? config.fontInput   : "Exo 2"
    property string fClock: (config && config.fontClock)   ? config.fontClock   : "Orbitron"
    property string bgSrc:  (config && config.background)  ? config.background  : "Background.png"
    property int   pWidth:  (config && config.panelWidth)  ? parseInt(config.panelWidth)  : 440  // <-- width of the login panel
    property real  pOpacity:(config && config.panelOpacity)? parseFloat(config.panelOpacity): 0.18

    property int selectedSessionIndex: 0
    Component.onCompleted: {
        if (typeof sessionModel !== 'undefined' && sessionModel.lastIndex >= 0)
            root.selectedSessionIndex = sessionModel.lastIndex
    }

    // ===== BACKGROUND =====
    Image {
        anchors.fill: parent
        source: bgSrc
        fillMode: Image.PreserveAspectCrop
    }

    // ===== SPARKLE EFFECTS =====
    Canvas {
        id: fxCanvas
        anchors.fill: parent
        z: 1
        property var shards: []
        property int count: 80
        function init() {
            shards = []
            // 3-color star (Pink, Gold, Bright blue)
            var colors = ["rgba(233,30,140,", "rgba(255,215,0,", "rgba(0,212,255,"]
            for (var i=0;i<count;i++)
                shards.push({ x: Math.random()*width, y: Math.random()*height,
                    s: Math.random()*8+7, sp: Math.random()*0.6+0.2,
                            rot: Math.random()*Math.PI*2, rs: (Math.random()-0.5)*0.02,
                            a: Math.random()*0.5+0.15,
                            color: colors[Math.floor(Math.random()*3)] })
        }
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0,0,width,height)
            for (var i=0;i<shards.length;i++) {
                var f = shards[i]
                ctx.save()
                ctx.translate(f.x, f.y)
                ctx.rotate(f.rot)
                ctx.beginPath()
                ctx.moveTo(0, -f.s)
                ctx.quadraticCurveTo(0, 0, f.s, 0)
                ctx.quadraticCurveTo(0, 0, 0, f.s)
                ctx.quadraticCurveTo(0, 0, -f.s, 0)
                ctx.quadraticCurveTo(0, 0, 0, -f.s)
                ctx.closePath()
                ctx.fillStyle = f.color + f.a + ")"
                ctx.fill()
                ctx.restore()
                f.y -= f.sp; f.rot += f.rs
                if (f.y < -10) { f.y = height+10; f.x = Math.random()*width }
            }
        }
        Timer { interval: 10; running: true; repeat: true; onTriggered: fxCanvas.requestPaint() }
        Component.onCompleted: init()
    }

    // ===== CLOCK + MUSIC NOTES EFFECT =====
    Item {
        id: clockOrbit
        anchors.top: parent.top; anchors.left: parent.left
        anchors.margins: 5
        width: 230; height: 230
        z: 10

        Canvas {
            id: noteCanvas
            anchors.fill: parent
            antialiasing: true
            property real angle: 0

            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                var cx = width / 2
                var cy = height / 2
                var r = 97  // <-- Radius orbit

                // Ring
                ctx.beginPath()
                ctx.arc(cx, cy, r, 0, Math.PI * 2)
                ctx.strokeStyle = "#9B59B630"
                ctx.lineWidth = 2
                ctx.stroke()

                // 3 note music
                var notes = ["♪", "♫", "♬"]
                var colors = ["#e91e8c", "#9b59b6", "#00d4ff"]  // <-- Pink, Purple, Bright Blue

                for (var i = 0; i < 3; i++) {
                    var noteAngle = angle + (i * Math.PI * 2 / 3)
                    var nx = cx + Math.cos(noteAngle) * r
                    var ny = cy + Math.sin(noteAngle) * r

                    ctx.save()
                    ctx.translate(nx, ny)
                    ctx.rotate(noteAngle + Math.PI / 2)

                    ctx.font = "bold 30px '" + root.fClock + "'"
                    ctx.fillStyle = colors[i]
                    ctx.textAlign = "center"
                    ctx.textBaseline = "middle"
                    ctx.fillText(notes[i], 0, 0)
                    ctx.restore()
                }

                angle += 0.03   // <-- Rotational speed
            }

            Timer { interval: 33; running: true; repeat: true; onTriggered: noteCanvas.requestPaint() }
        }

        Column {
            anchors.centerIn: parent
            spacing: 1
            Text {
                id: clockTime
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: fClock; font.pixelSize: 47; font.weight: Font.Bold
                color: "#ffffff"
                style: Text.Outline; styleColor: "#2c1b3d"
                horizontalAlignment: Text.AlignHCenter
                Timer { interval: 1000; running: true; repeat: true;
                    onTriggered: clockTime.text = Qt.formatTime(new Date(), "hh:mm") }
                    Component.onCompleted: text = Qt.formatTime(new Date(), "hh:mm")
            }
            Text {
                id: clockDate
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: fMain; font.pixelSize: 14
                color: "#000000"
                style: Text.Outline; styleColor: cAccent
                horizontalAlignment: Text.AlignHCenter
                Timer { interval: 60000; running: true; repeat: true;
                    onTriggered: clockDate.text = Qt.formatDate(new Date(), "dddd, dd MMMM yyyy") }
                    Component.onCompleted: text = Qt.formatDate(new Date(), "dddd, dd MMMM yyyy")
            }
        }
    }

    // ===== LOGIN PANEL =====
    Rectangle {
        id: loginPanel
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: Math.min(pWidth, parent.width * 0.45)
        z: 10
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            color: "#8e44ad"       // <-- color of the login panel
            opacity: 0.96          // <-- You can adjust the transparency in here
        }
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.color: "#ffffff"
            border.width: 2
        }

        // ===== HEADER (Logo + Text) =====
        ColumnLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: 56
            anchors.topMargin: 30
            anchors.bottomMargin: 540
            spacing: 30

            // HEADER
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 15

                Item {
                    Layout.preferredWidth: 152           // <-- You can adjust the logo size here
                    Layout.preferredHeight: 152
                    Layout.alignment: Qt.AlignHCenter
                    Image {
                        anchors.fill: parent
                        source: "TGCC.png"
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }
                }

                Column {
                    spacing: 5
                    Layout.alignment: Qt.AlignHCenter
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "OPERATOR"
                        font.family: fMain; font.pixelSize: 30; font.weight: Font.Bold
                        color: "#ffffff"; horizontalAlignment: Text.AlignHCenter
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "AUTHENTICATION REQUIRED"
                        font.family: fMain; font.pixelSize: 15
                        color: "#ffffff"; horizontalAlignment: Text.AlignHCenter
                    }
                }

                Rectangle {
                    Layout.fillWidth: true; height: 2
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.5; color: "#ffffff" }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }
            }

            // ===== INPUT AREA =====
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 18

                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 45; radius: 14       // <-- input area roundness level
                    color: "#e6e6e6"          // <-- color of the input area
                    border.color: usernameInput.activeFocus ? cAccent : "transparent"  // <-- color of the border input area
                    border.width: 2.5
                    TextInput {
                        id: usernameInput
                        anchors.fill: parent; anchors.margins: 15
                        font.family: fInput; font.pixelSize: 16; color: cText
                        verticalAlignment: TextInput.AlignVCenter
                        selectByMouse: true
                        onAccepted: passwordInput.forceActiveFocus()
                    }
                    Text {
                        visible: usernameInput.text.length === 0
                        anchors.left: parent.left; anchors.leftMargin: 15
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Username"; color: cMuted; font.family: fInput; font.pixelSize: 16
                    }
                }

                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 45; radius: 14       // <-- input area roundness level
                    color: "#e6e6e6"           // <-- color of the input area
                    border.color: passwordInput.activeFocus ? cAccent : "transparent"  // <-- color of the border input area
                    border.width: 2.5
                    TextInput {
                        id: passwordInput
                        anchors.fill: parent
                        anchors.leftMargin: 15; anchors.rightMargin: 45
                        font.family: fInput; font.pixelSize: 16; color: cText
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        selectByMouse: true
                        onAccepted: sddm.login(usernameInput.text, passwordInput.text, root.selectedSessionIndex)
                    }
                    Text {
                        visible: passwordInput.text.length === 0
                        anchors.left: parent.left; anchors.leftMargin: 15
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Password"; color: cMuted; font.family: fInput; font.pixelSize: 16
                    }
                    Image {
                        id: eyeIcon
                        anchors.right: parent.right; anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 20; height: 20
                        source: passwordInput.echoMode === TextInput.Password ? "eye-off.svg" : "eye.svg"
                        opacity: mouseAreaEye.containsMouse ? 1.0 : 0.6
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                    }
                    MouseArea {
                        id: mouseAreaEye
                        anchors.fill: eyeIcon
                        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            passwordInput.echoMode = passwordInput.echoMode === TextInput.Password ? TextInput.Normal : TextInput.Password
                            passwordInput.forceActiveFocus()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 47; radius: 14
                    color: mouseAreaLogin.containsMouse ? "#3498db" : "#17bfe3"// <-- color of the login button (main and mouse area)
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Text {
                        anchors.centerIn: parent; text: "Login"
                        font.family: fMain; font.pixelSize: 17; font.weight: Font.Bold; color: "#ffffff"
                    }
                    MouseArea {
                        id: mouseAreaLogin
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: sddm.login(usernameInput.text, passwordInput.text, root.selectedSessionIndex)
                    }
                }

                Text {
                    id: errorMsg
                    text: ""; font.family: fMain; font.pixelSize: 13; color: "#e74c3c"
                    Layout.alignment: Qt.AlignHCenter; visible: text !== ""
                }
            }
        }

        // ===== SYSTEM BUTTON =====
        Row {
            id: systemButtonsRow
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 40
            spacing: 17
            z: 11

            SystemButton { iconSource: "../power.svg";    tooltipText: "Shutdown"; onClicked: sddm.powerOff() }
            SystemButton { iconSource: "../restart.svg";  tooltipText: "Restart";  onClicked: sddm.reboot() }
            SystemButton { iconSource: "../sleep.svg";    tooltipText: "Sleep";    onClicked: sddm.suspend() }
            SystemButton { iconSource: "../settings.svg"; tooltipText: "Session";  onClicked: sessionPopup.visible = !sessionPopup.visible }
        }

        // ===== COPYRIGHT =====
        Text {
            text: "Arknights: Endfield | Liino"
            font.family: fMain
            font.pixelSize: 14
            font.weight: Font.Medium
            font.letterSpacing: 1.5
            color: "#ffffff"
            opacity: 1
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 13
            z: 11
        }

        // ===== SESSION POPUP =====
        Rectangle {
            id: sessionPopup
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: systemButtonsRow.top
            anchors.bottomMargin: 12
            width: parent.width - 100
            height: sessionRepeater.count * 45 + 20
            radius: 12
            z: 20
            visible: false
            clip: true

            color: "#1e293bd9"
            border.color: cAccent
            border.width: 2

            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: cAccent }
                GradientStop { position: 0.2; color: cAccent }
                GradientStop { position: 0.9; color: "#ffffff" }
            }

            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }

            Column {
                anchors.fill: parent; anchors.margins: 10; spacing: 5
                Repeater {
                    id: sessionRepeater
                    model: sessionModel
                    Rectangle {
                        width: sessionPopup.width - 20; height: 40; radius: 8
                        color: mouseAreaSession.containsMouse ? "#ff69b4" : "transparent"
                        Behavior on color { ColorAnimation { duration: 150 } }
                        Text {
                            anchors.centerIn: parent; text: model.name
                            font.family: fMain; font.pixelSize: 13; font.weight: Font.Medium; color: "#000000"
                        }
                        MouseArea {
                            id: mouseAreaSession
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: { root.selectedSessionIndex = index; sessionPopup.visible = false }
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() { errorMsg.text = "Login failed. Check your username or password" }
        function onLoginSucceeded() { }
    }
}
