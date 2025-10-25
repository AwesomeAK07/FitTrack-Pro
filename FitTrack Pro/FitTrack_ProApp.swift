//
//  FitTrack_ProApp.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI

@main
struct FitTrack_ProApp: App {
    @StateObject private var workoutViewModel = WorkoutViewModel()
    @StateObject private var exerciseViewModel = ExerciseViewModel()
    @StateObject private var healthKitManager = HealthKitManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(workoutViewModel)
                .environmentObject(exerciseViewModel)
                .environmentObject(healthKitManager)
                .onAppear {
                    healthKitManager.requestAuthorization()
                }
        }
    }
}
