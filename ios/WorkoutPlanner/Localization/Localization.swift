import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case en
    case ru
    case es
    case kk
    case uk
    case pl

    var id: String { rawValue }

    var locale: Locale {
        Locale(identifier: rawValue)
    }

    init?(languageIdentifier: String) {
        let normalized = languageIdentifier
            .replacingOccurrences(of: "_", with: "-")
            .split(separator: "-")
            .first
            .map(String.init)?
            .lowercased()
        guard let normalized, let language = AppLanguage(rawValue: normalized) else {
            return nil
        }
        self = language
    }
}

enum Localization {
    static let tableName = "Localizable"

    private static let bundleCacheLock = NSLock()
    private static var bundleCache: [String: Bundle] = [:]

    static var currentLanguage: AppLanguage {
        resolvedLanguage(
            preferredLocalizations: Bundle.main.preferredLocalizations,
            systemLocale: .current
        )
    }

    static func resolvedLanguage(
        preferredLocalizations: [String],
        systemLocale: Locale
    ) -> AppLanguage {
        for identifier in preferredLocalizations {
            if let language = AppLanguage(languageIdentifier: identifier) {
                return language
            }
        }
        if let code = systemLocale.language.languageCode?.identifier,
           let language = AppLanguage(languageIdentifier: code) {
            return language
        }
        return .en
    }

    static func language(for locale: Locale?) -> AppLanguage {
        guard let locale else {
            return currentLanguage
        }
        let identifier = locale.language.languageCode?.identifier ?? locale.identifier
        return AppLanguage(languageIdentifier: identifier) ?? .en
    }

    static func effectiveLocale(for locale: Locale?) -> Locale {
        if let locale {
            return locale
        }
        return currentLanguage.locale
    }

    static func string(
        _ key: String,
        locale: Locale? = nil,
        bundle: Bundle = .main
    ) -> String {
        let language = language(for: locale)
        let localizedValue = localizedString(
            key,
            language: language,
            bundle: bundle
        )
        if localizedValue == key, language != .en {
            let fallback = localizedString(key, language: .en, bundle: bundle)
            if fallback != key {
                return fallback
            }
        }
        return localizedValue
    }

    static func formatted(
        _ key: String,
        locale: Locale? = nil,
        arguments: [CVarArg],
        bundle: Bundle = .main
    ) -> String {
        let language = language(for: locale)
        let targetLocale = locale ?? language.locale
        let format = string(key, locale: locale, bundle: bundle)
        return String(format: format, locale: targetLocale, arguments: arguments)
    }

    private static func localizedString(
        _ key: String,
        language: AppLanguage,
        bundle: Bundle
    ) -> String {
        let languageBundle = resourceBundle(for: language, in: bundle)
        return languageBundle.localizedString(forKey: key, value: nil, table: tableName)
    }

    private static func resourceBundle(for language: AppLanguage, in bundle: Bundle) -> Bundle {
        let cacheKey = "\(bundle.bundlePath)|\(language.rawValue)"
        bundleCacheLock.lock()
        if let cached = bundleCache[cacheKey] {
            bundleCacheLock.unlock()
            return cached
        }
        bundleCacheLock.unlock()

        let loaded = loadResourceBundle(for: language, in: bundle)
        bundleCacheLock.lock()
        bundleCache[cacheKey] = loaded
        bundleCacheLock.unlock()
        return loaded
    }

    private static func loadResourceBundle(for language: AppLanguage, in bundle: Bundle) -> Bundle {
        if let languageBundle = lprojBundle(for: language, in: bundle) {
            return languageBundle
        }
        if language != .en, let englishBundle = lprojBundle(for: .en, in: bundle) {
            return englishBundle
        }
        return bundle
    }

    private static func lprojBundle(for language: AppLanguage, in bundle: Bundle) -> Bundle? {
        guard let path = bundle.path(forResource: language.rawValue, ofType: "lproj") else {
            return nil
        }
        return Bundle(path: path)
    }
}
