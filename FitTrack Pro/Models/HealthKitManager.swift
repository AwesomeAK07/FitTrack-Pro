//
//  HealthKitManager.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import Foundation
import HealthKit
import Combine

// MARK: - HealthKit Manager
class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()
    
    private let healthStore = HKHealthStore()
    @Published var isAuthorized = false
    @Published var authorizationStatus: HKAuthorizationStatus = .notDetermined
    
    private init() {
        checkHealthKitAvailability()
    }
    
    // MARK: - HealthKit Availability Check
    private func checkHealthKitAvailability() {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit is not available on this device")
            return
        }
    }
    
    // MARK: - Request Authorization
    func requestAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit is not available on this device")
            return
        }
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.workoutType(),
            HKObjectType.quantityType(forIdentifier: .bodyMass)!,
            HKObjectType.quantityType(forIdentifier: .height)!
        ]
        
        let typesToWrite: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!
        ]
        
        healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead) { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    self?.isAuthorized = true
                    self?.checkAuthorizationStatus()
                } else {
                    print("HealthKit authorization failed: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }
    }
    
    // MARK: - Check Authorization Status
    func checkAuthorizationStatus() {
        let workoutType = HKObjectType.workoutType()
        let energyType = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!
        
        let workoutStatus = healthStore.authorizationStatus(for: workoutType)
        let energyStatus = healthStore.authorizationStatus(for: energyType)
        
        DispatchQueue.main.async {
            self.authorizationStatus = workoutStatus
            self.isAuthorized = workoutStatus == .sharingAuthorized && energyStatus == .sharingAuthorized
        }
    }
    
    // MARK: - Save Workout to HealthKit
    func saveWorkout(_ workout: Workout) {
        guard isAuthorized else {
            print("HealthKit not authorized")
            return
        }
        
        let workoutType = HKWorkoutActivityType.traditionalStrengthTraining
        let startDate = workout.date
        let endDate = startDate.addingTimeInterval(workout.duration)
        
        let hkWorkout = HKWorkout(
            activityType: workoutType,
            start: startDate,
            end: endDate,
            duration: workout.duration,
            totalEnergyBurned: HKQuantity(unit: .kilocalorie(), doubleValue: workout.totalCaloriesBurned),
            totalDistance: nil,
            metadata: [
                "app": "FitTrack Pro",
                "workout_id": workout.id.uuidString
            ]
        )
        
        healthStore.save(hkWorkout) { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    print("Workout saved to HealthKit successfully")
                    // Save energy burned data
                    self?.saveEnergyBurned(workout.totalCaloriesBurned, startDate: startDate, endDate: endDate)
                } else {
                    print("Failed to save workout to HealthKit: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }
    }
    
    // MARK: - Save Energy Burned
    private func saveEnergyBurned(_ calories: Double, startDate: Date, endDate: Date) {
        let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
        let energyQuantity = HKQuantity(unit: .kilocalorie(), doubleValue: calories)
        
        let energySample = HKQuantitySample(
            type: energyType,
            quantity: energyQuantity,
            start: startDate,
            end: endDate
        )
        
        healthStore.save(energySample) { success, error in
            if success {
                print("Energy burned data saved to HealthKit")
            } else {
                print("Failed to save energy burned data: \(error?.localizedDescription ?? "Unknown error")")
            }
        }
    }
    
    // MARK: - Read Recent Workouts
    func readRecentWorkouts(completion: @escaping ([HKWorkout]) -> Void) {
        guard isAuthorized else {
            completion([])
            return
        }
        
        let workoutType = HKObjectType.workoutType()
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.date(byAdding: .day, value: -30, to: Date()), end: Date(), options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        let query = HKSampleQuery(
            sampleType: workoutType,
            predicate: predicate,
            limit: 50,
            sortDescriptors: [sortDescriptor]
        ) { _, samples, error in
            DispatchQueue.main.async {
                if let workouts = samples as? [HKWorkout] {
                    completion(workouts)
                } else {
                    print("Failed to read workouts: \(error?.localizedDescription ?? "Unknown error")")
                    completion([])
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - Read Heart Rate Data
    func readHeartRateData(startDate: Date, endDate: Date, completion: @escaping ([HKQuantitySample]) -> Void) {
        guard isAuthorized else {
            completion([])
            return
        }
        
        let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)
        
        let query = HKSampleQuery(
            sampleType: heartRateType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: [sortDescriptor]
        ) { _, samples, error in
            DispatchQueue.main.async {
                if let heartRateSamples = samples as? [HKQuantitySample] {
                    completion(heartRateSamples)
                } else {
                    print("Failed to read heart rate data: \(error?.localizedDescription ?? "Unknown error")")
                    completion([])
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - Calculate Calories Burned
    func calculateCaloriesBurned(for workout: Workout, userWeight: Double = 70.0) -> Double {
        // Basic MET calculation for strength training
        let metValue = 3.5 // MET value for strength training
        let durationInHours = workout.duration / 3600.0
        let caloriesPerMinute = (metValue * userWeight * 3.5) / 200.0
        return caloriesPerMinute * durationInHours * 60.0
    }
}
