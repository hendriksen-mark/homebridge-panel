import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Popup {
    id: root

    property var options: []
    property string selectedValue: ""
    property string query: ""
    readonly property var matches: {
        const search = query.trim().toLowerCase();
        return options.filter(o => String(o.label).toLowerCase().includes(search)
                               || String(o.value).toLowerCase().includes(search));
    }
    signal selected(var value)

    function choose(choices, value) {
        options = choices;
        selectedValue = String(value);
        query = "";
        list.positionViewAtBeginning();
        open();
    }

    anchors.centerIn: Overlay.overlay
    width: Math.min(Theme.s(500), parent ? parent.width - 32 : Theme.s(500))
    height: Math.min(Theme.s(600), parent ? parent.height - 32 : Theme.s(600))
    padding: Theme.s(20)
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    Overlay.modal: Rectangle {
        color: Qt.rgba(0, 0, 0, 0.35)
    }
    background: Rectangle {
        radius: 18
        color: Theme.tile
    }

    contentItem: ColumnLayout {
        spacing: Theme.s(10)

        Text {
            Layout.fillWidth: true
            text: qsTr("Language")
            color: Theme.ink
            font.pixelSize: Theme.s(19)
            font.weight: Font.Medium
            Accessible.role: Accessible.Heading
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.s(10)

            Rectangle {
                objectName: "languageSearch"
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.s(48)
                radius: 10
                color: Theme.page
                border.color: activeFocus ? Theme.gold : Theme.line
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Search")
                Keys.onReturnPressed: openSearch()
                Keys.onSpacePressed: openSearch()

                function openSearch() {
                    keyboard.edit(qsTr("Search"), root.query, text => {
                        root.query = text;
                        list.positionViewAtBeginning();
                        return "";
                    }, { maxLength: 100, autoCapitalize: false });
                }

                Text {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.s(14)
                    anchors.rightMargin: Theme.s(14)
                    verticalAlignment: Text.AlignVCenter
                    text: root.query !== "" ? root.query : qsTr("Search")
                    elide: Text.ElideRight
                    color: root.query !== "" ? Theme.ink : Theme.muted
                    font.pixelSize: Theme.s(16)
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: parent.openSearch()
                }
            }

            PillButton {
                objectName: "languageSearchClear"
                visible: root.query !== ""
                text: qsTr("Clear")
                onClicked: {
                    root.query = "";
                    list.positionViewAtBeginning();
                }
            }
        }

        ListView {
            id: list
            objectName: "languageList"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.matches
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            delegate: Rectangle {
                id: option
                required property var modelData
                objectName: "language:" + modelData.value
                width: ListView.view.width
                height: Math.max(Theme.s(52), nameText.implicitHeight + Theme.s(20))
                radius: 8
                color: mouse.pressed ? Theme.tilePress : "transparent"
                border.color: activeFocus ? Theme.gold : "transparent"
                border.width: 2
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.label
                Accessible.checked: String(modelData.value) === root.selectedValue
                Keys.onReturnPressed: select()
                Keys.onSpacePressed: select()

                function select() {
                    root.close();
                    root.selected(modelData.value);
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.s(10)
                    anchors.rightMargin: Theme.s(18)
                    spacing: Theme.s(12)
                    LineIcon {
                        Layout.preferredWidth: Theme.s(24)
                        Layout.preferredHeight: Theme.s(24)
                        name: String(option.modelData.value) === root.selectedValue ? "radioOn" : "radioOff"
                        color: String(option.modelData.value) === root.selectedValue ? Theme.gold : Theme.muted
                    }
                    Text {
                        id: nameText
                        Layout.fillWidth: true
                        text: option.modelData.label
                        color: Theme.ink
                        font.pixelSize: Theme.s(17)
                        wrapMode: Text.Wrap
                    }
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    onClicked: option.select()
                }
            }
            Text {
                anchors.centerIn: parent
                visible: list.count === 0
                text: qsTr("None")
                color: Theme.muted
                font.pixelSize: Theme.s(16)
            }
        }

        PillButton {
            objectName: "languagePickerCancel"
            Layout.alignment: Qt.AlignRight
            text: qsTr("Cancel")
            onClicked: root.close()
        }
    }

    TextKeyboard {
        id: keyboard
        objectName: "languageSearchKeyboard"
    }
}
