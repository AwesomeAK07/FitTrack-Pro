//
//  ActiveWorkoutView.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI

struct ActiveWorkoutView: View {
    @EnvironmentObject var workoutViewModel: WorkoutViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedExerciseIndex = 0
    @State private var showingAddSet = false
    @State private var showingEndWorkout = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if let workout = workoutViewModel.currentWorkout {
                    // Workout Header
                    workoutHeaderView(workout: workout)
                    
                    // Timer and Stats
                    timerAndStatsView
                    
                    // Exercise Selector
                    if !workout.exercises.isEmpty {
                        exerciseSelectorView
                        
                        // Current Exercise
                        currentExerciseView
                    } else {
                        emptyExercisesView
                    }
                    
                    Spacer()
                    
                    // Action Buttons
                    actionButtonsView
                } else {
                    // No active workout
                    noActiveWorkoutView
                }
            }
            .navigationTitle("Active Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("End") {
                        showingEndWorkout = true
                    }
                    .foregroundColor(.red)
                }
            }
            .sheet(isPresented: $showingAddSet) {
                AddSetView(
                    exercise: workoutViewModel.currentWorkout?.exercises[selectedExerciseIndex].exercise ?? Exercise(
                        name: "",
                        category: .chest,
                        description: "",
                        instructions: [],
                        equipment: .bodyweight,
                        difficulty: .beginner,
                        muscleGroups: []
                    ),
                    onAddSet: { set in
                        addSetToCurrentExercise(set)
                    }
                )
            }
            .alert("End Workout", isPresented: $showingEndWorkout) {
                Button("Cancel", role: .cancel) { }
                Button("End Workout", role: .destructive) {
                    workoutViewModel.endWorkout()
                    dismiss()
                }
            } message: {
                Text("Are you sure you want to end this workout? All progress will be saved.")
            }
        }
    }
    
    // MARK: - Workout Header View
    private func workoutHeaderView(workout: Workout) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(workout.name)
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Started at \(workout.date, style: .time)")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
    }
    
    // MARK: - Timer and Stats View
    private var timerAndStatsView: some View {
        HStack(spacing: 20) {
            VStack(spacing: 4) {
                Text("Duration")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(formatDuration(workoutViewModel.workoutDuration))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            VStack(spacing: 4) {
                Text("Calories")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(String(format: "%.0f", workoutViewModel.totalCaloriesBurned))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
            }
            
            Spacer()
            
            VStack(spacing: 4) {
                Text("Sets")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(workoutViewModel.currentWorkout?.totalSets ?? 0)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(Color(.systemGray6))
    }
    
    // MARK: - Exercise Selector View
    private var exerciseSelectorView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(workoutViewModel.currentWorkout?.exercises.enumerated() ?? [].enumerated()), id: \.element.id) { index, exercise in
                    ExerciseSelectorButton(
                        exercise: exercise.exercise,
                        isSelected: index == selectedExerciseIndex,
                        setCount: exercise.sets.count,
                        onTap: { selectedExerciseIndex = index }
                    )
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Current Exercise View
    private var currentExerciseView: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let workout = workoutViewModel.currentWorkout,
               selectedExerciseIndex < workout.exercises.count {
                let currentExercise = workout.exercises[selectedExerciseIndex]
                
                // Exercise Info
                HStack {
                    ZStack {
                        Circle()
                            .fill(currentExercise.exercise.category.color.opacity(0.2))
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: currentExercise.exercise.category.icon)
                            .foregroundColor(currentExercise.exercise.category.color)
                            .font(.title2)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(currentExercise.exercise.name)
                            .font(.title3)
                            .fontWeight(.bold)
                        
                        Text(currentExercise.exercise.category.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                
                // Sets List
                if currentExercise.sets.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "dumbbell")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        
                        Text("No sets recorded yet")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Button("Add First Set") {
                            showingAddSet = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                } else {
                    VStack(spacing: 8) {
                        ForEach(currentExercise.sets.sorted(by: { $0.setNumber < $1.setNumber })) { set in
                            SetRowView(set: set)
                        }
                    }
                }
            }
        }
        .padding()
    }
    
    // MARK: - Empty Exercises View
    private var emptyExercisesView: some View {
        VStack(spacing: 20) {
            Image(systemName: "dumbbell")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Exercises Added")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Add exercises to start tracking your workout")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
    
    // MARK: - No Active Workout View
    private var noActiveWorkoutView: some View {
        VStack(spacing: 20) {
            Image(systemName: "dumbbell")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Active Workout")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Start a workout to begin tracking")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Button("Start Workout") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
    
    // MARK: - Action Buttons View
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            Button("Add Set") {
                showingAddSet = true
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .frame(maxWidth: .infinity)
            
            Button("End Workout") {
                showingEndWorkout = true
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .frame(maxWidth: .infinity)
        }
        .padding()
    }
    
    // MARK: - Helper Functions
    private func addSetToCurrentExercise(_ set: ExerciseSet) {
        guard let workout = workoutViewModel.currentWorkout,
              selectedExerciseIndex < workout.exercises.count else { return }
        
        let exerciseId = workout.exercises[selectedExerciseIndex].id
        let newSet = ExerciseSet(
            setNumber: workout.exercises[selectedExerciseIndex].sets.count + 1,
            reps: set.reps,
            weight: set.weight,
            restTime: set.restTime,
            notes: set.notes,
            isCompleted: true
        )
        
        workoutViewModel.addSetToExercise(exerciseId: exerciseId, set: newSet)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
}

// MARK: - Exercise Selector Button
struct ExerciseSelectorButton: View {
    let exercise: Exercise
    let isSelected: Bool
    let setCount: Int
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? exercise.category.color : exercise.category.color.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: exercise.category.icon)
                        .foregroundColor(isSelected ? .white : exercise.category.color)
                        .font(.title3)
                }
                
                Text(exercise.name)
                    .font(.caption)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                Text("\(setCount) sets")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 12)
            .background(isSelected ? Color(.systemGray5) : Color.clear)
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Add Set View
struct AddSetView: View {
    let exercise: Exercise
    let onAddSet: (ExerciseSet) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var reps = 10
    @State private var weight = 0.0
    @State private var notes = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Exercise Info
                HStack {
                    ZStack {
                        Circle()
                            .fill(exercise.category.color.opacity(0.2))
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: exercise.category.icon)
                            .foregroundColor(exercise.category.color)
                            .font(.title2)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(exercise.name)
                            .font(.title3)
                            .fontWeight(.bold)
                        
                        Text(exercise.category.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Set Input
                VStack(spacing: 16) {
                    // Reps
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Reps")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Stepper(value: $reps, in: 1...100) {
                            Text("\(reps) reps")
                                .font(.title2)
                                .fontWeight(.medium)
                        }
                    }
                    
                    // Weight
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Weight (lbs)")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        TextField("0", value: $weight, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.decimalPad)
                            .font(.title2)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Notes
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes (Optional)")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        TextField("Add notes about this set", text: $notes)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                }
                
                Spacer()
                
                // Add Set Button
                Button("Add Set") {
                    let newSet = ExerciseSet(
                        setNumber: 1, // This will be updated by the workout view model
                        reps: reps,
                        weight: weight,
                        restTime: 60,
                        notes: notes,
                        isCompleted: true
                    )
                    onAddSet(newSet)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .frame(maxWidth: .infinity)
            }
            .padding()
            .navigationTitle("Add Set")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ActiveWorkoutView()
        .environmentObject(WorkoutViewModel())
}
