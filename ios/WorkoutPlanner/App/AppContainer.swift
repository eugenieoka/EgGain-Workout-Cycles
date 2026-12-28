import Foundation
import Observation

enum AppPaths {
    static let storageDirectoryName = "Workout"
    static let databaseFileName = "workout.db"

    static func live(
        bundle: Bundle = .main,
        fileManager: FileManager = .default
    ) throws -> (databasePath: String, dataDir: String) {
        guard let resourceURL = bundle.resourceURL else {
            throw WorkoutError.database
        }
        let dataURL = resourceURL.appendingPathComponent("data", isDirectory: true)
        guard fileManager.fileExists(
            atPath: dataURL.appendingPathComponent("schema.sql").path
        ) else {
            throw WorkoutError.database
        }
        let supportURL = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let storageURL = supportURL.appendingPathComponent(
            storageDirectoryName,
            isDirectory: true
        )
        try prepareStorage(at: storageURL, fileManager: fileManager)
        let databaseURL = storageURL.appendingPathComponent(databaseFileName)
        return (databaseURL.path, dataURL.path)
    }

    /// Creates the private storage directory, excludes it from iCloud Backup,
    /// and applies complete file protection to the directory and its contents.
    static func prepareStorage(
        at directoryURL: URL,
        fileManager: FileManager = .default
    ) throws {
        do {
            try fileManager.createDirectory(
                at: directoryURL,
                withIntermediateDirectories: true,
                attributes: [.protectionKey: FileProtectionType.complete]
            )
            try fileManager.setAttributes(
                [.protectionKey: FileProtectionType.complete],
                ofItemAtPath: directoryURL.path
            )
            var storageURL = directoryURL
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try storageURL.setResourceValues(values)
            let contents = try fileManager.contentsOfDirectory(
                at: directoryURL,
                includingPropertiesForKeys: nil
            )
            for fileURL in contents {
                try fileManager.setAttributes(
                    [.protectionKey: FileProtectionType.complete],
                    ofItemAtPath: fileURL.path
                )
            }
        } catch {
            throw WorkoutError.database
        }
    }
}

@MainActor
@Observable
final class AppContainer {
    let client: WorkoutClientProtocol?
    let session: SessionStore?
    let startupErrorMessage: String?

    private init(client: WorkoutClientProtocol, session: SessionStore) {
        self.client = client
        self.session = session
        startupErrorMessage = nil
    }

    private init(startupErrorMessage: String) {
        client = nil
        session = nil
        self.startupErrorMessage = startupErrorMessage
    }

    static func live() -> AppContainer {
        do {
            let paths = try AppPaths.live()
            let client = try WorkoutClient(
                databasePath: paths.databasePath,
                dataDir: paths.dataDir
            )
            return AppContainer(client: client, session: SessionStore(client: client))
        } catch {
            return AppContainer(startupErrorMessage: WorkoutError.message(for: error))
        }
    }

    static func make(
        client: WorkoutClientProtocol,
        defaults: UserDefaults = .standard
    ) -> AppContainer {
        AppContainer(client: client, session: SessionStore(client: client, defaults: defaults))
    }
}
