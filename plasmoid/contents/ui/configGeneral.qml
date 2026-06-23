import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_refreshMinutes: refreshSpin.value
    property alias cfg_command: commandField.text
    property string cfg_profile: "balanced"

    QQC2.SpinBox {
        id: refreshSpin
        Kirigami.FormData.label: i18n("Refresh every (minutes):")
        from: 1
        to: 1440
    }

    QQC2.TextField {
        id: commandField
        Kirigami.FormData.label: i18n("cachy-doctor command:")
        placeholderText: "cachy-doctor"
    }

    QQC2.ComboBox {
        id: profileCombo
        Kirigami.FormData.label: i18n("Scoring profile:")
        model: ["balanced", "gaming", "server"]
        currentIndex: Math.max(0, model.indexOf(cfg_profile))
        onActivated: cfg_profile = model[currentIndex]
    }
}
