import Foundation

enum WorkoutFormat {
    static func number(
        _ value: Double,
        fractionDigits: ClosedRange<Int> = 0...1,
        locale: Locale? = nil
    ) -> String {
        let targetLocale = Localization.effectiveLocale(for: locale)
        return value.formatted(
            .number
                .locale(targetLocale)
                .precision(.fractionLength(fractionDigits))
        )
    }

    static func weightKg(_ value: Double, locale: Locale? = nil) -> String {
        valueWithUnit(
            number(value, locale: locale),
            unitKey: "unit.kg",
            locale: locale
        )
    }

    static func heightCm(_ value: Double, locale: Locale? = nil) -> String {
        valueWithUnit(
            number(value, locale: locale),
            unitKey: "unit.cm",
            locale: locale
        )
    }

    static func percent(_ value: Double, locale: Locale? = nil) -> String {
        "\(number(value, locale: locale))%"
    }

    static func kcal(_ value: Double, locale: Locale? = nil) -> String {
        valueWithUnit(
            number(value, fractionDigits: 0...0, locale: locale),
            unitKey: "unit.kcal",
            locale: locale
        )
    }

    static func months(_ value: Int, locale: Locale? = nil) -> String {
        intWithUnit(value, unitKey: "unit.month_short", locale: locale)
    }

    static func minutes(_ value: Int, locale: Locale? = nil) -> String {
        intWithUnit(value, unitKey: "unit.minute_short", locale: locale)
    }

    static func seconds(_ value: Int, locale: Locale? = nil) -> String {
        intWithUnit(value, unitKey: "unit.second_short", locale: locale)
    }

    static func difficulty(_ value: Int, locale: Locale? = nil) -> String {
        Localization.formatted(
            "format.difficulty",
            locale: locale,
            arguments: [value]
        )
    }

    static func prescription(
        sets: Int,
        reps: Int,
        restSec: Int,
        locale: Locale? = nil
    ) -> String {
        Localization.formatted(
            "format.prescription_reps",
            locale: locale,
            arguments: [sets, reps, seconds(restSec, locale: locale)]
        )
    }

    static func prescription(
        sets: Int,
        durationSec: Int,
        restSec: Int,
        locale: Locale? = nil
    ) -> String {
        Localization.formatted(
            "format.prescription_duration",
            locale: locale,
            arguments: [
                sets,
                seconds(durationSec, locale: locale),
                seconds(restSec, locale: locale),
            ]
        )
    }

    static func approximateWeight(_ valueKg: Double, locale: Locale? = nil) -> String {
        Localization.formatted(
            "format.approx_weight",
            locale: locale,
            arguments: [weightKg(valueKg, locale: locale)]
        )
    }

    static func daysPerWeek(_ days: Int, locale: Locale? = nil) -> String {
        Localization.formatted(
            "days_per_week.value",
            locale: locale,
            arguments: [days]
        )
    }

    private static func valueWithUnit(
        _ number: String,
        unitKey: String,
        locale: Locale?
    ) -> String {
        Localization.formatted(
            "format.value_unit",
            locale: locale,
            arguments: [number, Localization.string(unitKey, locale: locale)]
        )
    }

    private static func intWithUnit(
        _ value: Int,
        unitKey: String,
        locale: Locale?
    ) -> String {
        Localization.formatted(
            "format.int_unit",
            locale: locale,
            arguments: [value, Localization.string(unitKey, locale: locale)]
        )
    }
}
