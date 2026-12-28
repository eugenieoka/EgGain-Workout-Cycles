import Foundation

enum DayLocalization {
    private struct DayEntry {
        let canonical: String
        let key: String
    }

    private enum DayFocus: String {
        case fullBody = "full_body"
        case upper
        case lower
        case push
        case pull
        case legs
        case general
    }

    private static let days: [DayEntry] = [
        DayEntry(canonical: "Full Body", key: "day.full_body"),
        DayEntry(canonical: "Upper", key: "day.upper"),
        DayEntry(canonical: "Lower", key: "day.lower"),
        DayEntry(canonical: "Push", key: "day.push"),
        DayEntry(canonical: "Pull", key: "day.pull"),
        DayEntry(canonical: "Legs", key: "day.legs"),
    ]

    static var warmupTitle: String {
        Localization.string("day.warmup.title")
    }

    static var cooldownTitle: String {
        Localization.string("day.cooldown.title")
    }

    static func localizedName(_ canonicalName: String) -> String {
        localizedName(canonicalName, locale: nil)
    }

    static func localizedName(_ canonicalName: String, locale: Locale?) -> String {
        for day in days {
            if canonicalName == day.canonical {
                return Localization.string(day.key, locale: locale)
            }
            let prefix = day.canonical + " "
            if canonicalName.hasPrefix(prefix) {
                let suffix = String(canonicalName.dropFirst(prefix.count))
                let localizedSuffix = localizedSuffix(suffix, locale: locale)
                let localizedDay = Localization.string(day.key, locale: locale)
                return localizedSuffix.isEmpty
                    ? localizedDay
                    : localizedDay + " " + localizedSuffix
            }
        }
        return canonicalName
    }

    static func warmupItems(for canonicalDayName: String) -> [String] {
        warmupItems(for: canonicalDayName, locale: nil)
    }

    static func warmupItems(
        for canonicalDayName: String,
        locale: Locale?
    ) -> [String] {
        let focus = dayFocus(for: canonicalDayName)
        let areas = mobilityAreas(for: focus, locale: locale)
        return [
            Localization.string("day.warmup.cardio", locale: locale),
            Localization.formatted(
                "day.warmup.mobility",
                locale: locale,
                arguments: [areas]
            ),
            Localization.string("day.warmup.activation", locale: locale),
        ]
    }

    static func cooldownItems(for canonicalDayName: String) -> [String] {
        cooldownItems(for: canonicalDayName, locale: nil)
    }

    static func cooldownItems(
        for canonicalDayName: String,
        locale: Locale?
    ) -> [String] {
        let focus = dayFocus(for: canonicalDayName)
        let areas = stretchAreas(for: focus, locale: locale)
        return [
            Localization.string("day.cooldown.cardio", locale: locale),
            Localization.formatted(
                "day.cooldown.stretch",
                locale: locale,
                arguments: [areas]
            ),
        ]
    }

    static func mobilityAreas(for canonicalDayName: String) -> String {
        mobilityAreas(for: canonicalDayName, locale: nil)
    }

    static func mobilityAreas(
        for canonicalDayName: String,
        locale: Locale?
    ) -> String {
        mobilityAreas(for: dayFocus(for: canonicalDayName), locale: locale)
    }

    static func stretchAreas(for canonicalDayName: String) -> String {
        stretchAreas(for: canonicalDayName, locale: nil)
    }

    static func stretchAreas(
        for canonicalDayName: String,
        locale: Locale?
    ) -> String {
        stretchAreas(for: dayFocus(for: canonicalDayName), locale: locale)
    }

    private static func localizedSuffix(_ suffix: String, locale: Locale?) -> String {
        suffix.map { character -> String in
            switch character {
            case "A":
                return Localization.string("day.suffix.a", locale: locale)
            case "B":
                return Localization.string("day.suffix.b", locale: locale)
            case "C":
                return Localization.string("day.suffix.c", locale: locale)
            default:
                return String(character)
            }
        }
        .joined()
    }

    private static func dayFocus(for canonicalDayName: String) -> DayFocus {
        if hasDayPrefix(canonicalDayName, "Full Body") {
            return .fullBody
        }
        if hasDayPrefix(canonicalDayName, "Upper") {
            return .upper
        }
        if hasDayPrefix(canonicalDayName, "Lower") {
            return .lower
        }
        if hasDayPrefix(canonicalDayName, "Push") {
            return .push
        }
        if hasDayPrefix(canonicalDayName, "Pull") {
            return .pull
        }
        if hasDayPrefix(canonicalDayName, "Legs") {
            return .legs
        }
        return .general
    }

    private static func hasDayPrefix(_ name: String, _ prefix: String) -> Bool {
        name == prefix || name.hasPrefix(prefix + " ")
    }

    private static func mobilityAreas(for focus: DayFocus, locale: Locale?) -> String {
        Localization.string("day.mobility.\(focus.rawValue)", locale: locale)
    }

    private static func stretchAreas(for focus: DayFocus, locale: Locale?) -> String {
        Localization.string("day.stretch.\(focus.rawValue)", locale: locale)
    }
}
