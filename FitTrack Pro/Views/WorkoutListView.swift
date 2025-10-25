//
//  WorkoutListView.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI

struct WorkoutListView: View {
    @EnvironmentObject var workoutViewModel: WorkoutViewModel
    @State private var showingNewWorkout = false
    @State private var selectedWorkout: Workout?
    @State private var showingWorkoutDetail = false
    
    var body: some View {
        NavigationView {
            VStack {
                if workoutViewModel.workouts.isEmpty {
                    emptyStateView
                } else {
                    workoutListView
                }
            }
            .navigationTitle("Workouts")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingNewWorkout = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewWorkout) {
                NewWorkoutView()
            }
            .sheet(isPresented: $showingWorkoutDetail) {
                if let workout = selectedWorkout {
                    WorkoutDetailView(workout: workout)
                }
            }
        }
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "dumbbell")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Workouts Yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Start your fitness journey by creating your first workout")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button("Create Workout") {
                showingNewWorkout = true
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            
            Spacer()
        }
        .padding()
    }
    
    // MARK: - Workout List View
    private var workoutListView: some View {
        List {
            ForEach(workoutViewModel.workouts.sorted { $0.date > $1.date }) { workout in
                WorkoutListRowView(workout: workout)
                    .onTapGesture {
                        selectedWorkout = workout
                        showingWorkoutDetail = true
                    }
            }
            .onDelete(perform: deleteWorkouts)
        }
        .listStyle(PlainListStyle())
    }
    
    // MARK: - Helper Functions
    private func deleteWorkouts(offsets: IndexSet) {
        let sortedWorkouts = workoutViewModel.workouts.sorted { $0.date > $1.date }
        for index in offsets {
            if let workoutIndex = workoutViewModel.workouts.firstIndex(where: { $0.id == sortedWorkouts[index].id }) {
                workoutViewModel.workouts.remove(at: workoutIndex)
            }
        }
    }
}

// MARK: - Workout List Row View
struct WorkoutListRowView: View {
    let workout: Workout
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(workout.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(workout.date, style: .date)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                            .font(.caption)
                        Text(String(format: "%.0f", workout.totalCaloriesBurned))
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.blue)
                            .font(.caption)
                        Text(formatDuration(workout.duration))
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Exercises")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(workout.exercises.count)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 2) {
                    Text("Sets")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(workout.totalSets)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Volume")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(String(format: "%.0f lbs", workout.totalVolume))
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
            }
            
            if workout.isCompleted {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.caption)
                    Text("Completed")
                        .font(.caption)
                        .foregroundColor(.green)
                        .fontWeight(.medium)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
        if hours > 0 {
            return String(format: "%dh %dm", hours, minutes)
        } else {
            return String(format: "%dm", minutes)
        }
    }
}

#Preview {
    WorkoutListView()
        .environmentObject(WorkoutViewModel())
}
