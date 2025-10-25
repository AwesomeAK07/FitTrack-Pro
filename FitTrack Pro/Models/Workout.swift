//
//  Workout.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import Foundation
import HealthKit

// MARK: - Workout Model
struct Workout: Identifiable, Codable {
    let id = UUID()
    var name: String
    var date: Date
    var duration: TimeInterval
    var exercises: [WorkoutExercise]
    var totalCaloriesBurned: Double
    var notes: String
    var isCompleted: Bool
    
    init(name: String, date: Date = Date(), duration: TimeInterval = 0, exercises: [WorkoutExercise] = [], totalCaloriesBurned: Double = 0, notes: String = "", isCompleted: Bool = false) {
        self.name = name
        self.date = date
        self.duration = duration
        self.exercises = exercises
        self.totalCaloriesBurned = totalCaloriesBurned
        self.notes = notes
        self.isCompleted = isCompleted
    }
    
    var totalVolume: Double {
        exercises.reduce(0) { total, exercise in
            total + exercise.totalVolume
        }
    }
    
    var totalSets: Int {
        exercises.reduce(0) { total, exercise in
            total + exercise.sets.count
        }
    }
}

// MARK: - Workout Exercise Model
struct WorkoutExercise: Identifiable, Codable {
    let id = UUID()
    var exercise: Exercise
    var sets: [ExerciseSet]
    var restTime: TimeInterval
    var notes: String
    
    init(exercise: Exercise, sets: [ExerciseSet] = [], restTime: TimeInterval = 60, notes: String = "") {
        self.exercise = exercise
        self.sets = sets
        self.restTime = restTime
        self.notes = notes
    }
    
    var totalVolume: Double {
        sets.reduce(0) { total, set in
            total + (set.weight * Double(set.reps))
        }
    }
    
    var maxWeight: Double {
        sets.map { $0.weight }.max() ?? 0
    }
    
    var totalReps: Int {
        sets.reduce(0) { total, set in
            total + set.reps
        }
    }
}

// MARK: - Exercise Set Model
struct ExerciseSet: Identifiable, Codable {
    let id = UUID()
    var setNumber: Int
    var reps: Int
    var weight: Double
    var restTime: TimeInterval?
    var notes: String
    var isCompleted: Bool
    
    init(setNumber: Int, reps: Int, weight: Double, restTime: TimeInterval? = nil, notes: String = "", isCompleted: Bool = false) {
        self.setNumber = setNumber
        self.reps = reps
        self.weight = weight
        self.restTime = restTime
        self.notes = notes
        self.isCompleted = isCompleted
    }
}

// MARK: - Workout Template Model
struct WorkoutTemplate: Identifiable, Codable {
    let id = UUID()
    var name: String
    var description: String
    var exercises: [Exercise]
    var estimatedDuration: TimeInterval
    var difficulty: Difficulty
    var isCustom: Bool
    
    init(name: String, description: String, exercises: [Exercise], estimatedDuration: TimeInterval, difficulty: Difficulty, isCustom: Bool = false) {
        self.name = name
        self.description = description
        self.exercises = exercises
        self.estimatedDuration = estimatedDuration
        self.difficulty = difficulty
        self.isCustom = isCustom
    }
}

// MARK: - Workout Statistics
struct WorkoutStats {
    let totalWorkouts: Int
    let totalCaloriesBurned: Double
    let totalDuration: TimeInterval
    let averageWorkoutDuration: TimeInterval
    let totalVolume: Double
    let favoriteExercise: Exercise?
    let mostActiveDay: String
    let currentStreak: Int
    let longestStreak: Int
    
    init(workouts: [Workout]) {
        self.totalWorkouts = workouts.count
        self.totalCaloriesBurned = workouts.reduce(0) { $0 + $1.totalCaloriesBurned }
        self.totalDuration = workouts.reduce(0) { $0 + $1.duration }
        self.averageWorkoutDuration = totalWorkouts > 0 ? totalDuration / Double(totalWorkouts) : 0
        self.totalVolume = workouts.reduce(0) { $0 + $1.totalVolume }
        
        // Find favorite exercise (most frequently used)
        let exerciseCounts = Dictionary(grouping: workouts.flatMap { $0.exercises }, by: { $0.exercise.name })
            .mapValues { $0.count }
        let favoriteExerciseName = exerciseCounts.max(by: { $0.value < $1.value })?.key
        self.favoriteExercise = favoriteExerciseName != nil ? 
            ExerciseLibrary.shared.exercises.first { $0.name == favoriteExerciseName } : nil
        
        // Find most active day
        let dayCounts = Dictionary(grouping: workouts, by: { Calendar.current.component(.weekday, from: $0.date) })
            .mapValues { $0.count }
        let mostActiveDayNumber = dayCounts.max(by: { $0.value < $1.value })?.key ?? 1
        let dayNames = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
        self.mostActiveDay = dayNames[mostActiveDayNumber - 1]
        
        // Calculate streaks
        let sortedWorkouts = workouts.sorted { $0.date < $1.date }
        var currentStreak = 0
        var longestStreak = 0
        var tempStreak = 0
        
        for i in 0..<sortedWorkouts.count {
            if i == 0 || Calendar.current.isDate(sortedWorkouts[i].date, inSameDayAs: sortedWorkouts[i-1].date.addingTimeInterval(86400)) {
                tempStreak += 1
                longestStreak = max(longestStreak, tempStreak)
            } else {
                tempStreak = 1
            }
        }
        
        self.currentStreak = tempStreak
        self.longestStreak = longestStreak
    }
}
