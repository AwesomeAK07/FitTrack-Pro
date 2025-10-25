//
//  WorkoutViewModel.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import Foundation
import Combine
import HealthKit

// MARK: - Workout ViewModel
class WorkoutViewModel: ObservableObject {
    @Published var workouts: [Workout] = []
    @Published var currentWorkout: Workout?
    @Published var isWorkoutActive = false
    @Published var workoutStartTime: Date?
    @Published var totalCaloriesBurned: Double = 0
    @Published var workoutDuration: TimeInterval = 0
    
    private let healthKitManager = HealthKitManager.shared
    private var cancellables = Set<AnyCancellable>()
    private var workoutTimer: Timer?
    
    init() {
        loadWorkouts()
        setupHealthKitObserver()
    }
    
    deinit {
        workoutTimer?.invalidate()
    }
    
    // MARK: - Workout Management
    func startWorkout(name: String) {
        let newWorkout = Workout(name: name, date: Date(), duration: 0, exercises: [], totalCaloriesBurned: 0, notes: "", isCompleted: false)
        currentWorkout = newWorkout
        isWorkoutActive = true
        workoutStartTime = Date()
        startWorkoutTimer()
    }
    
    func endWorkout() {
        guard var workout = currentWorkout else { return }
        
        workout.duration = workoutDuration
        workout.totalCaloriesBurned = totalCaloriesBurned
        workout.isCompleted = true
        
        workouts.append(workout)
        saveWorkouts()
        
        // Save to HealthKit
        healthKitManager.saveWorkout(workout)
        
        // Reset state
        currentWorkout = nil
        isWorkoutActive = false
        workoutStartTime = nil
        totalCaloriesBurned = 0
        workoutDuration = 0
        stopWorkoutTimer()
    }
    
    func addExerciseToWorkout(_ exercise: Exercise) {
        guard var workout = currentWorkout else { return }
        
        let workoutExercise = WorkoutExercise(exercise: exercise, sets: [], restTime: 60, notes: "")
        workout.exercises.append(workoutExercise)
        currentWorkout = workout
    }
    
    func addSetToExercise(exerciseId: UUID, set: ExerciseSet) {
        guard var workout = currentWorkout else { return }
        
        if let exerciseIndex = workout.exercises.firstIndex(where: { $0.id == exerciseId }) {
            workout.exercises[exerciseIndex].sets.append(set)
            currentWorkout = workout
            updateCaloriesBurned()
        }
    }
    
    func removeSetFromExercise(exerciseId: UUID, setId: UUID) {
        guard var workout = currentWorkout else { return }
        
        if let exerciseIndex = workout.exercises.firstIndex(where: { $0.id == exerciseId }) {
            workout.exercises[exerciseIndex].sets.removeAll { $0.id == setId }
            currentWorkout = workout
            updateCaloriesBurned()
        }
    }
    
    func updateExerciseSet(exerciseId: UUID, setId: UUID, newSet: ExerciseSet) {
        guard var workout = currentWorkout else { return }
        
        if let exerciseIndex = workout.exercises.firstIndex(where: { $0.id == exerciseId }),
           let setIndex = workout.exercises[exerciseIndex].sets.firstIndex(where: { $0.id == setId }) {
            workout.exercises[exerciseIndex].sets[setIndex] = newSet
            currentWorkout = workout
            updateCaloriesBurned()
        }
    }
    
    // MARK: - Timer Management
    private func startWorkoutTimer() {
        workoutTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                if let startTime = self?.workoutStartTime {
                    self?.workoutDuration = Date().timeIntervalSince(startTime)
                }
            }
        }
    }
    
    private func stopWorkoutTimer() {
        workoutTimer?.invalidate()
        workoutTimer = nil
    }
    
    // MARK: - Calorie Calculation
    private func updateCaloriesBurned() {
        guard let workout = currentWorkout else { return }
        
        // Calculate calories based on workout intensity and duration
        let baseCaloriesPerMinute = 5.0 // Base calories for strength training
        let intensityMultiplier = calculateIntensityMultiplier(for: workout)
        let durationInMinutes = workoutDuration / 60.0
        
        totalCaloriesBurned = baseCaloriesPerMinute * intensityMultiplier * durationInMinutes
    }
    
    private func calculateIntensityMultiplier(for workout: Workout) -> Double {
        let totalVolume = workout.totalVolume
        let totalSets = workout.totalSets
        let durationInMinutes = workoutDuration / 60.0
        
        // Simple intensity calculation based on volume and sets per minute
        let volumePerMinute = totalVolume / max(durationInMinutes, 1.0)
        let setsPerMinute = Double(totalSets) / max(durationInMinutes, 1.0)
        
        // Normalize and create multiplier (1.0 to 2.5 range)
        let volumeFactor = min(volumePerMinute / 100.0, 1.0) // Normalize volume
        let setsFactor = min(setsPerMinute / 2.0, 1.0) // Normalize sets per minute
        
        return 1.0 + (volumeFactor + setsFactor) * 0.75
    }
    
    // MARK: - Data Persistence
    private func loadWorkouts() {
        if let data = UserDefaults.standard.data(forKey: "saved_workouts"),
           let decodedWorkouts = try? JSONDecoder().decode([Workout].self, from: data) {
            workouts = decodedWorkouts
        }
    }
    
    private func saveWorkouts() {
        if let encoded = try? JSONEncoder().encode(workouts) {
            UserDefaults.standard.set(encoded, forKey: "saved_workouts")
        }
    }
    
    // MARK: - HealthKit Integration
    private func setupHealthKitObserver() {
        healthKitManager.$isAuthorized
            .sink { [weak self] isAuthorized in
                if isAuthorized {
                    self?.syncWithHealthKit()
                }
            }
            .store(in: &cancellables)
    }
    
    private func syncWithHealthKit() {
        healthKitManager.readRecentWorkouts { [weak self] hkWorkouts in
            DispatchQueue.main.async {
                // Process HealthKit workouts if needed
                print("Synced with HealthKit: \(hkWorkouts.count) workouts")
            }
        }
    }
    
    // MARK: - Statistics
    func getWorkoutStats() -> WorkoutStats {
        return WorkoutStats(workouts: workouts)
    }
    
    func getRecentWorkouts(limit: Int = 10) -> [Workout] {
        return Array(workouts.sorted { $0.date > $1.date }.prefix(limit))
    }
    
    func getWorkoutsForDate(_ date: Date) -> [Workout] {
        return workouts.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
    
    func getWorkoutsForWeek(containing date: Date) -> [Workout] {
        let calendar = Calendar.current
        let weekInterval = calendar.dateInterval(of: .weekOfYear, for: date)
        
        return workouts.filter { workout in
            guard let interval = weekInterval else { return false }
            return interval.contains(workout.date)
        }
    }
}
