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
    property color cAccent: (config && config.accentColor) ? config.accentColor : "#eedd22"
    property color cText:   (config && config.textColor)   ? config.textColor   : "#000000"
    property color cMuted:  (config && config.textMuted)   ? config.textMuted   : "#7f8c8d"
    property string fMain:  (config && config.fontMain)    ? config.fontMain    : "HarmonyOS Sans"
    property string fInput: (config && config.fontInput)   ? config.fontInput   : "Exo 2"
    property string fClock: (config && config.fontClock)   ? config.fontClock   : "Orbitron"
    property string bgSrc:  (config && config.background)  ? config.background  : "Background.jpg"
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

    // ===== ORIGINIUM EFFECTS =====
    Canvas {
        id: fxCanvas
        anchors.fill: parent
        z: 1
        property var shards: []
        property int count: 80
        function init() {
            shards = []
            for (var i=0;i<count;i++)
                shards.push({ x: Math.random()*width, y: Math.random()*height,
                    s: Math.random()*6+3, sp: Math.random()*0.6+0.2,
                            rot: Math.random()*Math.PI*2, rs: (Math.random()-0.5)*0.02,
                            a: Math.random()*0.5+0.15 })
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
                ctx.moveTo(0,-f.s); ctx.lineTo(f.s*0.6,0)
                ctx.lineTo(0,f.s); ctx.lineTo(-f.s*0.6,0)
                ctx.closePath()
                ctx.fillStyle = "rgba(255,230,0," + f.a + ")"
                ctx.fill()
                ctx.restore()
                f.y -= f.sp; f.rot += f.rs
                if (f.y < -10) { f.y = height+10; f.x = Math.random()*width }
            }
        }
        Timer { interval: 10; running: true; repeat: true; onTriggered: fxCanvas.requestPaint() }
        Component.onCompleted: init()
    }

    // ===== CLOCK + RADAR EFFECT =====
    Item {
        id: clockOrbit
        anchors.top: parent.top; anchors.right: parent.right
        anchors.margins: 5
        width: 220; height: 220
        z: 10

        Canvas {
            id: hudCanvas
            anchors.fill: parent
            antialiasing: true
            property real sweep: 0

            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                var cx = width/2, cy = height/2, r = 105

                // Outer ring
                ctx.beginPath()
                ctx.arc(cx, cy, r, 0, Math.PI*2)
                ctx.strokeStyle = "#FFE60040"; ctx.lineWidth = 1; ctx.stroke()

                // Dotted inner ring
                ctx.setLineDash([4, 6])
                ctx.beginPath()
                ctx.arc(cx, cy, r - 14, 0, Math.PI*2)
                ctx.strokeStyle = "#FFE60066"; ctx.lineWidth = 1; ctx.stroke()
                ctx.setLineDash([])

                // Tick marks
                for (var t = 0; t < 12; t++) {
                    var a = (t/12)*Math.PI*2 - Math.PI/2
                    ctx.beginPath()
                    ctx.moveTo(cx + Math.cos(a)*(r-2), cy + Math.sin(a)*(r-2))
                    ctx.lineTo(cx + Math.cos(a)*r, cy + Math.sin(a)*r)
                    ctx.strokeStyle = "#FFE600aa"; ctx.lineWidth = (t%3===0)?2:1; ctx.stroke()
                }

                // Radar sweep
                var sw = sweep
                ctx.save()
                ctx.translate(cx, cy)
                ctx.rotate(sw)
                var grad = ctx.createLinearGradient(0, 0, r, 0)
                grad.addColorStop(0, "#FFE60000")
                grad.addColorStop(1, "#FFE60055")
                ctx.beginPath()
                ctx.moveTo(0, 0)
                ctx.arc(0, 0, r, -0.5, 0)
                ctx.closePath()
                ctx.fillStyle = grad
                ctx.fill()
                // Line leading sweep
                ctx.beginPath(); ctx.moveTo(0,0); ctx.lineTo(r,0)
                ctx.strokeStyle = "#FFE600cc"; ctx.lineWidth = 1.5; ctx.stroke()
                ctx.restore()
            }

            Timer {
                interval: 33; running: true; repeat: true
                onTriggered: { hudCanvas.sweep += 0.04; hudCanvas.requestPaint() }
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 1
            Text {
                id: clockTime
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: fClock; font.pixelSize: 49; font.weight: Font.Bold
                color: "#2C2C2C"; style: Text.Outline; styleColor: "#ffffff"
                horizontalAlignment: Text.AlignHCenter
                Timer { interval: 1000; running: true; repeat: true;
                    onTriggered: clockTime.text = Qt.formatTime(new Date(), "hh:mm") }
                    Component.onCompleted: text = Qt.formatTime(new Date(), "hh:mm")
            }
            Text {
                id: clockDate
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: fMain; font.pixelSize: 13; font.weight: Font.Medium
                color: "#eedd22"; style: Text.Outline; styleColor: "#000000"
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
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: Math.min(pWidth, parent.width * 0.45)
        z: 10
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            color: "#2C2C2C"       // <-- color of the login panel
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
            anchors.topMargin: 34
            anchors.bottomMargin: 540
            spacing: 34

            // HEADER
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 15

                Item {
                    Layout.preferredWidth: 145           // <-- You can adjust the logo size here
                    Layout.preferredHeight: 145
                    Layout.alignment: Qt.AlignHCenter
                    Image {
                        anchors.fill: parent
                        source: "Endfield_Industries.png"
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
                    border.color: usernameInput.activeFocus ? "#fcff25" : "transparent"  // <-- color of the border input area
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
                    border.color: passwordInput.activeFocus ? "#fcff25" : "transparent"  // <-- color of the border input area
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
                    color: mouseAreaLogin.containsMouse ? "#ffbf00" : cAccent// <-- color of the login button (main and mouse area)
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
            text: "Arknights: Endfield | Endministrator"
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
            border.color: "#fcff25"
            border.width: 2

            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#fcff25" }
                GradientStop { position: 0.2; color: "#fcff25" }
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
                        color: mouseAreaSession.containsMouse ? "#79e6e8" : "transparent"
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
