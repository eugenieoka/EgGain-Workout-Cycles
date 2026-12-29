import Foundation

enum AppInfo {
    static let displayName = "EgGain — Workout Cycles"
    static let supportEmail = "ebeluk049@gmail.com"
    static let supportEmailURL = URL(string: "mailto:\(supportEmail)")!
    static let supportURL = URL(
        string: "https://eugenieoka.github.io/EgGain-Workout-Cycles/support.html"
    )!
    static let privacyPolicyURL = URL(
        string: "https://eugenieoka.github.io/EgGain-Workout-Cycles/privacy.html"
    )!
    static let repDBURL = URL(string: "https://repdb.co")!
    static let repDBAttribution = "Exercise data by RepDB (repdb.co)"

    static let nlohmannLicenseText = """
    MIT License

    Copyright (c) 2013-2022 Niels Lohmann

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.
    """

    static func version(bundle: Bundle = .main) -> String {
        let shortVersion = bundle.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? "-"
        let build = bundle.object(
            forInfoDictionaryKey: "CFBundleVersion"
        ) as? String ?? "-"
        return "\(shortVersion) (\(build))"
    }
}
