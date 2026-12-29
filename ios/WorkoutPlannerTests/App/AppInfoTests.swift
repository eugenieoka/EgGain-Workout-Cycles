import XCTest
@testable import WorkoutPlanner

final class AppInfoTests: XCTestCase {
    func testPublicLinksAndContactDetails() {
        XCTAssertEqual(AppInfo.supportEmailURL.scheme, "mailto")
        XCTAssertEqual(AppInfo.supportEmailURL.absoluteString, "mailto:\(AppInfo.supportEmail)")
        XCTAssertEqual(AppInfo.supportURL.scheme, "https")
        XCTAssertEqual(AppInfo.privacyPolicyURL.scheme, "https")
        XCTAssertEqual(AppInfo.repDBURL.absoluteString, "https://repdb.co")
        XCTAssertEqual(AppInfo.repDBAttribution, "Exercise data by RepDB (repdb.co)")
        XCTAssertTrue(AppInfo.nlohmannLicenseText.contains("MIT License"))
        XCTAssertTrue(AppInfo.nlohmannLicenseText.contains("Copyright (c) 2013-2022 Niels Lohmann"))
    }

    func testVersionComesFromBundle() throws {
        let shortVersion = try XCTUnwrap(
            Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        )
        let build = try XCTUnwrap(
            Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        )
        XCTAssertEqual(AppInfo.version(), "\(shortVersion) (\(build))")
    }
}
