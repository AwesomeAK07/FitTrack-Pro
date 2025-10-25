//
//  NewWorkoutView.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI

struct NewWorkoutView: View {
    @EnvironmentObject var workoutViewModel: WorkoutViewModel
    @EnvironmentObject var exerciseViewModel: ExerciseViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var workoutName = ""
    @State private var selectedExercises: [Exercise] = []
    @State private var showingExerciseLibrary = false
    @State private var isCreatingWorkout = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Workout Name Input
                workoutNameSection
                
                // Selected Exercises
                selectedExercisesSection
                
                // Add Exercise Button
                addExerciseButton
                
                Spacer()
                
                // Create Workout Button
                createWorkoutButton
            }
            .navigationTitle("New Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingExerciseLibrary) {
                ExerciseSelectionView(selectedExercises: $selectedExercises)
            }
        }
    }
    
    // MARK: - Workout Name Section
    private var workoutNameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Workout Name")
                .font(.headline)
                .fontWeight(.semibold)
            
            TextField("Enter workout name", text: $workoutName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
        .padding()
    }
    
    // MARK: - Selected Exercises Section
    private var selectedExercisesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Exercises (\(selectedExercises.count))")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            if selectedExercises.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "dumbbell")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    
                    Text("No exercises selected")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("Tap the button below to add exercises")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(Color(.systemGray6))
                .cornerRadius(8)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(selectedExercises) { exercise in
                        SelectedExerciseRowView(
                            exercise: exercise,
                            onRemove: { removeExercise(exercise) }
                        )
                    }
                }
            }
        }
        .padding()
    }
    
    // MARK: - Add Exercise Button
    private var addExerciseButton: some View {
        Button(action: { showingExerciseLibrary = true }) {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Add Exercise")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .cornerRadius(10)
        }
        .padding(.horizontal)
    }
    
    // MARK: - Create Workout Button
    private var createWorkoutButton: some View {
        Button(action: createWorkout) {
            HStack {
                if isCreatingWorkout {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                }
                
                Text(isCreatingWorkout ? "Creating..." : "Create Workout")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(canCreateWorkout ? Color.blue : Color.gray)
            .cornerRadius(10)
        }
        .disabled(!canCreateWorkout || isCreatingWorkout)
        .padding()
    }
    
    // MARK: - Computed Properties
    private var canCreateWorkout: Bool {
        !workoutName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !selectedExercises.isEmpty
    }
    
    // MARK: - Helper Functions
    private func removeExercise(_ exercise: Exercise) {
        selectedExercises.removeAll { $0.id == exercise.id }
    }
    
    private func createWorkout() {
        guard canCreateWorkout else { return }
        
        isCreatingWorkout = true
        
        // Create workout with selected exercises
        let workoutExercises = selectedExercises.map { exercise in
            WorkoutExercise(exercise: exercise, sets: [], restTime: 60, notes: "")
        }
        
        let newWorkout = Workout(
            name: workoutName.trimmingCharacters(in: .whitespacesAndNewlines),
            date: Date(),
            duration: 0,
            exercises: workoutExercises,
            totalCaloriesBurned: 0,
            notes: "",
            isCompleted: false
        )
        
        // Add to workout view model
        workoutViewModel.workouts.append(newWorkout)
        
        // Start the workout
        workoutViewModel.startWorkout(name: newWorkout.name)
        
        // Dismiss the view
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            dismiss()
        }
    }
}

// MARK: - Selected Exercise Row View
struct SelectedExerciseRowView: View {
    let exercise: Exercise
    let onRemove: () -> Void
    
    var body: some View {
        HStack {
            // Exercise Icon
            ZStack {
                Circle()
                    .fill(exercise.category.color.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: exercise.category.icon)
                    .foregroundColor(exercise.category.color)
                    .font(.title3)
            }
            
            // Exercise Info
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(exercise.category.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Remove Button
            Button(action: onRemove) {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.red)
                    .font(.title3)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Exercise Selection View
struct ExerciseSelectionView: View {
    @EnvironmentObject var exerciseViewModel: ExerciseViewModel
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedExercises: [Exercise]
    
    @State private var searchText = ""
    @State private var selectedCategory: MuscleGroup? = nil
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("Search exercises...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding()
                
                // Category Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(
                            title: "All",
                            isSelected: selectedCategory == nil,
                            action: { selectedCategory = nil }
                        )
                        
                        ForEach(MuscleGroup.allCases, id: \.self) { category in
                            FilterChip(
                                title: category.rawValue,
                                isSelected: selectedCategory == category,
                                action: { selectedCategory = selectedCategory == category ? nil : category }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 8)
                
                // Exercise List
                List {
                    ForEach(filteredExercises) { exercise in
                        ExerciseSelectionRowView(
                            exercise: exercise,
                            isSelected: selectedExercises.contains { $0.id == exercise.id },
                            onToggle: { toggleExercise(exercise) }
                        )
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Select Exercises")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            exerciseViewModel.searchText = searchText
            exerciseViewModel.setCategoryFilter(selectedCategory)
        }
        .onChange(of: searchText) { newValue in
            exerciseViewModel.searchText = newValue
        }
        .onChange(of: selectedCategory) { newValue in
            exerciseViewModel.setCategoryFilter(newValue)
        }
    }
    
    private var filteredExercises: [Exercise] {
        var exercises = exerciseViewModel.exercises
        
        if !searchText.isEmpty {
            exercises = exercises.filter { exercise in
                exercise.name.localizedCaseInsensitiveContains(searchText) ||
                exercise.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        if let category = selectedCategory {
            exercises = exercises.filter { $0.category == category }
        }
        
        return exercises
    }
    
    private func toggleExercise(_ exercise: Exercise) {
        if selectedExercises.contains(where: { $0.id == exercise.id }) {
            selectedExercises.removeAll { $0.id == exercise.id }
        } else {
            selectedExercises.append(exercise)
        }
    }
}

// MARK: - Exercise Selection Row View
struct ExerciseSelectionRowView: View {
    let exercise: Exercise
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        HStack {
            // Exercise Icon
            ZStack {
                Circle()
                    .fill(exercise.category.color.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: exercise.category.icon)
                    .foregroundColor(exercise.category.color)
                    .font(.title3)
            }
            
            // Exercise Info
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(exercise.category.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Selection Button
            Button(action: onToggle) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .blue : .secondary)
                    .font(.title3)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NewWorkoutView()
        .environmentObject(WorkoutViewModel())
        .environmentObject(ExerciseViewModel())
}
