import XCTest
@testable import WorkoutPlanner

final class AppPathsTests: XCTestCase {
    private let fileManager = FileManager.default

    func testPrepareStorageCreatesMissingDirectoryAndExcludesItFromBackup() throws {
        let root = try makeTemporaryRoot()
        defer { try? fileManager.removeItem(at: root) }
        let storageURL = root.appendingPathComponent("Nested/Workout", isDirectory: true)

        try AppPaths.prepareStorage(at: storageURL, fileManager: fileManager)

        var isDirectory: ObjCBool = false
        XCTAssertTrue(fileManager.fileExists(atPath: storageURL.path, isDirectory: &isDirectory))
        XCTAssertTrue(isDirectory.boolValue)
        let values = try storageURL.resourceValues(forKeys: [.isExcludedFromBackupKey])
        XCTAssertEqual(values.isExcludedFromBackup, true)
        try assertCompleteProtection(at: storageURL)
    }

    func testPrepareStorageProtectsExistingDatabaseFilesAndIsIdempotent() throws {
        let root = try makeTemporaryRoot()
        defer { try? fileManager.removeItem(at: root) }
        let storageURL = root.appendingPathComponent("Workout", isDirectory: true)
        try AppPaths.prepareStorage(at: storageURL, fileManager: fileManager)

        let databaseURL = storageURL.appendingPathComponent("workout.db")
        let journalURL = storageURL.appendingPathComponent("workout.db-wal")
        XCTAssertTrue(fileManager.createFile(atPath: databaseURL.path, contents: Data("db".utf8)))
        XCTAssertTrue(fileManager.createFile(atPath: journalURL.path, contents: Data("wal".utf8)))
        try fileManager.setAttributes(
            [.protectionKey: FileProtectionType.none],
            ofItemAtPath: databaseURL.path
        )

        try AppPaths.prepareStorage(at: storageURL, fileManager: fileManager)

        XCTAssertTrue(fileManager.fileExists(atPath: databaseURL.path))
        XCTAssertTrue(fileManager.fileExists(atPath: journalURL.path))
        try assertCompleteProtection(at: databaseURL)
        try assertCompleteProtection(at: journalURL)
        let values = try storageURL.resourceValues(forKeys: [.isExcludedFromBackupKey])
        XCTAssertEqual(values.isExcludedFromBackup, true)
    }

    func testPrepareStorageFailsWhenDirectoryPathIsAFile() throws {
        let root = try makeTemporaryRoot()
        defer { try? fileManager.removeItem(at: root) }
        let storageURL = root.appendingPathComponent("Workout", isDirectory: true)
        XCTAssertTrue(fileManager.createFile(atPath: storageURL.path, contents: Data()))

        XCTAssertThrowsError(
            try AppPaths.prepareStorage(at: storageURL, fileManager: fileManager)
        ) { error in
            XCTAssertEqual(error as? WorkoutError, .database)
        }
    }

    private func makeTemporaryRoot() throws -> URL {
        let root = fileManager.temporaryDirectory
            .appendingPathComponent("WorkoutPlannerTests-\(UUID().uuidString)", isDirectory: true)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    private func protectionType(at url: URL) throws -> String? {
        let attributes = try fileManager.attributesOfItem(atPath: url.path)
        return attributes[.protectionKey] as? String
    }

    /// Simulator does not persist or enforce data protection classes, so the
    /// attribute can only be verified on a device.
    private func assertCompleteProtection(
        at url: URL,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        #if targetEnvironment(simulator)
        _ = try protectionType(at: url)
        #else
        XCTAssertEqual(
            try protectionType(at: url),
            FileProtectionType.complete.rawValue,
            file: file,
            line: line
        )
        #endif
    }
}
