//
//  ContentView.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var workoutViewModel: WorkoutViewModel
    @EnvironmentObject var healthKitManager: HealthKitManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .tag(0)
            
            WorkoutListView()
                .tabItem {
                    Image(systemName: "dumbbell.fill")
                    Text("Workouts")
                }
                .tag(1)
            
            ExerciseLibraryView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Exercises")
                }
                .tag(2)
            
            FitnessProgressView()
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Progress")
                }
                .tag(3)
        }
        .accentColor(.blue)
        .onAppear {
            if !healthKitManager.isAuthorized {
                healthKitManager.requestAuthorization()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(WorkoutViewModel())
        .environmentObject(ExerciseViewModel())
        .environmentObject(HealthKitManager.shared)
}
