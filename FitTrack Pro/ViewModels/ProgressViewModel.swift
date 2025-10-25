//
//  ProgressViewModel.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import Foundation
import Combine

// MARK: - Progress ViewModel
class ProgressViewModel: ObservableObject {
    @Published var workoutStats: WorkoutStats?
    @Published var weeklyProgress: [WeeklyProgress] = []
    @Published var monthlyProgress: [MonthlyProgress] = []
    @Published var personalRecords: [PersonalRecord] = []
    @Published var isLoading = false
    
    private let workoutViewModel: WorkoutViewModel
    private var cancellables = Set<AnyCancellable>()
    
    init(workoutViewModel: WorkoutViewModel) {
        self.workoutViewModel = workoutViewModel
        setupBindings()
        loadProgressData()
    }
    
    // MARK: - Setup
    private func setupBindings() {
        workoutViewModel.$workouts
            .sink { [weak self] workouts in
                self?.updateProgressData(workouts: workouts)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    private func loadProgressData() {
        isLoading = true
        updateProgressData(workouts: workoutViewModel.workouts)
        isLoading = false
    }
    
    func updateProgressData(workouts: [Workout]) {
        workoutStats = WorkoutStats(workouts: workouts)
        weeklyProgress = calculateWeeklyProgress(workouts: workouts)
        monthlyProgress = calculateMonthlyProgress(workouts: workouts)
        personalRecords = calculatePersonalRecords(workouts: workouts)
    }
    
    // MARK: - Weekly Progress Calculation
    private func calculateWeeklyProgress(workouts: [Workout]) -> [WeeklyProgress] {
        let calendar = Calendar.current
        let groupedWorkouts = Dictionary(grouping: workouts) { workout in
            calendar.dateInterval(of: .weekOfYear, for: workout.date)?.start ?? workout.date
        }
        
        return groupedWorkouts.compactMap { weekStart, weekWorkouts in
            let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart) ?? weekStart
            let totalCalories = weekWorkouts.reduce(0) { $0 + $1.totalCaloriesBurned }
            let totalDuration = weekWorkouts.reduce(0) { $0 + $1.duration }
            let totalVolume = weekWorkouts.reduce(0) { $0 + $1.totalVolume }
            let workoutCount = weekWorkouts.count
            
            return WeeklyProgress(
                weekStart: weekStart,
                weekEnd: weekEnd,
                totalCalories: totalCalories,
                totalDuration: totalDuration,
                totalVolume: totalVolume,
                workoutCount: workoutCount
            )
        }.sorted { $0.weekStart > $1.weekStart }
    }
    
    // MARK: - Monthly Progress Calculation
    private func calculateMonthlyProgress(workouts: [Workout]) -> [MonthlyProgress] {
        let calendar = Calendar.current
        let groupedWorkouts = Dictionary(grouping: workouts) { workout in
            let components = calendar.dateComponents([.year, .month], from: workout.date)
            return calendar.date(from: components) ?? workout.date
        }
        
        return groupedWorkouts.compactMap { monthStart, monthWorkouts in
            let totalCalories = monthWorkouts.reduce(0) { $0 + $1.totalCaloriesBurned }
            let totalDuration = monthWorkouts.reduce(0) { $0 + $1.duration }
            let totalVolume = monthWorkouts.reduce(0) { $0 + $1.totalVolume }
            let workoutCount = monthWorkouts.count
            
            return MonthlyProgress(
                monthStart: monthStart,
                totalCalories: totalCalories,
                totalDuration: totalDuration,
                totalVolume: totalVolume,
                workoutCount: workoutCount
            )
        }.sorted { $0.monthStart > $1.monthStart }
    }
    
    // MARK: - Personal Records Calculation
    private func calculatePersonalRecords(workouts: [Workout]) -> [PersonalRecord] {
        var records: [String: PersonalRecord] = [:]
        
        for workout in workouts {
            for workoutExercise in workout.exercises {
                let exerciseName = workoutExercise.exercise.name
                let maxWeight = workoutExercise.maxWeight
                let totalVolume = workoutExercise.totalVolume
                let maxReps = workoutExercise.sets.map { $0.reps }.max() ?? 0
                
                if let existingRecord = records[exerciseName] {
                    if maxWeight > existingRecord.maxWeight {
                        records[exerciseName] = PersonalRecord(
                            exerciseName: exerciseName,
                            maxWeight: maxWeight,
                            maxReps: max(existingRecord.maxReps, maxReps),
                            maxVolume: max(existingRecord.maxVolume, totalVolume),
                            date: workout.date
                        )
                    } else if maxReps > existingRecord.maxReps {
                        records[exerciseName] = PersonalRecord(
                            exerciseName: exerciseName,
                            maxWeight: max(existingRecord.maxWeight, maxWeight),
                            maxReps: maxReps,
                            maxVolume: max(existingRecord.maxVolume, totalVolume),
                            date: workout.date
                        )
                    }
                } else {
                    records[exerciseName] = PersonalRecord(
                        exerciseName: exerciseName,
                        maxWeight: maxWeight,
                        maxReps: maxReps,
                        maxVolume: totalVolume,
                        date: workout.date
                    )
                }
            }
        }
        
        return Array(records.values).sorted { $0.maxWeight > $1.maxWeight }
    }
    
    // MARK: - Progress Analysis
    func getProgressTrend(for metric: ProgressMetric, period: ProgressPeriod) -> ProgressTrend {
        let data: [Double]
        
        switch (metric, period) {
        case (.calories, .weekly):
            data = weeklyProgress.map { $0.totalCalories }
        case (.calories, .monthly):
            data = monthlyProgress.map { $0.totalCalories }
        case (.volume, .weekly):
            data = weeklyProgress.map { $0.totalVolume }
        case (.volume, .monthly):
            data = monthlyProgress.map { $0.totalVolume }
        case (.duration, .weekly):
            data = weeklyProgress.map { $0.totalDuration / 3600 } // Convert to hours
        case (.duration, .monthly):
            data = monthlyProgress.map { $0.totalDuration / 3600 } // Convert to hours
        }
        
        guard data.count >= 2 else {
            return .stable
        }
        
        let recent = Array(data.prefix(3))
        let older = Array(data.suffix(3))
        
        let recentAverage = recent.reduce(0, +) / Double(recent.count)
        let olderAverage = older.reduce(0, +) / Double(older.count)
        
        let change = (recentAverage - olderAverage) / olderAverage
        
        if change > 0.1 {
            return .improving
        } else if change < -0.1 {
            return .declining
        } else {
            return .stable
        }
    }
}

// MARK: - Progress Models
struct WeeklyProgress: Identifiable {
    let id = UUID()
    let weekStart: Date
    let weekEnd: Date
    let totalCalories: Double
    let totalDuration: TimeInterval
    let totalVolume: Double
    let workoutCount: Int
}

struct MonthlyProgress: Identifiable {
    let id = UUID()
    let monthStart: Date
    let totalCalories: Double
    let totalDuration: TimeInterval
    let totalVolume: Double
    let workoutCount: Int
}

struct PersonalRecord: Identifiable {
    let id = UUID()
    let exerciseName: String
    let maxWeight: Double
    let maxReps: Int
    let maxVolume: Double
    let date: Date
}

// MARK: - Progress Enums
enum ProgressMetric {
    case calories
    case volume
    case duration
}

enum ProgressPeriod {
    case weekly
    case monthly
}

enum ProgressTrend {
    case improving
    case declining
    case stable
}

