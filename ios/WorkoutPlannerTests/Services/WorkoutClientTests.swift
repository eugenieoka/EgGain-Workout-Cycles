import XCTest
@testable import WorkoutPlanner

final class WorkoutClientTests: XCTestCase {
    private var client: WorkoutClient!

    override func setUpWithError() throws {
        let resourceURL = try XCTUnwrap(Bundle.main.resourceURL)
        let dataDir = resourceURL.appendingPathComponent("data", isDirectory: true).path
        client = try WorkoutClient(databasePath: ":memory:", dataDir: dataDir)
    }

    override func tearDown() {
        client = nil
        super.tearDown()
    }

    func testProfileCatalogAndOneRepMaxFlow() async throws {
        var form = ProfileFormData()
        form.name = "Анна"
        form.gender = .female
        form.goal = .strength
        form.frequency = .days4
        form.availableEquipment = [.barbell, .dumbbells, .bench]
        let profileId = try await client.saveProfile(form)

        let fetchedProfile = try await client.getProfile(id: profileId)
        let profile = try XCTUnwrap(fetchedProfile)
        XCTAssertEqual(profile.id, profileId)
        XCTAssertEqual(profile.name, "Анна")
        XCTAssertEqual(profile.gender, .female)
        XCTAssertEqual(profile.goal, .strength)
        XCTAssertEqual(profile.frequency, .days4)
        XCTAssertEqual(profile.availableEquipment, [.barbell, .dumbbells, .bench])
        XCTAssertEqual(profile.healthConstraints, [])
        XCTAssertNil(profile.maxSessionMinutes)
        XCTAssertEqual(profile.bmi, 24.49, accuracy: 0.01)

        let profiles = try await client.listProfiles()
        XCTAssertEqual(profiles.map(\.id), [profileId])

        form.id = profileId
        form.name = "Анна П."
        form.maxSessionMinutes = 45
        form.healthConstraints = [.kneePain, .lowerBackPain]
        form.avoidDeepKneeFlexion = true
        let updatedId = try await client.saveProfile(form)
        XCTAssertEqual(updatedId, profileId)

        let updatedProfile = try await client.getProfile(id: profileId)
        let updated = try XCTUnwrap(updatedProfile)
        XCTAssertEqual(updated.name, "Анна П.")
        XCTAssertEqual(updated.maxSessionMinutes, 45)
        XCTAssertEqual(updated.healthConstraints, [.kneePain, .lowerBackPain])
        XCTAssertTrue(updated.avoidDeepKneeFlexion)
        XCTAssertEqual(updated.createdAt, profile.createdAt)

        let allExercises = try await client.listExercises(filter: nil)
        XCTAssertEqual(allExercises.count, 58)
        XCTAssertEqual(allExercises.filter(\.isDurationBased).count, 8)
        XCTAssertEqual(allExercises.filter(\.supportsOneRepMax).count, 50)

        var nameFilter = ExerciseFilter()
        nameFilter.nameContains = "BENCH"
        let benchExercises = try await client.listExercises(filter: nameFilter)
        XCTAssertEqual(benchExercises.count, 5)

        var chestFilter = ExerciseFilter()
        chestFilter.primaryMuscle = .chestUpper
        chestFilter.equipment = .barbell
        let chestExercises = try await client.listExercises(filter: chestFilter)
        XCTAssertEqual(Set(chestExercises.map(\.id)), [3, 36])

        let fetchedExercise = try await client.getExercise(id: 3)
        let benchPress = try XCTUnwrap(fetchedExercise)
        XCTAssertEqual(benchPress.name, "Bench Press")
        XCTAssertEqual(benchPress.primaryMuscle, .chestUpper)
        XCTAssertEqual(Set(benchPress.secondaryMuscles), [.shouldersFront, .armsTriceps])
        XCTAssertEqual(benchPress.requiredEquipment, [.barbell, .bench])
        XCTAssertEqual(benchPress.structure, .compound)
        XCTAssertEqual(benchPress.measurement, .reps)
        XCTAssertEqual(benchPress.movementPattern, .pushHorizontal)
        XCTAssertEqual(benchPress.selectionPriority, 100)

        let plankExerciseValue = try await client.getExercise(id: 20)
        let plankExercise = try XCTUnwrap(plankExerciseValue)
        XCTAssertEqual(plankExercise.name, "Plank")
        XCTAssertEqual(plankExercise.measurement, .duration)
        XCTAssertTrue(plankExercise.isDurationBased)
        XCTAssertFalse(plankExercise.supportsOneRepMax)

        let missingExercise = try await client.getExercise(id: 999_999)
        XCTAssertNil(missingExercise)

        let initialMaxes = try await client.listOneRepMaxes(profileId: profileId)
        XCTAssertTrue(initialMaxes.isEmpty)

        try await client.setOneRepMax(profileId: profileId, exerciseId: 3, weightKg: 80)
        let maxes = try await client.listOneRepMaxes(profileId: profileId)
        XCTAssertEqual(maxes.count, 1)
        XCTAssertEqual(maxes[0].exerciseId, 3)
        XCTAssertEqual(maxes[0].exerciseName, "Bench Press")
        XCTAssertEqual(maxes[0].weightKg, 80, accuracy: 0.001)

        try await client.removeOneRepMax(profileId: profileId, exerciseId: 3)
        let maxesAfterRemove = try await client.listOneRepMaxes(profileId: profileId)
        XCTAssertTrue(maxesAfterRemove.isEmpty)

        let deleted = try await client.deleteProfile(id: profileId)
        XCTAssertTrue(deleted)
        let profilesAfterDelete = try await client.listProfiles()
        XCTAssertTrue(profilesAfterDelete.isEmpty)
    }

    func testUpdatePlanExerciseReplacesExercise() async throws {
        var form = ProfileFormData()
        form.name = "Замена"
        form.goal = .strength
        form.frequency = .days3
        let profileId = try await client.saveProfile(form)
        let generated = try await client.generatePlan(profileId: profileId, focus: .none)
        let planId = try await client.saveGeneratedPlan(
            generated,
            profileId: profileId,
            name: "План для замены",
            isActive: true,
            notes: ""
        )
        let initialPlanValue = try await client.getPlan(id: planId)
        let initialPlan = try XCTUnwrap(initialPlanValue)
        let target = try XCTUnwrap(initialPlan.days.first?.exercises.first)
        let catalog = try await client.listExercises(filter: nil)
        let durationExercise = try XCTUnwrap(
            catalog.first { $0.id != target.exerciseId && $0.isDurationBased }
        )
        let repsExercise = try XCTUnwrap(
            catalog.first { $0.id != durationExercise.id && !$0.isDurationBased }
        )

        let replacedWithDuration = try await client.updatePlanExercise(
            planId: planId,
            dayIndex: 0,
            position: target.position,
            exerciseId: durationExercise.id,
            sets: 4,
            reps: nil,
            durationSec: 40,
            restSec: 75,
            weightKg: nil
        )
        XCTAssertTrue(replacedWithDuration)
        let durationPlanValue = try await client.getPlan(id: planId)
        let durationPlan = try XCTUnwrap(durationPlanValue)
        let durationResult = try XCTUnwrap(
            durationPlan.exercise(dayIndex: 0, position: target.position)
        )
        XCTAssertEqual(durationResult.exerciseId, durationExercise.id)
        XCTAssertEqual(durationResult.exerciseName, durationExercise.name)
        XCTAssertEqual(durationResult.measurement, .duration)
        XCTAssertEqual(durationResult.sets, 4)
        XCTAssertEqual(durationResult.reps, 0)
        XCTAssertEqual(durationResult.durationSec, 40)
        XCTAssertEqual(durationResult.restSec, 75)
        XCTAssertNil(durationResult.weightKg)

        let replacedWithReps = try await client.updatePlanExercise(
            planId: planId,
            dayIndex: 0,
            position: target.position,
            exerciseId: repsExercise.id,
            sets: 3,
            reps: 12,
            durationSec: nil,
            restSec: 90,
            weightKg: 20
        )
        XCTAssertTrue(replacedWithReps)
        let repsPlanValue = try await client.getPlan(id: planId)
        let repsPlan = try XCTUnwrap(repsPlanValue)
        let repsResult = try XCTUnwrap(
            repsPlan.exercise(dayIndex: 0, position: target.position)
        )
        XCTAssertEqual(repsResult.exerciseId, repsExercise.id)
        XCTAssertEqual(repsResult.exerciseName, repsExercise.name)
        XCTAssertEqual(repsResult.measurement, .reps)
        XCTAssertEqual(repsResult.sets, 3)
        XCTAssertEqual(repsResult.reps, 12)
        XCTAssertNil(repsResult.durationSec)
        XCTAssertEqual(repsResult.weightKg, 20)

        do {
            _ = try await client.updatePlanExercise(
                planId: planId,
                dayIndex: 0,
                position: target.position,
                exerciseId: 999_999,
                sets: 3,
                reps: 12,
                durationSec: nil,
                restSec: 90,
                weightKg: nil
            )
            XCTFail("Expected exercise not found error")
        } catch let error as WorkoutError {
            XCTAssertEqual(error, .exerciseNotFound)
        }
    }

    func testGenerationPlanEditingAndErrors() async throws {
        var form = ProfileFormData()
        form.name = "Сила"
        form.goal = .strength
        form.frequency = .days4
        form.maxSessionMinutes = 90
        let profileId = try await client.saveProfile(form)
        try await client.setOneRepMax(profileId: profileId, exerciseId: 1, weightKg: 100)

        let generated = try await client.generatePlan(profileId: profileId, focus: .legs)
        XCTAssertEqual(generated.focus, .legs)
        XCTAssertEqual(generated.days.map(\.dayIndex), [0, 1, 2, 3])
        XCTAssertFalse(generated.isEmpty)

        let generatedExercises = generated.days.flatMap(\.exercises)
        XCTAssertFalse(generatedExercises.isEmpty)
        XCTAssertTrue(generatedExercises.allSatisfy { $0.sets == 4 && $0.restSec == 270 })
        XCTAssertFalse(generatedExercises.contains { $0.measurement == .duration })
        for entry in generatedExercises {
            if entry.measurement == .duration {
                XCTAssertEqual(entry.reps, 0)
                XCTAssertNotNil(entry.durationSec)
                XCTAssertGreaterThan(entry.durationSec ?? 0, 0)
                XCTAssertNil(entry.weightKg)
            } else {
                XCTAssertEqual(entry.reps, 5)
                XCTAssertNil(entry.durationSec)
            }
        }
        let squatEntries = generatedExercises.filter { $0.exerciseId == 1 }
        XCTAssertFalse(squatEntries.isEmpty)
        for entry in squatEntries {
            XCTAssertEqual(entry.weightKg ?? 0, 85, accuracy: 0.001)
        }
        XCTAssertTrue(generatedExercises.filter { $0.exerciseId != 1 }.allSatisfy { $0.weightKg == nil })

        let planId = try await client.saveGeneratedPlan(
            generated,
            profileId: profileId,
            name: "Силовой план",
            isActive: true,
            notes: "Тест"
        )
        let fetchedPlan = try await client.getPlan(id: planId)
        let plan = try XCTUnwrap(fetchedPlan)
        XCTAssertEqual(plan.id, planId)
        XCTAssertEqual(plan.userId, profileId)
        XCTAssertEqual(plan.name, "Силовой план")
        XCTAssertEqual(plan.goal, .strength)
        XCTAssertEqual(plan.daysPerWeek, 4)
        XCTAssertTrue(plan.isActive)
        XCTAssertEqual(plan.notes, "Тест")
        XCTAssertTrue(plan.hasWorkingWeight)

        let plans = try await client.listPlans(profileId: profileId)
        XCTAssertEqual(plans.map(\.id), [planId])

        let target = try XCTUnwrap(plan.days.first?.exercises.first)
        let updated = try await client.updatePlanExercise(
            planId: planId,
            dayIndex: 0,
            position: 0,
            exerciseId: target.exerciseId,
            sets: 5,
            reps: 3,
            durationSec: nil,
            restSec: 180,
            weightKg: 90
        )
        XCTAssertTrue(updated)

        let editedPlanValue = try await client.getPlan(id: planId)
        let editedPlan = try XCTUnwrap(editedPlanValue)
        let edited = try XCTUnwrap(editedPlan.days.first?.exercises.first)
        XCTAssertEqual(edited.exerciseId, target.exerciseId)
        XCTAssertEqual(edited.sets, 5)
        XCTAssertEqual(edited.reps, 3)
        XCTAssertEqual(edited.restSec, 180)
        XCTAssertEqual(edited.weightKg ?? 0, 90, accuracy: 0.001)
        XCTAssertEqual(editedPlan.name, "Силовой план")
        XCTAssertEqual(editedPlan.notes, "Тест")
        XCTAssertTrue(editedPlan.isActive)

        let missingUpdate = try await client.updatePlanExercise(
            planId: planId,
            dayIndex: 99,
            position: 0,
            exerciseId: target.exerciseId,
            sets: 3,
            reps: 8,
            durationSec: nil,
            restSec: 60,
            weightKg: nil
        )
        XCTAssertFalse(missingUpdate)

        var durationForm = ProfileFormData()
        durationForm.name = "Длительность"
        durationForm.goal = .strength
        durationForm.frequency = .days4
        durationForm.availableEquipment = []
        let durationProfileId = try await client.saveProfile(durationForm)
        let durationGenerated = try await client.generatePlan(profileId: durationProfileId, focus: .none)
        XCTAssertTrue(durationGenerated.days.flatMap(\.exercises).contains { $0.measurement == .duration })
        let durationPlanId = try await client.saveGeneratedPlan(
            durationGenerated,
            profileId: durationProfileId,
            name: "Длительность",
            isActive: false,
            notes: ""
        )
        let durationPlanValue = try await client.getPlan(id: durationPlanId)
        let durationPlan = try XCTUnwrap(durationPlanValue)
        let durationDay = try XCTUnwrap(
            durationPlan.days.first { day in
                day.exercises.contains { $0.measurement == .duration }
            }
        )
        let editedDuration = try XCTUnwrap(
            durationDay.exercises.first { $0.measurement == .duration }
        )
        let durationUpdated = try await client.updatePlanExercise(
            planId: durationPlanId,
            dayIndex: durationDay.dayIndex,
            position: editedDuration.position,
            exerciseId: editedDuration.exerciseId,
            sets: 3,
            reps: nil,
            durationSec: 50,
            restSec: 45,
            weightKg: nil
        )
        XCTAssertTrue(durationUpdated)
        let updatedDurationPlanValue = try await client.getPlan(id: durationPlanId)
        let updatedDurationPlan = try XCTUnwrap(updatedDurationPlanValue)
        let durationExercise = try XCTUnwrap(
            updatedDurationPlan.exercise(dayIndex: durationDay.dayIndex, position: editedDuration.position)
        )
        XCTAssertEqual(durationExercise.measurement, .duration)
        XCTAssertEqual(durationExercise.reps, 0)
        XCTAssertEqual(durationExercise.durationSec, 50)
        XCTAssertNil(durationExercise.weightKg)

        do {
            _ = try await client.updatePlanExercise(
                planId: planId,
                dayIndex: 0,
                position: 0,
                exerciseId: target.exerciseId,
                sets: 0,
                reps: 8,
                durationSec: nil,
                restSec: 60,
                weightKg: nil
            )
            XCTFail("Expected validation error")
        } catch let error as WorkoutError {
            XCTAssertEqual(error, .validation(code: nil))
            XCTAssertEqual(error.message, WorkoutStrings.validationDefault)
        }

        let secondId = try await client.saveGeneratedPlan(
            generated,
            profileId: profileId,
            name: "Второй",
            isActive: false,
            notes: ""
        )
        let activated = try await client.activatePlan(id: secondId)
        XCTAssertTrue(activated)
        let firstPlanValue = try await client.getPlan(id: planId)
        let secondPlanValue = try await client.getPlan(id: secondId)
        let firstPlan = try XCTUnwrap(firstPlanValue)
        let secondPlan = try XCTUnwrap(secondPlanValue)
        XCTAssertFalse(firstPlan.isActive)
        XCTAssertTrue(secondPlan.isActive)

        let deleted = try await client.deletePlan(id: planId)
        XCTAssertTrue(deleted)
        let deletedPlan = try await client.getPlan(id: planId)
        XCTAssertNil(deletedPlan)

        do {
            _ = try await client.listOneRepMaxes(profileId: 999_999)
            XCTFail("Expected profile not found")
        } catch let error as WorkoutError {
            XCTAssertEqual(error, .profileNotFound)
            XCTAssertEqual(error.message, WorkoutStrings.errorProfileNotFound)
        }

        do {
            try await client.setOneRepMax(profileId: profileId, exerciseId: 999_999, weightKg: 50)
            XCTFail("Expected exercise not found")
        } catch let error as WorkoutError {
            XCTAssertEqual(error, .exerciseNotFound)
            XCTAssertEqual(error.message, WorkoutStrings.errorExerciseNotFound)
        }

        var invalidForm = ProfileFormData()
        invalidForm.name = "   "
        do {
            _ = try await client.saveProfile(invalidForm)
            XCTFail("Expected validation error")
        } catch let error as WorkoutError {
            XCTAssertEqual(error, .validation(code: "INVALID_NAME"))
            XCTAssertEqual(error.message, WorkoutStrings.validationInvalidName)
        }

        var emptyForm = ProfileFormData()
        emptyForm.name = "Короткая сессия"
        emptyForm.goal = .strength
        emptyForm.maxSessionMinutes = 10
        let emptyProfileId = try await client.saveProfile(emptyForm)
        let emptyPlan = try await client.generatePlan(profileId: emptyProfileId, focus: .none)
        XCTAssertTrue(emptyPlan.isEmpty)
        do {
            _ = try await client.saveGeneratedPlan(
                emptyPlan,
                profileId: emptyProfileId,
                name: "Пустой",
                isActive: false,
                notes: ""
            )
            XCTFail("Expected empty plan error")
        } catch let error as WorkoutError {
            XCTAssertEqual(error, .emptyPlan)
            XCTAssertEqual(error.message, WorkoutStrings.errorEmptyPlan)
        }
    }

    func testMockClientSupportsPreviewFlows() async throws {
        let exercises = try await client.listExercises(filter: nil)
        let mock = MockWorkoutClient(exercises: exercises)

        var form = ProfileFormData()
        form.name = "Мок"
        let profileId = try await mock.saveProfile(form)
        let profileValue = try await mock.getProfile(id: profileId)
        let profile = try XCTUnwrap(profileValue)
        XCTAssertEqual(profile.name, "Мок")
        XCTAssertGreaterThan(profile.bmi, 0)

        try await mock.setOneRepMax(profileId: profileId, exerciseId: 1, weightKg: 100)
        let maxes = try await mock.listOneRepMaxes(profileId: profileId)
        XCTAssertEqual(maxes.map(\.exerciseId), [1])

        let generated = try await mock.generatePlan(profileId: profileId, focus: .back)
        XCTAssertEqual(generated.focus, .back)
        XCTAssertEqual(generated.days.count, 3)
        XCTAssertTrue(generated.days.allSatisfy { !$0.exercises.isEmpty })
        XCTAssertTrue(generated.hasWorkingWeight)
        for day in generated.days {
            let squat = try XCTUnwrap(day.exercises.first { $0.exerciseId == 1 })
            XCTAssertEqual(squat.weightKg ?? 0, 75, accuracy: 0.001)
        }

        mock.generatedPlanProvider = { _, focus in
            GeneratedPlan(
                id: UUID(),
                focus: focus,
                days: [
                    GeneratedDay(
                        dayIndex: 0,
                        name: "День 1",
                        exercises: [
                            GeneratedExercise(
                                exerciseId: 1,
                                exerciseName: "Barbell Back Squat",
                                sets: 4,
                                reps: 6,
                                restSec: 120,
                                weightKg: 80
                            )
                        ]
                    )
                ]
            )
        }
        let provided = try await mock.generatePlan(profileId: profileId, focus: .legs)
        XCTAssertEqual(provided.focus, .legs)
        XCTAssertEqual(provided.days.count, 1)
        XCTAssertTrue(provided.hasWorkingWeight)

        let planId = try await mock.saveGeneratedPlan(
            provided,
            profileId: profileId,
            name: "Мок-план",
            isActive: true,
            notes: "Заметка"
        )
        let planValue = try await mock.getPlan(id: planId)
        let plan = try XCTUnwrap(planValue)
        XCTAssertEqual(plan.goal, .hypertrophy)
        XCTAssertEqual(plan.days.count, 1)
        XCTAssertEqual(plan.notes, "Заметка")

        let edited = try await mock.updatePlanExercise(
            planId: planId,
            dayIndex: 0,
            position: 0,
            exerciseId: 1,
            sets: 5,
            reps: 6,
            durationSec: nil,
            restSec: 90,
            weightKg: nil
        )
        XCTAssertTrue(edited)
        let editedPlanValue = try await mock.getPlan(id: planId)
        let editedPlan = try XCTUnwrap(editedPlanValue)
        let exercise = try XCTUnwrap(editedPlan.days.first?.exercises.first)
        XCTAssertEqual(exercise.sets, 5)
        XCTAssertEqual(exercise.reps, 6)
        XCTAssertEqual(exercise.restSec, 90)
        XCTAssertNil(exercise.weightKg)

        let benchPress = try XCTUnwrap(exercises.first { $0.id == 3 })
        let replaced = try await mock.updatePlanExercise(
            planId: planId,
            dayIndex: 0,
            position: 0,
            exerciseId: benchPress.id,
            sets: 3,
            reps: 12,
            durationSec: nil,
            restSec: 60,
            weightKg: 35
        )
        XCTAssertTrue(replaced)
        let replacedPlanValue = try await mock.getPlan(id: planId)
        let replacedPlan = try XCTUnwrap(replacedPlanValue)
        let replacedExercise = try XCTUnwrap(replacedPlan.days.first?.exercises.first)
        XCTAssertEqual(replacedExercise.exerciseId, benchPress.id)
        XCTAssertEqual(replacedExercise.exerciseName, benchPress.name)
        XCTAssertEqual(replacedExercise.measurement, .reps)
        XCTAssertEqual(replacedExercise.sets, 3)
        XCTAssertEqual(replacedExercise.reps, 12)
        XCTAssertEqual(replacedExercise.restSec, 60)
        XCTAssertEqual(replacedExercise.weightKg, 35)

        do {
            _ = try await mock.updatePlanExercise(
                planId: planId,
                dayIndex: 0,
                position: 0,
                exerciseId: 999_999,
                sets: 3,
                reps: 12,
                durationSec: nil,
                restSec: 60,
                weightKg: nil
            )
            XCTFail("Expected exercise not found error")
        } catch let error as WorkoutError {
            XCTAssertEqual(error, .exerciseNotFound)
        }
        let unchangedAfterErrorValue = try await mock.getPlan(id: planId)
        let unchangedAfterError = try XCTUnwrap(unchangedAfterErrorValue)
        XCTAssertEqual(unchangedAfterError.days.first?.exercises.first?.exerciseId, benchPress.id)

        let deleted = try await mock.deletePlan(id: planId)
        XCTAssertTrue(deleted)
        let plansAfterDelete = try await mock.listPlans(profileId: profileId)
        XCTAssertTrue(plansAfterDelete.isEmpty)

        let plank = try XCTUnwrap(exercises.first { $0.name == "Plank" })
        let durationMock = MockWorkoutClient(exercises: [plank])
        var durationForm = ProfileFormData()
        durationForm.name = "Длительность"
        let durationProfileId = try await durationMock.saveProfile(durationForm)
        let durationGenerated = try await durationMock.generatePlan(
            profileId: durationProfileId,
            focus: .none
        )
        let generatedEntry = try XCTUnwrap(
            durationGenerated.days.first?.exercises.first
        )
        XCTAssertEqual(generatedEntry.measurement, .duration)
        XCTAssertEqual(generatedEntry.reps, 0)
        XCTAssertEqual(generatedEntry.durationSec, plank.estimatedSetDurationSec)
        XCTAssertNil(generatedEntry.weightKg)
        XCTAssertTrue(durationGenerated.days.allSatisfy { day in
            day.exercises.allSatisfy { $0.measurement == .duration }
        })

        let durationPlanId = try await durationMock.saveGeneratedPlan(
            durationGenerated,
            profileId: durationProfileId,
            name: "Длительность",
            isActive: true,
            notes: ""
        )
        let durationUpdated = try await durationMock.updatePlanExercise(
            planId: durationPlanId,
            dayIndex: 0,
            position: 0,
            exerciseId: plank.id,
            sets: 3,
            reps: nil,
            durationSec: 45,
            restSec: 30,
            weightKg: nil
        )
        XCTAssertTrue(durationUpdated)
        let durationPlanValue = try await durationMock.getPlan(id: durationPlanId)
        let durationPlan = try XCTUnwrap(durationPlanValue)
        let durationExercise = try XCTUnwrap(durationPlan.days.first?.exercises.first)
        XCTAssertEqual(durationExercise.measurement, .duration)
        XCTAssertEqual(durationExercise.sets, 3)
        XCTAssertEqual(durationExercise.reps, 0)
        XCTAssertEqual(durationExercise.durationSec, 45)
        XCTAssertEqual(durationExercise.restSec, 30)
        XCTAssertNil(durationExercise.weightKg)

        let invalidDurationEdits: [(Int?, Int?, Double?)] = [
            (nil, 0, nil),
            (nil, 3601, nil),
            (nil, nil, nil),
            (10, 45, nil),
            (nil, 45, 10),
        ]
        for (reps, durationSec, weightKg) in invalidDurationEdits {
            do {
                _ = try await durationMock.updatePlanExercise(
                    planId: durationPlanId,
                    dayIndex: 0,
                    position: 0,
                    exerciseId: plank.id,
                    sets: 3,
                    reps: reps,
                    durationSec: durationSec,
                    restSec: 30,
                    weightKg: weightKg
                )
                XCTFail("Expected validation error for duration edit")
            } catch let error as WorkoutError {
                XCTAssertEqual(error, .validation(code: nil))
            }
        }
        do {
            try await durationMock.setOneRepMax(
                profileId: durationProfileId,
                exerciseId: plank.id,
                weightKg: 10
            )
            XCTFail("Expected unsupported measurement error")
        } catch let error as WorkoutError {
            XCTAssertEqual(error, .unsupportedMeasurement)
            XCTAssertEqual(error.message, WorkoutStrings.errorUnsupportedMeasurement)
        }
        let maxesAfterUnsupported = try await durationMock.listOneRepMaxes(profileId: durationProfileId)
        XCTAssertTrue(maxesAfterUnsupported.isEmpty)

        mock.errorToThrow = .database
        do {
            _ = try await mock.listProfiles()
            XCTFail("Expected injected error")
        } catch let error as WorkoutError {
            XCTAssertEqual(error, .database)
            XCTAssertEqual(error.message, WorkoutStrings.errorDatabase)
        }
    }
}
