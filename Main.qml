import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import Qt5Compat.GraphicalEffects

Window {
    id: root
    width: 700
    height: 620
    visible: true
    title: "Tic Tac Toe"
    color: "#0f0f1a"

    property string player1: ""
    property string player2: ""
    property bool gameStarted: false
    property bool next: false
    property bool fPlayer: true
    property int score1: 0
    property int score2: 0
    property int drawCount: 0
    property var winLine: []

    // ── Score bump animation ─────────────────────────────────────────
    function bumpScore(itemId) {
        itemId.scale = 1.6
        scaleBack.target = itemId
        scaleBack.start()
    }

    // ── Win check ─────────────────────────────────────────────────────
    function checkWin() {
        var lines = [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]]
        for (var i = 0; i < lines.length; i++) {
            var a = lines[i][0], b = lines[i][1], c = lines[i][2]
            var vA = repeater2.itemAt(a).boxText.text
            var vB = repeater2.itemAt(b).boxText.text
            var vC = repeater2.itemAt(c).boxText.text
            if (vA !== "" && vA === vB && vA === vC) {
                gameStarted = false
                next = false
                winLine = [a, b, c]
                highlightWin()
                var sym = vA
                var who = (sym === player1) ? "Player 1" : "Player 2"
                if (sym === player1) { score1++; bumpScore(score1Text) }
                else                 { score2++; bumpScore(score2Text) }
                Qt.callLater(function() {
                    popup.ptext = who + " wins! 🎉"
                    popup.isWin = true
                    next = false
                    popup.open()
                })
                return true
            }
        }
        var full = true
        for (var j = 0; j < 9; j++) {
            if (repeater2.itemAt(j).boxText.text === "") { full = false; break }
        }
        if (full) {
            gameStarted = false; next = false
            drawCount++
            popup.ptext = "It's a draw! 🤝"
            popup.isWin = false
            popup.open()
            return true
        }
        return false
    }

    function highlightWin() {
        for (var i = 0; i < 9; i++) {
            var cell = repeater2.itemAt(i)
            if (winLine.indexOf(i) !== -1) cell.winGlow = true
            else cell.dimmed = true
        }
    }

    function resetBoard() {
        for (var i = 0; i < 9; i++) {
            var cell = repeater2.itemAt(i)
            cell.boxText.text = ""
            cell.winGlow  = false
            cell.dimmed   = false
            cell.appeared = false
        }
        winLine = []
        fPlayer = true
        turnIndicator.updateTurn()
    }

    // ── Easing back from score bump ────────────────────────────────────
    NumberAnimation {
        id: scaleBack
        property: "scale"
        to: 1.0
        duration: 350
        easing.type: Easing.OutElastic
    }

    // ═══════════════════════════════════════════════════════════════════
    // BACKGROUND GRID (subtle)
    // ═══════════════════════════════════════════════════════════════════
    Canvas {
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d")
            ctx.strokeStyle = "#1a1a2e"
            ctx.lineWidth = 1
            for (var x = 0; x < width; x += 40) {
                ctx.beginPath(); ctx.moveTo(x,0); ctx.lineTo(x,height); ctx.stroke()
            }
            for (var y = 0; y < height; y += 40) {
                ctx.beginPath(); ctx.moveTo(0,y); ctx.lineTo(width,y); ctx.stroke()
            }
        }
    }

    // ═══════════════════════════════════════════════════════════════════
    // MAIN LAYOUT
    // ═══════════════════════════════════════════════════════════════════
    Column {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        // ── Animated title ──────────────────────────────────────────
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 0

            Repeater {
                model: ["T","i","c"," ","T","a","c"," ","T","o","e"]
                delegate: Text {
                    text: modelData
                    font.pixelSize: 36
                    font.bold: true
                    font.family: "Arial"
                    color: {
                        var colors = ["#ff4d6d","#ff6b35","#ffd93d","#6bcb77","#4ecdc4","#45b7d1","#a855f7","#ec4899","#f97316","#22c55e","#06b6d4"]
                        return colors[index % colors.length]
                    }
                    layer.enabled: true
                    layer.effect: Glow { radius: 6; samples: 12; color: parent.color; spread: 0.1 }

                    SequentialAnimation on y {
                        loops: Animation.Infinite
                        NumberAnimation { to: -8; duration: 600 + index * 40; easing.type: Easing.SineCurve }
                        NumberAnimation { to: 0;  duration: 600 + index * 40; easing.type: Easing.SineCurve }
                    }
                }
            }
        }

        // ── Score board ─────────────────────────────────────────────
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 420; height: 52
            radius: 16
            color: "#16213e"
            border.color: "#2a2a5a"; border.width: 1

            Row {
                anchors.centerIn: parent
                spacing: 0

                Column {
                    width: 140
                    spacing: 2
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: player1 !== "" ? "P1 (" + player1 + ")" : "Player 1"
                        color: "#ff4d6d"; font.pixelSize: 12; font.bold: true
                    }
                    Text {
                        id: score1Text
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.score1
                        color: "#ff4d6d"; font.pixelSize: 22; font.bold: true
                        Behavior on scale { NumberAnimation { duration: 100 } }
                    }
                }

                Column {
                    width: 80; spacing: 2
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "DRAW"; color: "#888"; font.pixelSize: 10; font.bold: true
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.drawCount
                        color: "#aaa"; font.pixelSize: 18; font.bold: true
                    }
                }

                Column {
                    width: 140; spacing: 2
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: player2 !== "" ? "P2 (" + player2 + ")" : "Player 2"
                        color: "#4ecdc4"; font.pixelSize: 12; font.bold: true
                    }
                    Text {
                        id: score2Text
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.score2
                        color: "#4ecdc4"; font.pixelSize: 22; font.bold: true
                        Behavior on scale { NumberAnimation { duration: 100 } }
                    }
                }
            }
        }

        // ── Player select row ────────────────────────────────────────
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 20

            Repeater {
                id: repeater1
                model: ["Player 1","Player 2"]

                delegate: Row {
                    property alias combo: playerCombo
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData + ":"
                        color: index === 0 ? "#ff4d6d" : "#4ecdc4"
                        font.pixelSize: 14; font.bold: true
                    }

                    ComboBox {
                        id: playerCombo
                        model: ["Choose","X","O"]
                        currentIndex: 0
                        width: 90; height: 32

                        background: Rectangle {
                            radius: 8
                            color: playerCombo.pressed ? "#2a2a5a" : "#16213e"
                            border.color: index === 0 ? "#ff4d6d" : "#4ecdc4"
                            border.width: 1.5
                        }
                        contentItem: Text {
                            leftPadding: 10
                            text: playerCombo.displayText
                            color: "white"; font.pixelSize: 14
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            // Start button
            Rectangle {
                id: startBtn
                width: 90; height: 36; radius: 10
                property bool hov: false
                color: hov ? "#7c3aed" : "#5b21b6"
                border.color: "#a855f7"; border.width: 1.5
                enabled: !root.gameStarted

                layer.enabled: true
                layer.effect: Glow { radius: hov ? 10 : 0; samples: 16; color: "#a855f7" }

                Behavior on color { ColorAnimation { duration: 150 } }

                Text {
                    anchors.centerIn: parent
                    text: "START"; color: "white"
                    font.pixelSize: 13; font.bold: true; font.letterSpacing: 1
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: parent.hov = true
                    onExited:  parent.hov = false
                    onClicked: {
                        player1 = repeater1.itemAt(0).combo.currentText
                        player2 = repeater1.itemAt(1).combo.currentText
                        if (player1 === "Choose" || player2 === "Choose") {
                            popup.ptext = "Please choose symbols for both players!"
                            popup.isWin = false; next = false; popup.open()
                        } else if (player1 === player2) {
                            popup.ptext = "Players must choose different symbols!"
                            popup.isWin = false; next = false; popup.open()
                        } else {
                            popup.ptext = "Ready!\nPlayer 1: " + player1 + "  vs  Player 2: " + player2
                            popup.isWin = false; next = true; popup.open()
                        }
                    }
                }
            }
        }

        // ── Turn indicator ───────────────────────────────────────────
        Item {
            id: turnIndicator
            anchors.horizontalCenter: parent.horizontalCenter
            width: 260; height: 30
            visible: root.gameStarted

            function updateTurn() {
                turnSlide.stop()
                turnSlide.from = turnRect.x
                turnSlide.to   = root.fPlayer ? 10 : 150
                turnSlide.start()
                turnLabel.text = root.fPlayer
                    ? "Player 1's turn (" + root.player1 + ")"
                    : "Player 2's turn (" + root.player2 + ")"
                turnLabel.color = root.fPlayer ? "#ff4d6d" : "#4ecdc4"
            }

            Rectangle {
                id: turnRect
                x: 10; y: 5; width: 100; height: 20; radius: 10
                color: root.fPlayer ? "#ff4d6d22" : "#4ecdc422"
                border.color: root.fPlayer ? "#ff4d6d" : "#4ecdc4"; border.width: 1
                NumberAnimation on x { id: turnSlide; duration: 300; easing.type: Easing.OutCubic }
            }

            Text {
                id: turnLabel
                anchors.centerIn: parent
                font.pixelSize: 13; font.bold: true
                color: "#ff4d6d"
            }
        }

        // ── Game board ───────────────────────────────────────────────
        Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            columns: 3; rows: 3
            spacing: 6

            Repeater {
                id: repeater2
                model: 9

                delegate: Rectangle {
                    id: gameBox
                    property alias boxText: symText
                    property bool winGlow:  false
                    property bool dimmed:   false
                    property bool appeared: false

                    width: 90; height: 90
                    radius: 12
                    color: winGlow ? "#1e3a1e" : (dimmed ? "#0d0d1a" : hoverRect.containsMouse ? "#1a1a3e" : "#12122a")
                    border.color: winGlow ? "#22c55e" : (dimmed ? "#1a1a2e" : "#2a2a5a")
                    border.width: winGlow ? 2 : 1
                    opacity: dimmed ? 0.4 : 1.0

                    Behavior on color   { ColorAnimation { duration: 200 } }
                    Behavior on opacity { NumberAnimation { duration: 300 } }

                    layer.enabled: winGlow
                    layer.effect: Glow { radius: 12; samples: 16; color: "#22c55e"; spread: 0.2 }

                    // Win pulse
                    SequentialAnimation on scale {
                        running: gameBox.winGlow; loops: Animation.Infinite
                        NumberAnimation { to: 1.06; duration: 400 }
                        NumberAnimation { to: 1.0;  duration: 400 }
                    }

                    MouseArea {
                        id: hoverRect
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: (root.gameStarted && symText.text === "") ? Qt.PointingHandCursor : Qt.ArrowCursor

                        onClicked: {
                            if (!root.gameStarted) return
                            if (symText.text !== "") {
                                shakeAnim.start(); return
                            }
                            symText.text = root.fPlayer ? root.player1 : root.player2
                            gameBox.appeared = true
                            popAnim.start()
                            if (checkWin()) return
                            root.fPlayer = !root.fPlayer
                            turnIndicator.updateTurn()
                        }
                    }

                    // Symbol pop-in
                    SequentialAnimation {
                        id: popAnim
                        NumberAnimation { target: gameBox; property: "scale"; from: 0.7; to: 1.15; duration: 120 }
                        NumberAnimation { target: gameBox; property: "scale"; to: 1.0;  duration: 120; easing.type: Easing.OutBounce }
                    }

                    // Shake on invalid
                    SequentialAnimation {
                        id: shakeAnim
                        NumberAnimation { target: gameBox; property: "x"; to: gameBox.x+8;  duration: 50 }
                        NumberAnimation { target: gameBox; property: "x"; to: gameBox.x-8;  duration: 50 }
                        NumberAnimation { target: gameBox; property: "x"; to: gameBox.x+5;  duration: 40 }
                        NumberAnimation { target: gameBox; property: "x"; to: gameBox.x-5;  duration: 40 }
                        NumberAnimation { target: gameBox; property: "x"; to: gameBox.x;    duration: 40 }
                    }

                    Text {
                        id: symText
                        anchors.centerIn: parent
                        text: ""
                        font.pixelSize: 38; font.bold: true
                        color: text === "X" ? "#ff4d6d" : "#4ecdc4"
                        opacity: text !== "" ? 1 : 0

                        Behavior on opacity { NumberAnimation { duration: 150 } }

                        layer.enabled: text !== ""
                        layer.effect: Glow {
                            radius: 8; samples: 12
                            color: symText.text === "X" ? "#ff4d6d" : "#4ecdc4"
                            spread: 0.15
                        }
                    }
                }
            }
        }

        // ── Bottom row: Reset ────────────────────────────────────────
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16

            Rectangle {
                width: 120; height: 32; radius: 8
                property bool hov: false
                color: hov ? "#374151" : "#1f2937"
                border.color: "#4b5563"; border.width: 1
                visible: root.gameStarted || root.score1 > 0 || root.score2 > 0

                Text { anchors.centerIn: parent; text: "New Round"; color: "#9ca3af"; font.pixelSize: 12; font.bold: true }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: parent.hov = true; onExited: parent.hov = false
                    onClicked: {
                        resetBoard()
                        root.gameStarted = true
                        turnIndicator.updateTurn()
                    }
                }
            }

            Rectangle {
                width: 120; height: 32; radius: 8
                property bool hov: false
                color: hov ? "#7f1d1d" : "#450a0a"
                border.color: "#b91c1c"; border.width: 1
                visible: root.score1 > 0 || root.score2 > 0 || root.drawCount > 0

                Text { anchors.centerIn: parent; text: "Reset Scores"; color: "#fca5a5"; font.pixelSize: 12; font.bold: true }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: parent.hov = true; onExited: parent.hov = false
                    onClicked: {
                        root.score1 = 0; root.score2 = 0; root.drawCount = 0
                        root.gameStarted = false
                        resetBoard()
                        repeater1.itemAt(0).combo.currentIndex = 0
                        repeater1.itemAt(1).combo.currentIndex = 0
                        startBtn.enabled = true
                    }
                }
            }
        }
    }

    // ═══════════════════════════════════════════════════════════════════
    // POPUP
    // ═══════════════════════════════════════════════════════════════════
    Popup {
        id: popup
        property string ptext: ""
        property bool isWin: false

        width: 340; height: 220
        x: (root.width  - width)  / 2
        y: (root.height - height) / 2
        modal: true; focus: true
        closePolicy: Popup.CloseOnEscape

        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            NumberAnimation { property: "scale";   from: 0.8; to: 1; duration: 250; easing.type: Easing.OutBack }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 150 }
            NumberAnimation { property: "scale";   from: 1; to: 0.85; duration: 150 }
        }

        background: Rectangle {
            radius: 20
            color: "#16213e"
            border.color: popup.isWin ? "#22c55e" : "#a855f7"
            border.width: 2
            layer.enabled: true
            layer.effect: Glow { radius: 20; samples: 24; color: popup.isWin ? "#22c55e" : "#a855f7"; spread: 0.05 }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 10

            // Particle burst on win
            Item {
                Layout.alignment: Qt.AlignHCenter
                width: 300; height: 40
                visible: popup.isWin

                Repeater {
                    model: 12
                    delegate: Rectangle {
                        property real angle: index * 30 * Math.PI / 180
                        width: 6; height: 6; radius: 3
                        x: 147
                        y: 17
                        color: Qt.hsla(index / 12, 0.9, 0.6, 1)

                        SequentialAnimation on x {
                            running: popup.isWin && popup.visible; loops: 1
                            PauseAnimation { duration: index * 20 }
                            NumberAnimation { to: 147 + Math.cos(angle) * 60; duration: 400; easing.type: Easing.OutCubic }
                            NumberAnimation { to: 147 + Math.cos(angle) * 80; duration: 300 }
                        }
                        SequentialAnimation on y {
                            running: popup.isWin && popup.visible; loops: 1
                            PauseAnimation { duration: index * 20 }
                            NumberAnimation { to: 17 + Math.sin(angle) * 28; duration: 400; easing.type: Easing.OutCubic }
                            NumberAnimation { to: 17 + Math.sin(angle) * 40; duration: 300 }
                        }
                        NumberAnimation on opacity { running: popup.isWin && popup.visible; from: 1; to: 0; duration: 700;
                             }
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: popup.isWin ? "🏆 Result" : "ℹ Info"
                color: popup.isWin ? "#ffd93d" : "#a855f7"
                font.pixelSize: 20; font.bold: true
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                text: popup.ptext
                color: "white"; font.pixelSize: 15
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: 16

                // Cancel / Close
                Rectangle {
                    width: 100; height: 36; radius: 10
                    property bool hov: false
                    color: hov ? "#374151" : "#1f2937"
                    border.color: "#6b7280"; border.width: 1
                    Text { anchors.centerIn: parent; text: "Close"; color: "#d1d5db"; font.pixelSize: 13; font.bold: true }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true
                        onEntered: parent.hov = true; onExited: parent.hov = false
                        onClicked: popup.close()
                    }
                }

                // OK / Play
                Rectangle {
                    width: 100; height: 36; radius: 10
                    property bool hov: false
                    color: hov ? "#7c3aed" : "#5b21b6"
                    border.color: "#a855f7"; border.width: 1.5

                    layer.enabled: true
                    layer.effect: Glow { radius: hov ? 10 : 0; samples: 16; color: "#a855f7" }

                    Text { anchors.centerIn: parent; text: next ? "Let's Play!" : "OK"; color: "white"; font.pixelSize: 13; font.bold: true }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true
                        onEntered: parent.hov = true; onExited: parent.hov = false
                        onClicked: {
                            if (next) {
                                root.gameStarted = true
                                startBtn.enabled = false
                                resetBoard()
                                turnIndicator.updateTurn()
                                popup.close()
                            } else {
                                popup.close()
                            }
                        }
                    }
                }
            }
        }
    }
}
