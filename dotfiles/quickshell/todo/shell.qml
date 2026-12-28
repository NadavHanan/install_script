// Todoist window, opened by bin/todo. All API calls go through bin/todoist.
//   type + Enter: add    Down/Up + Enter, or click: complete    Escape: close
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root

    property var tasks: []
    property bool loaded: false
    property int pending: 0

    readonly property color fg: "#ffffff"
    readonly property color dim: "#8a8a8a"
    readonly property color accent: "#ffffff"
    readonly property color late: "#ff5555"

    function run(args) {
        pending++;
        action.createObject(root, { command: ["todoist", ...args], running: true });
    }
    function add() {
        const text = input.text.trim();
        if (text === "") return;
        input.clear();
        run(["add", text]);
    }
    function complete(i) {
        const id = tasks[i].id;
        tasks = tasks.filter(t => t.id !== id);
        list.currentIndex = -1;
        run(["done", id]);
    }

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top   // notifications stay above it
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    color: "#aa000000"

    Process {
        id: loader
        command: ["todoist", "list"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                if (text === "") return;   // failed: todoist already notified
                // Skip results that an action still in flight would make stale.
                if (root.pending === 0) root.tasks = JSON.parse(text);
                root.loaded = true;
            }
        }
    }

    Component {
        id: action
        Process {
            onExited: {
                root.pending--;
                if (root.pending === 0) loader.running = true;
                destroy();
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Qt.quit()
    }

    Rectangle {
        anchors.centerIn: parent
        width: 560
        height: content.height + 32
        color: "black"
        border { color: root.accent; width: 1 }

        // Right to left: text, checkboxes and dates are all mirrored.
        LayoutMirroring.enabled: true
        LayoutMirroring.childrenInherit: true

        MouseArea { anchors.fill: parent }   // clicks inside do not close

        Column {
            id: content
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
            spacing: 12

            TextInput {
                id: input
                width: parent.width
                focus: true
                clip: true
                color: root.fg
                selectionColor: root.accent
                horizontalAlignment: TextInput.AlignLeft   // mirrored to the right
                font { family: "monospace"; pixelSize: 18 }

                Keys.onEscapePressed: Qt.quit()
                Keys.onDownPressed: list.currentIndex = Math.min(list.currentIndex + 1, list.count - 1)
                Keys.onUpPressed: list.currentIndex = Math.max(list.currentIndex - 1, -1)
                onTextEdited: list.currentIndex = -1
                onAccepted: list.currentIndex >= 0 ? root.complete(list.currentIndex) : root.add()

                Text {
                    visible: input.text === ""
                    width: parent.width
                    text: "משימה חדשה…"
                    color: root.dim
                    font: input.font
                    horizontalAlignment: Text.AlignLeft
                }
            }

            Rectangle { width: parent.width; height: 1; color: root.dim }

            Text {
                visible: list.count === 0
                width: parent.width
                text: root.loaded ? "אין משימות" : "טוען…"
                color: root.dim
                font { family: "monospace"; pixelSize: 15 }
                horizontalAlignment: Text.AlignLeft
            }

            ListView {
                id: list
                width: parent.width
                height: Math.min(contentHeight, 400)
                clip: true
                currentIndex: -1
                model: root.tasks

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool active: ListView.isCurrentItem || mouse.containsMouse

                    width: list.width
                    height: name.height + 14
                    color: active ? "#222222" : "transparent"

                    Rectangle {
                        id: box
                        anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                        width: 14
                        height: 14
                        color: "transparent"
                        border { color: row.active ? root.accent : root.dim; width: 2 }
                    }
                    Text {
                        id: name
                        anchors { left: box.right; right: when.left; margins: 12; verticalCenter: parent.verticalCenter }
                        text: row.modelData.content
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        color: root.fg
                        font { family: "monospace"; pixelSize: 15 }
                        horizontalAlignment: Text.AlignLeft
                    }
                    Text {
                        id: when
                        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        text: row.modelData.when
                        color: row.modelData.overdue ? root.late : root.dim
                        font { family: "monospace"; pixelSize: 13 }
                    }
                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.complete(row.index)
                    }
                }
            }
        }
    }
}
