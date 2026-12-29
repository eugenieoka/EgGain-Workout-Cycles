import Foundation

enum WorkoutStrings {
    static var errorProfileNotFound: String { Localization.string("error.profile_not_found") }
    static var errorExerciseNotFound: String { Localization.string("error.exercise_not_found") }
    static var errorEmptyPlan: String { Localization.string("error.empty_plan") }
    static var errorPlanNotFound: String { Localization.string("error.plan_not_found") }
    static var errorInvalidArgument: String { Localization.string("error.invalid_argument") }
    static var errorUnsupportedMeasurement: String { Localization.string("error.unsupported_measurement") }
    static var errorDatabase: String { Localization.string("error.database") }
    static var errorUnknown: String { Localization.string("error.unknown") }
    static var validationDefault: String { Localization.string("validation.default") }
    static var validationInvalidName: String { Localization.string("validation.invalid_name") }
    static var validationNameTooLong: String { Localization.string("validation.name_too_long") }
    static var validationInvalidAge: String { Localization.string("validation.invalid_age") }
    static var validationHeightOutOfRange: String { Localization.string("validation.height_out_of_range") }
    static var validationWeightOutOfRange: String { Localization.string("validation.weight_out_of_range") }
    static var validationInvalidBodyFat: String { Localization.string("validation.invalid_body_fat") }
    static var validationInvalidTrainingAge: String { Localization.string("validation.invalid_training_age") }
    static var validationInvalidGender: String { Localization.string("validation.invalid_gender") }
    static var validationInvalidLevel: String { Localization.string("validation.invalid_level") }
    static var validationInvalidGoal: String { Localization.string("validation.invalid_goal") }
    static var validationInvalidFrequency: String { Localization.string("validation.invalid_frequency") }
    static var validationInvalidMaxSession: String { Localization.string("validation.invalid_max_session") }
    static var validationPlanName: String { Localization.string("validation.plan_name") }
    static var errorNoSelectedProfile: String { Localization.string("error.no_selected_profile") }
    static var appTitle: String { Localization.string("app.title") }
    static var aboutTitle: String { Localization.string("about.title") }
    static var aboutVersionLabel: String { Localization.string("about.version_label") }
    static var aboutAgeNote: String { Localization.string("about.age_note") }
    static var aboutSupportSection: String { Localization.string("about.support_section") }
    static var aboutSupportPage: String { Localization.string("about.support_page") }
    static var aboutContactSupport: String { Localization.string("about.contact_support") }
    static var aboutEmailLabel: String { Localization.string("about.email_label") }
    static var aboutPrivacySection: String { Localization.string("about.privacy_section") }
    static var aboutPrivacyPolicyLink: String { Localization.string("about.privacy_policy_link") }
    static var aboutLocalDataNote: String { Localization.string("about.local_data_note") }
    static var aboutDisclaimerSection: String { Localization.string("about.disclaimer_section") }
    static var aboutDisclaimer: String { Localization.string("about.disclaimer") }
    static var aboutCreditsSection: String { Localization.string("about.credits_section") }
    static var aboutRepDBLicenseNote: String { Localization.string("about.repdb_license_note") }
    static var aboutLicensesLink: String { Localization.string("about.licenses_link") }
    static var healthDisclaimer: String { Localization.string("disclaimer.health_footer") }
    static var trainingSafetyDisclaimer: String { Localization.string("disclaimer.training_footer") }
    static var startupErrorTitle: String { Localization.string("startup.error_title") }
    static var errorAlertTitle: String { Localization.string("error.alert_title") }
    static var tabProfiles: String { Localization.string("tab.profiles") }
    static var tabCatalog: String { Localization.string("tab.catalog") }
    static var tabGenerator: String { Localization.string("tab.generator") }
    static var tabPlans: String { Localization.string("tab.plans") }
    static var catalogSearchPrompt: String { Localization.string("catalog.search_prompt") }
    static var filtersTitle: String { Localization.string("catalog.filters_title") }
    static var done: String { Localization.string("common.done") }
    static var retry: String { Localization.string("common.retry") }
    static var catalogFilterMuscleTitle: String { Localization.string("catalog.filter.muscle_title") }
    static var catalogFilterEquipmentTitle: String { Localization.string("catalog.filter.equipment_title") }
    static var catalogFilterKindTitle: String { Localization.string("catalog.filter.kind_title") }
    static var catalogFilterStructureTitle: String { Localization.string("catalog.filter.structure_title") }
    static var catalogFilterDifficultyTitle: String { Localization.string("catalog.filter.difficulty_title") }
    static var catalogFilterAny: String { Localization.string("catalog.filter.any") }
    static var catalogFilterNoEquipment: String { Localization.string("catalog.filter.no_equipment") }
    static var catalogResetFilters: String { Localization.string("catalog.filter.reset") }
    static var catalogResetSearchAndFilters: String { Localization.string("catalog.filter.reset_search_and_filters") }
    static var catalogNoResultsTitle: String { Localization.string("catalog.no_results_title") }
    static var catalogNoResultsDescription: String { Localization.string("catalog.no_results_description") }
    static var catalogEmptyTitle: String { Localization.string("catalog.empty_title") }
    static var catalogEmptyDescription: String { Localization.string("catalog.empty_description") }
    static var exerciseDescriptionField: String { Localization.string("exercise.description_field") }
    static var primaryMuscleField: String { Localization.string("exercise.primary_muscle_field") }
    static var secondaryMusclesField: String { Localization.string("exercise.secondary_muscles_field") }
    static var structureField: String { Localization.string("exercise.structure_field") }
    static var kindField: String { Localization.string("exercise.kind_field") }
    static var measurementField: String { Localization.string("exercise.measurement_field") }
    static var purposeField: String { Localization.string("exercise.purpose_field") }
    static var movementPatternField: String { Localization.string("exercise.movement_pattern_field") }
    static var difficultyField: String { Localization.string("exercise.difficulty_field") }
    static var metField: String { Localization.string("exercise.met_field") }
    static var setDurationField: String { Localization.string("exercise.set_duration_field") }
    static var optionalEquipmentField: String { Localization.string("exercise.optional_equipment_field") }
    static var instructionsField: String { Localization.string("exercise.instructions_field") }
    static var videoField: String { Localization.string("exercise.video_field") }
    static var exerciseMediaSectionTitle: String { Localization.string("exercise.media.section_title") }
    static var exerciseMediaStartCaption: String { Localization.string("exercise.media.start_caption") }
    static var exerciseMediaPeakCaption: String { Localization.string("exercise.media.peak_caption") }
    static var exerciseMediaMainCaption: String { Localization.string("exercise.media.main_caption") }
    static var oneRepMaxNotSet: String { Localization.string("onerepmax.not_set") }
    static var noSecondaryMuscles: String { Localization.string("exercise.no_secondary_muscles") }
    static var exerciseFeaturesSectionTitle: String { Localization.string("exercise.features.section_title") }
    static var powerliftingLiftLabel: String { Localization.string("exercise.features.powerlifting") }
    static var axialLoadingLabel: String { Localization.string("exercise.features.axial_loading") }
    static var spinalFlexionLabel: String { Localization.string("exercise.features.spinal_flexion") }
    static var overheadMotionLabel: String { Localization.string("exercise.features.overhead_motion") }
    static var deepKneeFlexionLabel: String { Localization.string("exercise.features.deep_knee_flexion") }
    static var unilateralLabel: String { Localization.string("exercise.features.unilateral") }
    static var nameField: String { Localization.string("profile.name_field") }
    static var ageField: String { Localization.string("profile.age_field") }
    static var genderField: String { Localization.string("profile.gender_field") }
    static var heightField: String { Localization.string("profile.height_field") }
    static var weightField: String { Localization.string("profile.weight_field") }
    static var bodyFatField: String { Localization.string("profile.body_fat_field") }
    static var trainingAgeField: String { Localization.string("profile.training_age_field") }
    static var levelField: String { Localization.string("profile.level_field") }
    static var goalField: String { Localization.string("profile.goal_field") }
    static var frequencyField: String { Localization.string("profile.frequency_field") }
    static var equipmentField: String { Localization.string("profile.equipment_field") }
    static var healthField: String { Localization.string("profile.health_field") }
    static var maxSessionField: String { Localization.string("profile.max_session_field") }
    static var notesField: String { Localization.string("common.notes_field") }
    static var planStatusField: String { Localization.string("plan.status_field") }
    static var daysPerWeekField: String { Localization.string("plan.days_per_week_field") }
    static var newProfileTitle: String { Localization.string("profile.new_title") }
    static var editProfileTitle: String { Localization.string("profile.edit_title") }
    static var createProfile: String { Localization.string("profile.create") }
    static var noProfilesTitle: String { Localization.string("profile.empty_title") }
    static var noProfilesDescription: String { Localization.string("profile.empty_description") }
    static var deleteProfile: String { Localization.string("profile.delete") }
    static var deleteProfileTitle: String { Localization.string("profile.delete_title") }
    static var deleteProfileMessage: String { Localization.string("profile.delete_message") }
    static var selectProfile: String { Localization.string("profile.select") }
    static var currentProfile: String { Localization.string("profile.current") }
    static var oneRepMaxManagement: String { Localization.string("onerepmax.management") }
    static var mainSectionTitle: String { Localization.string("section.main") }
    static var bodySectionTitle: String { Localization.string("section.body") }
    static var trainingSectionTitle: String { Localization.string("section.training") }
    static var equipmentSectionTitle: String { Localization.string("section.equipment") }
    static var healthSectionTitle: String { Localization.string("section.health") }
    static var additionalSectionTitle: String { Localization.string("section.additional") }
    static var actionsSectionTitle: String { Localization.string("section.actions") }
    static var specifyBodyFat: String { Localization.string("profile.specify_body_fat") }
    static var limitSession: String { Localization.string("profile.limit_session") }
    static var sessionLimitLabel: String { Localization.string("profile.session_limit_label") }
    static var bodyFatUnknown: String { Localization.string("profile.body_fat_unknown") }
    static var maxSessionNotSet: String { Localization.string("profile.max_session_not_set") }
    static var bmiLabel: String { Localization.string("profile.bmi") }
    static var bmrLabel: String { Localization.string("profile.bmr") }
    static var tdeeLabel: String { Localization.string("profile.tdee") }
    static var ffmiLabel: String { Localization.string("profile.ffmi") }
    static var targetCaloriesLabel: String { Localization.string("profile.target_calories") }
    static var cancel: String { Localization.string("common.cancel") }
    static var save: String { Localization.string("common.save") }
    static var delete: String { Localization.string("common.delete") }
    static var ok: String { Localization.string("common.ok") }
    static var oneRepMaxTitle: String { Localization.string("onerepmax.title") }
    static var oneRepMaxSectionTitle: String { Localization.string("onerepmax.section_title") }
    static var exerciseField: String { Localization.string("common.exercise_field") }
    static var addOneRepMax: String { Localization.string("onerepmax.add") }
    static var newOneRepMaxTitle: String { Localization.string("onerepmax.new_title") }
    static var editOneRepMaxTitle: String { Localization.string("onerepmax.edit_title") }
    static var noOneRepMaxesTitle: String { Localization.string("onerepmax.empty_title") }
    static var noOneRepMaxesDescription: String { Localization.string("onerepmax.empty_description") }
    static var deleteOneRepMaxTitle: String { Localization.string("onerepmax.delete_title") }
    static var oneRepMaxInvalidWeight: String { Localization.string("onerepmax.invalid_weight") }
    static var allExercisesHaveOneRepMax: String { Localization.string("onerepmax.all_set") }
    static var planActive: String { Localization.string("plan.active") }
    static var planInactive: String { Localization.string("plan.inactive") }
    static var approximateWeightPreviewNote: String { Localization.string("plan.approx_weight_preview_note") }
    static var approximateWeightPlanNote: String { Localization.string("plan.approx_weight_plan_note") }
    static var profileField: String { Localization.string("plan.profile_field") }
    static var specializationField: String { Localization.string("plan.specialization_field") }
    static var generationSectionTitle: String { Localization.string("generator.parameters_section_title") }
    static var generatePlan: String { Localization.string("generator.generate") }
    static var generatedPlanSectionTitle: String { Localization.string("generator.result_section_title") }
    static var emptyDaysWarning: String { Localization.string("generator.empty_days_warning") }
    static var emptyPlanDay: String { Localization.string("plan.empty_day") }
    static var savePlanSectionTitle: String { Localization.string("generator.save_section_title") }
    static var planNameField: String { Localization.string("plan.name_field") }
    static var makePlanActive: String { Localization.string("generator.make_active") }
    static var savePlan: String { Localization.string("generator.save") }
    static var planSavedTitle: String { Localization.string("plan.saved_title") }
    static var planSavedMessage: String { Localization.string("plan.saved_message") }
    static var noPlansTitle: String { Localization.string("plan.empty_title") }
    static var noPlansDescription: String { Localization.string("plan.empty_description") }
    static var savedPlansSectionTitle: String { Localization.string("plan.saved_section_title") }
    static var planMissingDescription: String { Localization.string("plan.missing_description") }
    static var activatePlan: String { Localization.string("plan.activate") }
    static var deletePlan: String { Localization.string("plan.delete") }
    static var deletePlanTitle: String { Localization.string("plan.delete_title") }
    static var deletePlanMessage: String { Localization.string("plan.delete_message") }
    static var editPlanExerciseTitle: String { Localization.string("plan.exercise.edit_title") }
    static var planExercisePickerTitle: String { Localization.string("plan.exercise.picker_title") }
    static var planExerciseParametersSectionTitle: String { Localization.string("plan.exercise.parameters_section_title") }
    static var setsField: String { Localization.string("plan.exercise.sets_field") }
    static var repsField: String { Localization.string("plan.exercise.reps_field") }
    static var durationField: String { Localization.string("plan.exercise.duration_field") }
    static var restField: String { Localization.string("plan.exercise.rest_field") }
    static var specifyWeight: String { Localization.string("plan.exercise.specify_weight") }
    static var validationPlanSets: String { Localization.string("plan.exercise.validation_sets") }
    static var validationPlanReps: String { Localization.string("plan.exercise.validation_reps") }
    static var validationPlanDuration: String { Localization.string("plan.exercise.validation_duration") }
    static var validationPlanRest: String { Localization.string("plan.exercise.validation_rest") }
    static var validationPlanWeight: String { Localization.string("plan.exercise.validation_weight") }
    static var planExerciseUpdateFailed: String { Localization.string("plan.exercise.update_failed") }
    static var avoidAxialLoadingLabel: String { Localization.string("health.avoid_axial_loading") }
    static var avoidSpinalFlexionLabel: String { Localization.string("health.avoid_spinal_flexion") }
    static var avoidOverheadMotionLabel: String { Localization.string("health.avoid_overhead_motion") }
    static var avoidDeepKneeFlexionLabel: String { Localization.string("health.avoid_deep_knee_flexion") }
    static var preferUnilateralLabel: String { Localization.string("health.prefer_unilateral") }

    private static let equipmentEntries: [(Equipment, String)] = [
        (.barbell, "equipment.barbell"),
        (.dumbbells, "equipment.dumbbells"),
        (.powerRack, "equipment.power_rack"),
        (.cableMachine, "equipment.cable_machine"),
        (.machines, "equipment.machines"),
        (.pullUpBar, "equipment.pull_up_bar"),
        (.dipStation, "equipment.dip_station"),
        (.bands, "equipment.bands"),
        (.kettlebells, "equipment.kettlebells"),
        (.cardioMachines, "equipment.cardio_machines"),
        (.bench, "equipment.bench"),
    ]

    private static let healthConstraintEntries: [(HealthConstraint, String)] = [
        (.lowerBackPain, "health.lower_back_pain"),
        (.kneePain, "health.knee_pain"),
        (.shoulderImpingement, "health.shoulder_impingement"),
        (.elbowTendinopathy, "health.elbow_tendinopathy"),
        (.wristPain, "health.wrist_pain"),
        (.hipImpingement, "health.hip_impingement"),
        (.cardiovascularIssue, "health.cardiovascular_issue"),
        (.hernia, "health.hernia"),
        (.custom, "health.custom"),
    ]

    private static let muscleGroupKeys = [
        "muscle.upper_chest",
        "muscle.lower_chest",
        "muscle.lats",
        "muscle.traps",
        "muscle.rhomboids",
        "muscle.quads",
        "muscle.glutes",
        "muscle.hamstrings",
        "muscle.calves",
        "muscle.front_delts",
        "muscle.side_delts",
        "muscle.rear_delts",
        "muscle.biceps",
        "muscle.triceps",
        "muscle.forearms",
        "muscle.abs",
        "muscle.obliques",
        "muscle.lower_back",
    ]

    static func validationMessage(for code: String?) -> String {
        validationMessage(for: code, locale: nil)
    }

    static func validationMessage(for code: String?, locale: Locale?) -> String {
        let key: String
        switch code {
        case "INVALID_NAME": key = "validation.invalid_name"
        case "NAME_TOO_LONG": key = "validation.name_too_long"
        case "INVALID_AGE": key = "validation.invalid_age"
        case "HEIGHT_OUT_OF_RANGE": key = "validation.height_out_of_range"
        case "WEIGHT_OUT_OF_RANGE": key = "validation.weight_out_of_range"
        case "INVALID_BODY_FAT": key = "validation.invalid_body_fat"
        case "INVALID_TRAINING_AGE": key = "validation.invalid_training_age"
        case "INVALID_GENDER": key = "validation.invalid_gender"
        case "INVALID_LEVEL": key = "validation.invalid_level"
        case "INVALID_GOAL": key = "validation.invalid_goal"
        case "INVALID_FREQUENCY": key = "validation.invalid_frequency"
        case "INVALID_MAX_SESSION": key = "validation.invalid_max_session"
        default: key = "validation.default"
        }
        return Localization.string(key, locale: locale)
    }

    static func genderLabel(_ gender: Gender) -> String {
        genderLabel(gender, locale: nil)
    }

    static func genderLabel(_ gender: Gender, locale: Locale?) -> String {
        let key: String
        switch gender {
        case .male: key = "gender.male"
        case .female: key = "gender.female"
        case .other: key = "gender.other"
        }
        return Localization.string(key, locale: locale)
    }

    static func levelLabel(_ level: ExperienceLevel) -> String {
        levelLabel(level, locale: nil)
    }

    static func levelLabel(_ level: ExperienceLevel, locale: Locale?) -> String {
        let key: String
        switch level {
        case .novice: key = "level.novice"
        case .intermediate: key = "level.intermediate"
        case .advanced: key = "level.advanced"
        }
        return Localization.string(key, locale: locale)
    }

    static func goalLabel(_ goal: TrainingGoal) -> String {
        goalLabel(goal, locale: nil)
    }

    static func goalLabel(_ goal: TrainingGoal, locale: Locale?) -> String {
        let key: String
        switch goal {
        case .strength: key = "goal.strength"
        case .hypertrophy: key = "goal.hypertrophy"
        case .weightLoss: key = "goal.weight_loss"
        case .maintenance: key = "goal.maintenance"
        }
        return Localization.string(key, locale: locale)
    }

    static func frequencyLabel(_ frequency: TrainingFrequency) -> String {
        frequencyLabel(frequency, locale: nil)
    }

    static func frequencyLabel(_ frequency: TrainingFrequency, locale: Locale?) -> String {
        Localization.formatted(
            "frequency.value",
            locale: locale,
            arguments: [frequency.days]
        )
    }

    static func equipmentLabel(_ equipment: Equipment) -> String {
        equipmentLabel(equipment, locale: nil)
    }

    static func equipmentLabel(_ equipment: Equipment, locale: Locale?) -> String {
        if equipment.isEmpty {
            return Localization.string("equipment.none", locale: locale)
        }
        if let entry = equipmentEntries.first(where: { equipment.contains($0.0) }) {
            return Localization.string(entry.1, locale: locale)
        }
        return Localization.string("equipment.unknown", locale: locale)
    }

    static func equipmentListLabel(_ equipment: Equipment) -> String {
        equipmentListLabel(equipment, locale: nil)
    }

    static func equipmentListLabel(_ equipment: Equipment, locale: Locale?) -> String {
        guard !equipment.isEmpty else {
            return equipmentLabel(equipment, locale: locale)
        }
        return equipmentEntries
            .filter { equipment.contains($0.0) }
            .map { Localization.string($0.1, locale: locale) }
            .joined(separator: ", ")
    }

    static func healthConstraintLabel(_ constraint: HealthConstraint) -> String {
        healthConstraintLabel(constraint, locale: nil)
    }

    static func healthConstraintLabel(
        _ constraint: HealthConstraint,
        locale: Locale?
    ) -> String {
        if constraint.isEmpty {
            return Localization.string("health.none", locale: locale)
        }
        if let entry = healthConstraintEntries.first(where: { constraint.contains($0.0) }) {
            return Localization.string(entry.1, locale: locale)
        }
        return Localization.string("health.unknown", locale: locale)
    }

    static func healthConstraintListLabel(_ constraints: HealthConstraint) -> String {
        healthConstraintListLabel(constraints, locale: nil)
    }

    static func healthConstraintListLabel(
        _ constraints: HealthConstraint,
        locale: Locale?
    ) -> String {
        guard !constraints.isEmpty else {
            return healthConstraintLabel(constraints, locale: locale)
        }
        return healthConstraintEntries
            .filter { constraints.contains($0.0) }
            .map { Localization.string($0.1, locale: locale) }
            .joined(separator: ", ")
    }

    static func muscleGroupLabel(_ muscle: MuscleGroup) -> String {
        muscleGroupLabel(muscle, locale: nil)
    }

    static func muscleGroupLabel(_ muscle: MuscleGroup, locale: Locale?) -> String {
        guard muscleGroupKeys.indices.contains(muscle.rawValue) else {
            return Localization.string("muscle.unknown", locale: locale)
        }
        return Localization.string(muscleGroupKeys[muscle.rawValue], locale: locale)
    }

    static func structureLabel(_ structure: ExerciseStructure) -> String {
        structureLabel(structure, locale: nil)
    }

    static func structureLabel(_ structure: ExerciseStructure, locale: Locale?) -> String {
        let key = structure == .compound ? "structure.compound" : "structure.isolation"
        return Localization.string(key, locale: locale)
    }

    static func kindLabel(_ kind: ExerciseKind) -> String {
        kindLabel(kind, locale: nil)
    }

    static func kindLabel(_ kind: ExerciseKind, locale: Locale?) -> String {
        let key: String
        switch kind {
        case .resistance: key = "kind.resistance"
        case .olympic: key = "kind.olympic"
        case .cardio: key = "kind.cardio"
        case .mobility: key = "kind.mobility"
        }
        return Localization.string(key, locale: locale)
    }

    static func measurementLabel(_ measurement: ExerciseMeasurement) -> String {
        measurementLabel(measurement, locale: nil)
    }

    static func measurementLabel(
        _ measurement: ExerciseMeasurement,
        locale: Locale?
    ) -> String {
        let key = measurement == .reps ? "measurement.reps" : "measurement.duration"
        return Localization.string(key, locale: locale)
    }

    static func purposeLabel(_ purpose: PurposeType) -> String {
        purposeLabel(purpose, locale: nil)
    }

    static func purposeLabel(_ purpose: PurposeType, locale: Locale?) -> String {
        let key: String
        switch purpose {
        case .main: key = "purpose.main"
        case .accessory: key = "purpose.accessory"
        case .corrective: key = "purpose.corrective"
        case .conditioning: key = "purpose.conditioning"
        case .warmup: key = "purpose.warmup"
        }
        return Localization.string(key, locale: locale)
    }

    static func movementPatternLabel(_ pattern: MovementPattern) -> String {
        movementPatternLabel(pattern, locale: nil)
    }

    static func movementPatternLabel(
        _ pattern: MovementPattern,
        locale: Locale?
    ) -> String {
        let key: String
        switch pattern {
        case .squat: key = "movement.squat"
        case .hinge: key = "movement.hinge"
        case .lunge: key = "movement.lunge"
        case .pushHorizontal: key = "movement.push_horizontal"
        case .pushVertical: key = "movement.push_vertical"
        case .pullHorizontal: key = "movement.pull_horizontal"
        case .pullVertical: key = "movement.pull_vertical"
        case .carry: key = "movement.carry"
        case .rotation: key = "movement.rotation"
        case .other: key = "movement.other"
        }
        return Localization.string(key, locale: locale)
    }

    static func focusLabel(_ focus: SpecializationFocus) -> String {
        focusLabel(focus, locale: nil)
    }

    static func focusLabel(_ focus: SpecializationFocus, locale: Locale?) -> String {
        let key: String
        switch focus {
        case .none: key = "focus.none"
        case .chest: key = "focus.chest"
        case .back: key = "focus.back"
        case .legs: key = "focus.legs"
        case .shoulders: key = "focus.shoulders"
        case .arms: key = "focus.arms"
        case .core: key = "focus.core"
        }
        return Localization.string(key, locale: locale)
    }

    static func planStatusLabel(_ isActive: Bool) -> String {
        planStatusLabel(isActive, locale: nil)
    }

    static func planStatusLabel(_ isActive: Bool, locale: Locale?) -> String {
        Localization.string(isActive ? "plan.active" : "plan.inactive", locale: locale)
    }

    static func specializationNote(for focus: SpecializationFocus) -> String {
        specializationNote(for: focus, locale: nil)
    }

    static func specializationNote(
        for focus: SpecializationFocus,
        locale: Locale?
    ) -> String {
        guard focus != .none else {
            return ""
        }
        return Localization.formatted(
            "plan.specialization_note",
            locale: locale,
            arguments: [
                Localization.string("plan.specialization_field", locale: locale),
                focusLabel(focus, locale: locale),
            ]
        )
    }

    static func planDayTitle(dayIndex: Int, canonicalName: String) -> String {
        planDayTitle(dayIndex: dayIndex, canonicalName: canonicalName, locale: nil)
    }

    static func planDayTitle(
        dayIndex: Int,
        canonicalName: String,
        locale: Locale?
    ) -> String {
        let localizedName = DayLocalization.localizedName(canonicalName, locale: locale)
        guard !localizedName.isEmpty else {
            return Localization.formatted(
                "plan.day_title_empty",
                locale: locale,
                arguments: [dayIndex + 1]
            )
        }
        return Localization.formatted(
            "plan.day_title",
            locale: locale,
            arguments: [dayIndex + 1, localizedName]
        )
    }

    static func ageLabel(_ years: Int) -> String {
        ageLabel(years, locale: nil)
    }

    static func ageLabel(_ years: Int, locale: Locale?) -> String {
        Localization.formatted("age.value", locale: locale, arguments: [years])
    }

    static func exerciseMediaCaption(for phase: ExerciseMediaPhase) -> String {
        exerciseMediaCaption(for: phase, locale: nil)
    }

    static func exerciseMediaCaption(
        for phase: ExerciseMediaPhase,
        locale: Locale?
    ) -> String {
        let key: String
        switch phase {
        case .start: key = "exercise.media.start_caption"
        case .peak: key = "exercise.media.peak_caption"
        case .main: key = "exercise.media.main_caption"
        }
        return Localization.string(key, locale: locale)
    }

    static func exerciseMediaAccessibilityLabel(
        exerciseName: String,
        phase: ExerciseMediaPhase
    ) -> String {
        exerciseMediaAccessibilityLabel(
            exerciseName: exerciseName,
            phase: phase,
            locale: nil
        )
    }

    static func exerciseMediaAccessibilityLabel(
        exerciseName: String,
        phase: ExerciseMediaPhase,
        locale: Locale?
    ) -> String {
        let caption = exerciseMediaCaption(for: phase, locale: locale)
            .lowercased(with: Localization.effectiveLocale(for: locale))
        return Localization.formatted(
            "media.accessibility",
            locale: locale,
            arguments: [exerciseName, caption]
        )
    }

    static func exerciseFeaturesLabel(for exercise: Exercise) -> String {
        exerciseFeaturesLabel(for: exercise, locale: nil)
    }

    static func exerciseFeaturesLabel(
        for exercise: Exercise,
        locale: Locale?
    ) -> String {
        var keys: [String] = []
        if exercise.isPowerliftingLift {
            keys.append("exercise.features.powerlifting")
        }
        if exercise.hasAxialLoading {
            keys.append("exercise.features.axial_loading")
        }
        if exercise.hasSpinalFlexion {
            keys.append("exercise.features.spinal_flexion")
        }
        if exercise.hasOverheadMotion {
            keys.append("exercise.features.overhead_motion")
        }
        if exercise.hasDeepKneeFlexion {
            keys.append("exercise.features.deep_knee_flexion")
        }
        if exercise.isUnilateral {
            keys.append("exercise.features.unilateral")
        }
        guard !keys.isEmpty else {
            return Localization.string("exercise.no_secondary_muscles", locale: locale)
        }
        return keys
            .map { Localization.string($0, locale: locale) }
            .joined(separator: ", ")
    }

    static func profileHealthLabel(for profile: UserProfile) -> String {
        profileHealthLabel(for: profile, locale: nil)
    }

    static func profileHealthLabel(
        for profile: UserProfile,
        locale: Locale?
    ) -> String {
        var keys = healthConstraintEntries
            .filter { profile.healthConstraints.contains($0.0) }
            .map(\.1)
        if profile.avoidAxialLoading {
            keys.append("health.avoid_axial_loading")
        }
        if profile.avoidSpinalFlexion {
            keys.append("health.avoid_spinal_flexion")
        }
        if profile.avoidOverheadMotion {
            keys.append("health.avoid_overhead_motion")
        }
        if profile.avoidDeepKneeFlexion {
            keys.append("health.avoid_deep_knee_flexion")
        }
        if profile.preferUnilateral {
            keys.append("health.prefer_unilateral")
        }
        guard !keys.isEmpty else {
            return Localization.string("health.none", locale: locale)
        }
        return keys
            .map { Localization.string($0, locale: locale) }
            .joined(separator: ", ")
    }
}
