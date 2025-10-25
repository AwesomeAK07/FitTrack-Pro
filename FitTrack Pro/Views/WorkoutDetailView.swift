//
//  WorkoutDetailView.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI

struct WorkoutDetailView: View {
    let workout: Workout
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Workout Header
                    workoutHeaderView
                    
                    // Workout Stats
                    workoutStatsView
                    
                    // Exercises List
                    exercisesListView
                }
                .padding()
            }
            .navigationTitle("Workout Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Workout Header View
    private var workoutHeaderView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(workout.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(workout.date, style: .date)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if workout.isCompleted {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Completed")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.green)
                        }
                    } else {
                        HStack {
                            Image(systemName: "clock.fill")
                                .foregroundColor(.orange)
                            Text("In Progress")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.orange)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Workout Stats View
    private var workoutStatsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Workout Summary")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                StatCard(
                    title: "Duration",
                    value: formatDuration(workout.duration),
                    icon: "clock.fill",
                    color: .blue
                )
                
                StatCard(
                    title: "Calories",
                    value: String(format: "%.0f", workout.totalCaloriesBurned),
                    icon: "flame.fill",
                    color: .orange
                )
                
                StatCard(
                    title: "Exercises",
                    value: "\(workout.exercises.count)",
                    icon: "dumbbell.fill",
                    color: .green
                )
                
                StatCard(
                    title: "Total Volume",
                    value: String(format: "%.0f lbs", workout.totalVolume),
                    icon: "chart.bar.fill",
                    color: .purple
                )
            }
        }
    }
    
    // MARK: - Exercises List View
    private var exercisesListView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Exercises (\(workout.exercises.count))")
                .font(.headline)
                .fontWeight(.semibold)
            
            if workout.exercises.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "dumbbell")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    
                    Text("No exercises in this workout")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(Color(.systemGray6))
                .cornerRadius(8)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(workout.exercises) { workoutExercise in
                        ExerciseDetailCard(workoutExercise: workoutExercise)
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Functions
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%dh %dm", hours, minutes)
        } else {
            return String(format: "%dm %ds", minutes, seconds)
        }
    }
}

// MARK: - Exercise Detail Card
struct ExerciseDetailCard: View {
    let workoutExercise: WorkoutExercise
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Exercise Header
            HStack {
                ZStack {
                    Circle()
                        .fill(workoutExercise.exercise.category.color.opacity(0.2))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: workoutExercise.exercise.category.icon)
                        .foregroundColor(workoutExercise.exercise.category.color)
                        .font(.title3)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(workoutExercise.exercise.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(workoutExercise.exercise.category.rawValue)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(workoutExercise.sets.count) sets")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text(String(format: "%.0f lbs", workoutExercise.totalVolume))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Sets List
            if workoutExercise.sets.isEmpty {
                Text("No sets recorded")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                VStack(spacing: 8) {
                    ForEach(workoutExercise.sets.sorted(by: { $0.setNumber < $1.setNumber })) { set in
                        SetRowView(set: set)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Set Row View
struct SetRowView: View {
    let set: ExerciseSet
    
    var body: some View {
        HStack {
            Text("Set \(set.setNumber)")
                .font(.subheadline)
                .fontWeight(.medium)
                .frame(width: 50, alignment: .leading)
            
            Spacer()
            
            Text("\(set.reps) reps")
                .font(.subheadline)
                .frame(width: 60, alignment: .center)
            
            Spacer()
            
            Text(String(format: "%.0f lbs", set.weight))
                .font(.subheadline)
                .fontWeight(.medium)
                .frame(width: 60, alignment: .trailing)
            
            if set.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.caption)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(.systemBackground))
        .cornerRadius(6)
    }
}

#Preview {
    let sampleWorkout = Workout(
        name: "Upper Body Workout",
        date: Date(),
        duration: 3600,
        exercises: [
            WorkoutExercise(
                exercise: Exercise(
                    name: "Push-ups",
                    category: .chest,
                    description: "A classic bodyweight exercise",
                    instructions: [],
                    equipment: .bodyweight,
                    difficulty: .beginner,
                    muscleGroups: [.chest]
                ),
                sets: [
                    ExerciseSet(setNumber: 1, reps: 10, weight: 0, isCompleted: true),
                    ExerciseSet(setNumber: 2, reps: 8, weight: 0, isCompleted: true)
                ]
            )
        ],
        totalCaloriesBurned: 250,
        notes: "",
        isCompleted: true
    )
    
    WorkoutDetailView(workout: sampleWorkout)
}
