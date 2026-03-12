import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Shield Configuration Extension
/// Customizes the shield UI that appears when a monitored app is opened.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {

    override func configuration(shielding application: Application) -> ShieldConfiguration {
        return buildConfiguration()
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        return buildConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        return buildConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        return buildConfiguration()
    }

    private func buildConfiguration() -> ShieldConfiguration {
        let tealColor = UIColor(red: 42/255, green: 157/255, blue: 143/255, alpha: 1)

        return ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterial,
            backgroundColor: UIColor(red: 249/255, green: 250/255, blue: 251/255, alpha: 0.95),
            icon: UIImage(systemName: "brain.head.profile"),
            title: ShieldConfiguration.Label(
                text: "Take a breath",
                color: UIColor(red: 26/255, green: 26/255, blue: 46/255, alpha: 1)
            ),
            subtitle: ShieldConfiguration.Label(
                text: "Is this intentional?",
                color: UIColor(red: 107/255, green: 114/255, blue: 128/255, alpha: 1)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Open Mindful",
                color: .white
            ),
            primaryButtonBackgroundColor: tealColor,
            secondaryButtonLabel: ShieldConfiguration.Label(
                text: "I'll do something else",
                color: tealColor
            )
        )
    }
}
