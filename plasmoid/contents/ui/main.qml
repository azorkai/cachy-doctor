import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // --- state -------------------------------------------------------------
    property int score: -1
    property string grade: ""
    property string profile: ""
    property var checks: []
    property var categories: ({})
    property int okCount: 0
    property int warnCount: 0
    property int failCount: 0
    property bool ran: false

    readonly property string cmd: Plasmoid.configuration.command
        + " --json --no-color --profile " + Plasmoid.configuration.profile

    function scoreColor(s) {
        if (s < 0) return Kirigami.Theme.disabledTextColor
        if (s >= 75) return Kirigami.Theme.positiveTextColor
        if (s >= 50) return Kirigami.Theme.neutralTextColor
        return Kirigami.Theme.negativeTextColor
    }

    function statusColor(st) {
        switch (st) {
            case "OK":   return Kirigami.Theme.positiveTextColor
            case "WARN": return Kirigami.Theme.neutralTextColor
            case "FAIL": return Kirigami.Theme.negativeTextColor
            default:     return Kirigami.Theme.disabledTextColor
        }
    }

    function statusSymbol(st) {
        switch (st) {
            case "OK":   return "✔"
            case "WARN": return "⚠"
            case "FAIL": return "✘"
            case "INFO": return "ℹ"
            default:     return "·"
        }
    }

    // --- runner ------------------------------------------------------------
    P5Support.DataSource {
        id: runner
        engine: "executable"
        connectedSources: []
        onNewData: function(source, data) {
            disconnectSource(source)
            root.ran = true
            if (data["exit code"] !== 0 && !data.stdout) {
                root.score = -1
                root.grade = "error"
                return
            }
            try {
                var obj = JSON.parse(data.stdout)
                root.score = obj.score
                root.grade = obj.grade
                root.profile = obj.profile || ""
                root.checks = obj.checks
                root.categories = obj.categories || ({})
                root.okCount = obj.counts.ok
                root.warnCount = obj.counts.warn
                root.failCount = obj.counts.fail
            } catch (e) {
                root.score = -1
                root.grade = "parse error"
            }
        }
        function run() {
            connectedSources = [root.cmd]
        }
    }

    Timer {
        interval: Math.max(1, Plasmoid.configuration.refreshMinutes) * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: runner.run()
    }

    toolTipMainText: i18n("CachyOS Doctor")
    toolTipSubText: score < 0
        ? i18n("Running cachy-doctor…")
        : i18n("Health score: %1/100 (%2)", score, grade)

    // --- panel badge -------------------------------------------------------
    compactRepresentation: MouseArea {
        onClicked: root.expanded = !root.expanded

        Layout.minimumWidth: badgeRow.implicitWidth + Kirigami.Units.smallSpacing * 2

        RowLayout {
            id: badgeRow
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                source: "speedometer"
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            PlasmaComponents3.Label {
                text: root.score < 0 ? "…" : root.score
                color: root.scoreColor(root.score)
                font.bold: true
                font.pixelSize: Math.round(parent.height * 0.5)
            }
        }
    }

    // --- popup -------------------------------------------------------------
    fullRepresentation: PlasmaExtras.Representation {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 22
        Layout.minimumHeight: Kirigami.Units.gridUnit * 24
        Layout.preferredWidth: Kirigami.Units.gridUnit * 24
        Layout.preferredHeight: Kirigami.Units.gridUnit * 28

        header: PlasmaExtras.PlasmoidHeading {
            RowLayout {
                anchors.fill: parent
                spacing: Kirigami.Units.largeSpacing

                ColumnLayout {
                    spacing: 0
                    PlasmaExtras.Heading {
                        level: 1
                        text: root.score < 0 ? "n/a" : root.score + "/100"
                        color: root.scoreColor(root.score)
                    }
                    PlasmaComponents3.Label {
                        text: root.profile ? root.grade + " · " + root.profile : root.grade
                        opacity: 0.7
                    }
                }
                Item { Layout.fillWidth: true }
                ColumnLayout {
                    spacing: 0
                    PlasmaComponents3.Label {
                        text: i18n("%1 ok · %2 warn · %3 fail",
                                   root.okCount, root.warnCount, root.failCount)
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        opacity: 0.8
                    }
                    PlasmaComponents3.Button {
                        Layout.alignment: Qt.AlignRight
                        text: i18n("Re-scan")
                        icon.name: "view-refresh"
                        onClicked: runner.run()
                    }
                }
            }
        }

        PlasmaComponents3.ScrollView {
            anchors.fill: parent
            contentWidth: availableWidth

            ListView {
                model: root.checks
                spacing: 0
                clip: true

                section.property: "category"
                section.delegate: PlasmaExtras.Heading {
                    width: ListView.view.width
                    level: 5
                    text: root.categories[section] && root.categories[section] !== "n/a"
                          ? section + "  (" + root.categories[section] + "/100)"
                          : section
                    padding: Kirigami.Units.smallSpacing
                    opacity: 0.8
                }

                delegate: RowLayout {
                    width: ListView.view.width
                    spacing: Kirigami.Units.smallSpacing

                    PlasmaComponents3.Label {
                        text: root.statusSymbol(modelData.status)
                        color: root.statusColor(modelData.status)
                        Layout.preferredWidth: Kirigami.Units.gridUnit
                        horizontalAlignment: Text.AlignHCenter
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        PlasmaComponents3.Label {
                            text: modelData.name
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }
                        PlasmaComponents3.Label {
                            text: modelData.message
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            opacity: 0.6
                            font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        }
                    }
                }
            }
        }
    }
}
