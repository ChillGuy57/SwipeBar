import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "iosSwipeBar"

    ColumnLayout {
        width: parent.width
        spacing: Theme.spacingM

        StyledText {
            text: "iOS Swipe Bar Settings"
            font.pixelSize: Theme.fontSizeLarge
            font.weight: Font.Bold
            color: Theme.surfaceText
        }

        StyledText {
            text: "Configure behavior and navigation style for the bottom gesture bar."
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceVariantText
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        ToggleSetting {
            settingKey: "usePixelNav"
            label: "Use Pixel Navigation Buttons"
            description: "Switch from the gesture swipe pill to the classic 3-button Pixel navigation bar."
            defaultValue: false
        }
    }
}
