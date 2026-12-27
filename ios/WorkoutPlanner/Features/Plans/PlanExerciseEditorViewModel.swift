import Foundation
import Observation

@MainActor
@Observable
final class PlanExerciseEditorViewModel {
    private let client: WorkoutClientProtocol

    let planId: Int64
    let dayIndex: Int
    let position: Int
    private(set) var selectedExerciseId: Int64
    private(set) var exerciseName: String
    private(set) var measurement: ExerciseMeasurement

    var sets: Int
    var reps: Int
    var durationSec: Int
    var restSec: Int
    var usesWeight: Bool
    var weightKg: Double
    private(set) var isSaving = false
    var errorMessage: String?

    var isDurationBased: Bool {
        measurement == .duration
    }

    init(
        planId: Int64,
        dayIndex: Int,
        exercise: PlanExerciseInfo,
        client: WorkoutClientProtocol
    ) {
        let initialMeasurement = exercise.measurement
        self.planId = planId
        self.dayIndex = dayIndex
        self.client = client
        position = exercise.position
        selectedExerciseId = exercise.exerciseId
        exerciseName = ExerciseCatalog.localizedName(for: exercise.exerciseName)
        measurement = initialMeasurement
        sets = exercise.sets
        reps = exercise.reps
        durationSec = exercise.durationSec ?? 30
        restSec = exercise.restSec
        if initialMeasurement == .reps, let existingWeight = exercise.weightKg {
            usesWeight = true
            weightKg = existingWeight
        } else {
            usesWeight = false
            weightKg = 0
        }
    }

    func selectExercise(_ exercise: Exercise) {
        guard exercise.id != selectedExerciseId else {
            return
        }

        let measurementChanged = exercise.measurement != measurement
        selectedExerciseId = exercise.id
        exerciseName = ExerciseCatalog.localizedName(for: exercise.name)
        measurement = exercise.measurement
        usesWeight = false
        weightKg = 0
        if measurementChanged {
            if measurement == .duration {
                durationSec = 30
            } else {
                reps = 10
            }
        }
    }

    func save() async -> Bool {
        guard !isSaving else {
            return false
        }
        guard (1...20).contains(sets) else {
            errorMessage = WorkoutStrings.validationPlanSets
            return false
        }
        guard (0...3600).contains(restSec) else {
            errorMessage = WorkoutStrings.validationPlanRest
            return false
        }

        let repsValue: Int?
        let durationValue: Int?
        let weight: Double?
        if isDurationBased {
            guard (1...3600).contains(durationSec) else {
                errorMessage = WorkoutStrings.validationPlanDuration
                return false
            }
            repsValue = nil
            durationValue = durationSec
            weight = nil
        } else {
            guard (1...100).contains(reps) else {
                errorMessage = WorkoutStrings.validationPlanReps
                return false
            }
            if usesWeight {
                guard weightKg.isFinite, (0...1000).contains(weightKg) else {
                    errorMessage = WorkoutStrings.validationPlanWeight
                    return false
                }
                weight = weightKg
            } else {
                weight = nil
            }
            repsValue = reps
            durationValue = nil
        }

        isSaving = true
        defer { isSaving = false }
        do {
            let updated = try await client.updatePlanExercise(
                planId: planId,
                dayIndex: dayIndex,
                position: position,
                exerciseId: selectedExerciseId,
                sets: sets,
                reps: repsValue,
                durationSec: durationValue,
                restSec: restSec,
                weightKg: weight
            )
            guard updated else {
                errorMessage = WorkoutStrings.planExerciseUpdateFailed
                return false
            }
            errorMessage = nil
            return true
        } catch {
            errorMessage = WorkoutError.message(for: error)
            return false
        }
    }
}
