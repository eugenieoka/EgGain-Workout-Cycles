import SwiftUI

struct LicensesView: View {
    var body: some View {
        Form {
            Section("JSON for Modern C++ (nlohmann/json)") {
                Text(AppInfo.nlohmannLicenseText)
                    .font(.footnote)
                    .textSelection(.enabled)
            }
        }
        .navigationTitle(WorkoutStrings.aboutLicensesLink)
        .navigationBarTitleDisplayMode(.inline)
    }
}
