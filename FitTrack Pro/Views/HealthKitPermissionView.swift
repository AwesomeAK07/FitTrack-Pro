//
//  HealthKitPermissionView.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI
import HealthKit

struct HealthKitPermissionView: View {
    @EnvironmentObject var healthKitManager: HealthKitManager
    @Environment(\.dismiss) private var dismiss
    @State private var isRequestingPermission = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                headerView
                
                // Benefits
                benefitsView
                
                // Permission Status
                permissionStatusView
                
                Spacer()
                
                // Action Buttons
                actionButtonsView
            }
            .padding()
            .navigationTitle("HealthKit Integration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart.fill")
                .font(.system(size: 60))
                .foregroundColor(.red)
            
            VStack(spacing: 8) {
                Text("Connect with Apple Health")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Sync your workouts and health data with Apple Health for a complete fitness tracking experience")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    // MARK: - Benefits View
    private var benefitsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What you'll get:")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                BenefitRowView(
                    icon: "flame.fill",
                    title: "Automatic Calorie Tracking",
                    description: "Your workouts and calories are automatically synced to Apple Health"
                )
                
                BenefitRowView(
                    icon: "heart.fill",
                    title: "Heart Rate Monitoring",
                    description: "Track your heart rate during workouts for better health insights"
                )
                
                BenefitRowView(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Comprehensive Analytics",
                    description: "View your fitness progress across all your health and fitness apps"
                )
                
                BenefitRowView(
                    icon: "shield.fill",
                    title: "Privacy & Security",
                    description: "Your health data stays private and secure on your device"
                )
            }
        }
    }
    
    // MARK: - Permission Status View
    private var permissionStatusView: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: healthKitManager.isAuthorized ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .foregroundColor(healthKitManager.isAuthorized ? .green : .orange)
                    .font(.title2)
                
                Text(healthKitManager.isAuthorized ? "Connected" : "Not Connected")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            Text(healthKitManager.isAuthorized ? 
                 "Your workouts will be automatically synced with Apple Health" : 
                 "Enable HealthKit to start syncing your fitness data")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Action Buttons View
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            if !healthKitManager.isAuthorized {
                Button(action: requestPermission) {
                    HStack {
                        if isRequestingPermission {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "heart.fill")
                        }
                        
                        Text(isRequestingPermission ? "Requesting..." : "Enable HealthKit")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
                }
                .disabled(isRequestingPermission)
            }
            
            Button("Learn More") {
                // Open Apple Health app or show more information
                if let url = URL(string: "https://support.apple.com/en-us/HT203037") {
                    UIApplication.shared.open(url)
                }
            }
            .font(.subheadline)
            .foregroundColor(.blue)
        }
    }
    
    // MARK: - Helper Functions
    private func requestPermission() {
        isRequestingPermission = true
        healthKitManager.requestAuthorization()
        
        // Reset the loading state after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isRequestingPermission = false
        }
    }
}

// MARK: - Benefit Row View
struct BenefitRowView: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .font(.title3)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

#Preview {
    HealthKitPermissionView()
        .environmentObject(HealthKitManager.shared)
}
