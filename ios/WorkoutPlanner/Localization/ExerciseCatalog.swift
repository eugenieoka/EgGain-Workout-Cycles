import Foundation

struct ExerciseLocalization: Hashable {
    let canonicalName: String
    let slug: String

    var nameKey: String { "exercise.\(slug).name" }
    var aliasesKey: String { "exercise.\(slug).aliases" }

    func name(locale: Locale? = nil) -> String {
        Localization.string(nameKey, locale: locale)
    }

    func aliases(locale: Locale? = nil) -> String {
        Localization.string(aliasesKey, locale: locale)
    }
}

enum ExerciseCatalog {
    static let entries: [ExerciseLocalization] = [
        ExerciseLocalization(canonicalName: "Barbell Back Squat", slug: "barbell_back_squat"),
        ExerciseLocalization(canonicalName: "Overhead Press", slug: "overhead_press"),
        ExerciseLocalization(canonicalName: "Bench Press", slug: "bench_press"),
        ExerciseLocalization(canonicalName: "Pull-up", slug: "pull_up"),
        ExerciseLocalization(canonicalName: "Deadlift", slug: "deadlift"),
        ExerciseLocalization(canonicalName: "Romanian Deadlift", slug: "romanian_deadlift"),
        ExerciseLocalization(canonicalName: "Front Squat", slug: "front_squat"),
        ExerciseLocalization(canonicalName: "Bulgarian Split Squat", slug: "bulgarian_split_squat"),
        ExerciseLocalization(canonicalName: "Walking Lunge", slug: "walking_lunge"),
        ExerciseLocalization(canonicalName: "Leg Press", slug: "leg_press"),
        ExerciseLocalization(canonicalName: "Leg Curl", slug: "leg_curl"),
        ExerciseLocalization(canonicalName: "Leg Extension", slug: "leg_extension"),
        ExerciseLocalization(canonicalName: "Standing Calf Raise", slug: "standing_calf_raise"),
        ExerciseLocalization(canonicalName: "Barbell Row", slug: "barbell_row"),
        ExerciseLocalization(canonicalName: "Dumbbell Row", slug: "dumbbell_row"),
        ExerciseLocalization(canonicalName: "Lat Pulldown", slug: "lat_pulldown"),
        ExerciseLocalization(canonicalName: "Seated Cable Row", slug: "seated_cable_row"),
        ExerciseLocalization(canonicalName: "Dips", slug: "dips"),
        ExerciseLocalization(canonicalName: "Push-up", slug: "push_up"),
        ExerciseLocalization(canonicalName: "Plank", slug: "plank"),
        ExerciseLocalization(canonicalName: "Hanging Leg Raise", slug: "hanging_leg_raise"),
        ExerciseLocalization(canonicalName: "Face Pull", slug: "face_pull"),
        ExerciseLocalization(canonicalName: "Lateral Raise", slug: "lateral_raise"),
        ExerciseLocalization(canonicalName: "Dumbbell Bicep Curl", slug: "dumbbell_bicep_curl"),
        ExerciseLocalization(canonicalName: "Triceps Pushdown", slug: "triceps_pushdown"),
        ExerciseLocalization(canonicalName: "Treadmill Run", slug: "treadmill_run"),
        ExerciseLocalization(canonicalName: "Rowing Machine", slug: "rowing_machine"),
        ExerciseLocalization(canonicalName: "Dumbbell Bench Press", slug: "dumbbell_bench_press"),
        ExerciseLocalization(canonicalName: "Incline Dumbbell Press", slug: "incline_dumbbell_press"),
        ExerciseLocalization(canonicalName: "Dumbbell Shoulder Press", slug: "dumbbell_shoulder_press"),
        ExerciseLocalization(canonicalName: "Machine Chest Press", slug: "machine_chest_press"),
        ExerciseLocalization(canonicalName: "Cable Fly", slug: "cable_fly"),
        ExerciseLocalization(canonicalName: "Chin-up", slug: "chin_up"),
        ExerciseLocalization(canonicalName: "Goblet Squat", slug: "goblet_squat"),
        ExerciseLocalization(canonicalName: "Barbell Hip Thrust", slug: "barbell_hip_thrust"),
        ExerciseLocalization(canonicalName: "Incline Barbell Bench Press", slug: "incline_barbell_bench_press"),
        ExerciseLocalization(canonicalName: "Decline Bench Press", slug: "decline_bench_press"),
        ExerciseLocalization(canonicalName: "Chest-Supported Dumbbell Row", slug: "chest_supported_dumbbell_row"),
        ExerciseLocalization(canonicalName: "Straight-Arm Pulldown", slug: "straight_arm_pulldown"),
        ExerciseLocalization(canonicalName: "Inverted Row", slug: "inverted_row"),
        ExerciseLocalization(canonicalName: "Arnold Press", slug: "arnold_press"),
        ExerciseLocalization(canonicalName: "Rear Delt Fly", slug: "rear_delt_fly"),
        ExerciseLocalization(canonicalName: "Dumbbell Hammer Curl", slug: "dumbbell_hammer_curl"),
        ExerciseLocalization(canonicalName: "Barbell Preacher Curl", slug: "barbell_preacher_curl"),
        ExerciseLocalization(canonicalName: "Close-Grip Bench Press", slug: "close_grip_bench_press"),
        ExerciseLocalization(canonicalName: "Skull Crusher", slug: "skull_crusher"),
        ExerciseLocalization(canonicalName: "Bilateral Dumbbell Wrist Curl", slug: "bilateral_dumbbell_wrist_curl"),
        ExerciseLocalization(canonicalName: "Hack Squat", slug: "hack_squat"),
        ExerciseLocalization(canonicalName: "Sumo Deadlift", slug: "sumo_deadlift"),
        ExerciseLocalization(canonicalName: "Seated Leg Curl", slug: "seated_leg_curl"),
        ExerciseLocalization(canonicalName: "Seated Calf Raise", slug: "seated_calf_raise"),
        ExerciseLocalization(canonicalName: "Step Ups", slug: "step_ups"),
        ExerciseLocalization(canonicalName: "Side Plank", slug: "side_plank"),
        ExerciseLocalization(canonicalName: "Machine Back Extension", slug: "machine_back_extension"),
        ExerciseLocalization(canonicalName: "Stationary Bike", slug: "stationary_bike"),
        ExerciseLocalization(canonicalName: "90/90 Hold", slug: "90_90_hold"),
        ExerciseLocalization(canonicalName: "Cat-Cow", slug: "cat_cow"),
        ExerciseLocalization(canonicalName: "World's Greatest Stretch", slug: "world_s_greatest_stretch"),
    ]

    private static let entriesByCanonicalName: [String: ExerciseLocalization] = Dictionary(
        uniqueKeysWithValues: entries.map { ($0.canonicalName, $0) }
    )

    private static let searchableTextByCanonicalName: [String: [String]] = Dictionary(
        uniqueKeysWithValues: entries.map { entry in
            var candidates = [entry.canonicalName]
            for language in AppLanguage.allCases {
                let locale = language.locale
                candidates.append(entry.name(locale: locale))
                candidates.append(entry.aliases(locale: locale))
            }
            return (entry.canonicalName, candidates.map(normalize))
        }
    )

    static func localizedName(for canonicalName: String) -> String {
        localizedName(for: canonicalName, locale: nil)
    }

    static func localizedName(for canonicalName: String, locale: Locale?) -> String {
        entriesByCanonicalName[canonicalName]?.name(locale: locale) ?? canonicalName
    }

    static func localizedName(for exercise: Exercise) -> String {
        localizedName(for: exercise.name)
    }

    static func localizedName(for exercise: Exercise, locale: Locale?) -> String {
        localizedName(for: exercise.name, locale: locale)
    }

    static func aliases(for canonicalName: String) -> String {
        aliases(for: canonicalName, locale: nil)
    }

    static func aliases(for canonicalName: String, locale: Locale?) -> String {
        entriesByCanonicalName[canonicalName]?.aliases(locale: locale) ?? ""
    }

    static func matches(canonicalName: String, query: String) -> Bool {
        let needle = normalize(query)
        guard !needle.isEmpty else {
            return true
        }
        let candidates = searchableTextByCanonicalName[canonicalName]
            ?? [normalize(canonicalName)]
        return candidates.contains { $0.contains(needle) }
    }

    static func normalize(_ text: String) -> String {
        let folded = text
            .folding(
                options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive],
                locale: nil
            )
            .lowercased()
            .replacingOccurrences(of: "ё", with: "е")
            .replacingOccurrences(of: "ł", with: "l")
        var result = ""
        var previousWasSpace = true
        for scalar in folded.unicodeScalars {
            if CharacterSet.alphanumerics.contains(scalar) {
                result.unicodeScalars.append(scalar)
                previousWasSpace = false
            } else if !previousWasSpace {
                result.append(" ")
                previousWasSpace = true
            }
        }
        return result.trimmingCharacters(in: .whitespaces)
    }
}
