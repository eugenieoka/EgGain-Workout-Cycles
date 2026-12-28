import SwiftUI

struct PlanExerciseEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: PlanExerciseEditorViewModel
    @State private var isShowingExercisePicker = false
    private let client: WorkoutClientProtocol
    private let onSaved: () -> Void

    init(
        planId: Int64,
        dayIndex: Int,
        exercise: PlanExerciseInfo,
        client: WorkoutClientProtocol,
        onSaved: @escaping () -> Void
    ) {
        self.client = client
        self.onSaved = onSaved
        _viewModel = State(
            initialValue: PlanExerciseEditorViewModel(
                planId: planId,
                dayIndex: dayIndex,
                exercise: exercise,
                client: client
            )
        )
    }

    var body: some View {
        @Bindable var viewModel = viewModel
        NavigationStack {
            Form {
                Section(WorkoutStrings.planExerciseParametersSectionTitle) {
                    Button {
                        isShowingExercisePicker = true
                    } label: {
                        HStack(spacing: 8) {
                            Text(WorkoutStrings.exerciseField)
                                .foregroundStyle(.primary)
                            Spacer(minLength: 12)
                            Text(viewModel.exerciseName)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.trailing)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    InfoRow(
                        label: WorkoutStrings.measurementField,
                        value: WorkoutStrings.measurementLabel(viewModel.measurement)
                    )
                    Stepper(value: $viewModel.sets, in: 1...20) {
                        LabeledContent(WorkoutStrings.setsField) {
                            Text(verbatim: "\(viewModel.sets)")
                        }
                    }
                    if viewModel.isDurationBased {
                        Stepper(value: $viewModel.durationSec, in: 1...3600, step: 5) {
                            LabeledContent(WorkoutStrings.durationField) {
                                Text(WorkoutFormat.seconds(viewModel.durationSec))
                            }
                        }
                    } else {
                        Stepper(value: $viewModel.reps, in: 1...100) {
                            LabeledContent(WorkoutStrings.repsField) {
                                Text(verbatim: "\(viewModel.reps)")
                            }
                        }
                    }
                    Stepper(value: $viewModel.restSec, in: 0...3600, step: 15) {
                        LabeledContent(WorkoutStrings.restField) {
                            Text(WorkoutFormat.seconds(viewModel.restSec))
                        }
                    }
                    if !viewModel.isDurationBased {
                        Toggle(WorkoutStrings.specifyWeight, isOn: $viewModel.usesWeight)
                        if viewModel.usesWeight {
                            LabeledContent(WorkoutStrings.weightField) {
                                TextField(
                                    WorkoutStrings.weightField,
                                    value: $viewModel.weightKg,
                                    format: .number
                                )
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .labelsHidden()
                            }
                        }
                    }
                }
            }
            .navigationTitle(WorkoutStrings.editPlanExerciseTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(WorkoutStrings.cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(WorkoutStrings.save) {
                        Task {
                            if await viewModel.save() {
                                onSaved()
                                dismiss()
                            }
                        }
                    }
                    .disabled(viewModel.isSaving)
                }
            }
            .errorAlert($viewModel.errorMessage)
            .sheet(isPresented: $isShowingExercisePicker) {
                PlanExercisePickerView(
                    client: client,
                    selectedExerciseId: viewModel.selectedExerciseId
                ) { exercise in
                    viewModel.selectExercise(exercise)
                }
            }
        }
    }
}

private struct PlanExercisePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: CatalogViewModel
    private let selectedExerciseId: Int64
    private let onSelect: (Exercise) -> Void

    init(
        client: WorkoutClientProtocol,
        selectedExerciseId: Int64,
        onSelect: @escaping (Exercise) -> Void
    ) {
        self.selectedExerciseId = selectedExerciseId
        self.onSelect = onSelect
        _viewModel = State(initialValue: CatalogViewModel(client: client))
    }

    var body: some View {
        @Bindable var viewModel = viewModel
        NavigationStack {
            content
                .navigationTitle(WorkoutStrings.planExercisePickerTitle)
                .navigationBarTitleDisplayMode(.inline)
                .searchable(
                    text: $viewModel.searchText,
                    prompt: WorkoutStrings.catalogSearchPrompt
                )
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(WorkoutStrings.cancel) {
                            dismiss()
                        }
                    }
                }
                .errorAlert($viewModel.errorMessage)
                .task { await viewModel.loadIfNeeded() }
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && viewModel.exercises.isEmpty {
            ProgressView()
        } else if viewModel.exercises.isEmpty {
            ContentUnavailableView {
                Label(WorkoutStrings.catalogEmptyTitle, systemImage: "dumbbell")
            } description: {
                Text(WorkoutStrings.catalogEmptyDescription)
            } actions: {
                Button(WorkoutStrings.retry) {
                    Task { await viewModel.load() }
                }
                .buttonStyle(.borderedProminent)
            }
        } else if sortedFilteredExercises.isEmpty {
            ContentUnavailableView {
                Label(WorkoutStrings.catalogNoResultsTitle, systemImage: "magnifyingglass")
            } description: {
                Text(WorkoutStrings.catalogNoResultsDescription)
            } actions: {
                Button(WorkoutStrings.catalogResetSearchAndFilters) {
                    viewModel.resetSearchAndFilters()
                }
                .buttonStyle(.borderedProminent)
            }
        } else {
            exerciseList
        }
    }

    private var sortedFilteredExercises: [Exercise] {
        viewModel.filteredExercises.sorted {
            ExerciseCatalog.localizedName(for: $0.name)
                .localizedStandardCompare(ExerciseCatalog.localizedName(for: $1.name))
                == .orderedAscending
        }
    }

    private var exerciseList: some View {
        List(sortedFilteredExercises) { exercise in
            Button {
                onSelect(exercise)
                dismiss()
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(ExerciseCatalog.localizedName(for: exercise.name))
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text(
                            verbatim: "\(WorkoutStrings.muscleGroupLabel(exercise.primaryMuscle)) · \(WorkoutStrings.measurementLabel(exercise.measurement))"
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    if exercise.id == selectedExerciseId {
                        Image(systemName: "checkmark")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.tint)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}
