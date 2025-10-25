//
//  HomeView.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var workoutViewModel: WorkoutViewModel
    @EnvironmentObject var healthKitManager: HealthKitManager
    @State private var showingNewWorkout = false
    @State private var showingHealthKitPermission = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    headerView
                    
                    // Quick Stats
                    quickStatsView
                    
                    // Active Workout
                    if workoutViewModel.isWorkoutActive {
                        activeWorkoutView
                    }
                    
                    // Recent Workouts
                    recentWorkoutsView
                    
                    // HealthKit Status
                    healthKitStatusView
                }
                .padding()
            }
            .navigationTitle("FitTrack Pro")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingNewWorkout) {
                NewWorkoutView()
            }
            .sheet(isPresented: $showingHealthKitPermission) {
                HealthKitPermissionView()
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Welcome back!")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Ready for your next workout?")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: { showingNewWorkout = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Quick Stats View
    private var quickStatsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Stats")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                StatCard(
                    title: "Total Workouts",
                    value: "\(workoutViewModel.workouts.count)",
                    icon: "dumbbell.fill",
                    color: .blue
                )
                
                StatCard(
                    title: "Calories Burned",
                    value: String(format: "%.0f", workoutViewModel.workouts.reduce(0) { $0 + $1.totalCaloriesBurned }),
                    icon: "flame.fill",
                    color: .orange
                )
                
                StatCard(
                    title: "Total Volume",
                    value: String(format: "%.0f lbs", workoutViewModel.workouts.reduce(0) { $0 + $1.totalVolume }),
                    icon: "chart.bar.fill",
                    color: .green
                )
                
                StatCard(
                    title: "Current Streak",
                    value: "\(workoutViewModel.getWorkoutStats().currentStreak)",
                    icon: "flame.fill",
                    color: .red
                )
            }
        }
    }
    
    // MARK: - Active Workout View
    private var activeWorkoutView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Active Workout")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("End Workout") {
                    workoutViewModel.endWorkout()
                }
                .foregroundColor(.red)
                .fontWeight(.medium)
            }
            
            if let workout = workoutViewModel.currentWorkout {
                VStack(alignment: .leading, spacing: 8) {
                    Text(workout.name)
                        .font(.title3)
                        .fontWeight(.medium)
                    
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Duration")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(formatDuration(workoutViewModel.workoutDuration))
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            Text("Calories")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(String(format: "%.0f", workoutViewModel.totalCaloriesBurned))
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                    }
                    
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Exercises")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(workout.exercises.count)")
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            Text("Sets")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(workout.totalSets)")
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }
        }
    }
    
    // MARK: - Recent Workouts View
    private var recentWorkoutsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Workouts")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink("View All", destination: WorkoutListView())
                    .font(.subheadline)
                    .foregroundColor(.blue)
            }
            
            let recentWorkouts = workoutViewModel.getRecentWorkouts(limit: 3)
            
            if recentWorkouts.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "dumbbell")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    
                    Text("No workouts yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Button("Start Your First Workout") {
                        showingNewWorkout = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(recentWorkouts) { workout in
                        WorkoutRowView(workout: workout)
                    }
                }
            }
        }
    }
    
    // MARK: - HealthKit Status View
    private var healthKitStatusView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: healthKitManager.isAuthorized ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .foregroundColor(healthKitManager.isAuthorized ? .green : .orange)
                
                Text("HealthKit Integration")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if !healthKitManager.isAuthorized {
                    Button("Enable") {
                        showingHealthKitPermission = true
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                }
            }
            
            Text(healthKitManager.isAuthorized ? 
                 "Your workouts are automatically synced with Apple Health" : 
                 "Enable HealthKit to sync your workouts and calories with Apple Health")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Helper Functions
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

// MARK: - Stat Card View
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title3)
                
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Workout Row View
struct WorkoutRowView: View {
    let workout: Workout
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(workout.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(workout.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "%.0f cal", workout.totalCaloriesBurned))
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(formatDuration(workout.duration))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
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
    HomeView()
        .environmentObject(WorkoutViewModel())
        .environmentObject(HealthKitManager.shared)
}
