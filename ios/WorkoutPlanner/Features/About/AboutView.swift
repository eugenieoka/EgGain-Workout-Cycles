import SwiftUI

struct AboutView: View {
    var body: some View {
        Form {
            Section {
                InfoRow(
                    label: WorkoutStrings.aboutVersionLabel,
                    value: AppInfo.version()
                )
            } footer: {
                Text(WorkoutStrings.aboutAgeNote)
            }
            Section(WorkoutStrings.aboutSupportSection) {
                Link(destination: AppInfo.supportURL) {
                    Label(WorkoutStrings.aboutSupportPage, systemImage: "questionmark.circle")
                }
                Link(destination: AppInfo.supportEmailURL) {
                    Label(WorkoutStrings.aboutContactSupport, systemImage: "envelope")
                }
                InfoRow(
                    label: WorkoutStrings.aboutEmailLabel,
                    value: AppInfo.supportEmail
                )
                .textSelection(.enabled)
            }
            Section(WorkoutStrings.aboutPrivacySection) {
                Link(destination: AppInfo.privacyPolicyURL) {
                    Label(
                        WorkoutStrings.aboutPrivacyPolicyLink,
                        systemImage: "hand.raised"
                    )
                }
                Text(WorkoutStrings.aboutLocalDataNote)
            }
            Section(WorkoutStrings.aboutDisclaimerSection) {
                Text(WorkoutStrings.aboutDisclaimer)
            }
            Section(WorkoutStrings.aboutCreditsSection) {
                Link(destination: AppInfo.repDBURL) {
                    Label(AppInfo.repDBAttribution, systemImage: "link")
                }
                Text(WorkoutStrings.aboutRepDBLicenseNote)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                NavigationLink {
                    LicensesView()
                } label: {
                    Label(WorkoutStrings.aboutLicensesLink, systemImage: "doc.text")
                }
            }
        }
        .navigationTitle(WorkoutStrings.aboutTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}
