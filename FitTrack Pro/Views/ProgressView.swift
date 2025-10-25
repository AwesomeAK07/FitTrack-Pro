//
//  ProgressView.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI

struct FitnessProgressView: View {
    @EnvironmentObject var workoutViewModel: WorkoutViewModel
    @State private var selectedTimeframe: TimeFrame = .week
    
    private var progressViewModel: ProgressViewModel {
        ProgressViewModel(workoutViewModel: workoutViewModel)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Timeframe Selector
                    timeframeSelector
                    
                    // Overview Stats
                    overviewStatsView
                    
                    // Progress Charts
                    progressChartsView
                    
                    // Personal Records
                    personalRecordsView
                }
                .padding()
            }
            .navigationTitle("Progress")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Timeframe Selector
    private var timeframeSelector: some View {
        Picker("Timeframe", selection: $selectedTimeframe) {
            Text("Week").tag(TimeFrame.week)
            Text("Month").tag(TimeFrame.month)
            Text("Year").tag(TimeFrame.year)
        }
        .pickerStyle(SegmentedPickerStyle())
    }
    
    // MARK: - Overview Stats View
    private var overviewStatsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Overview")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let stats = progressViewModel.workoutStats {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                    ProgressStatCard(
                        title: "Total Workouts",
                        value: "\(stats.totalWorkouts)",
                        icon: "dumbbell.fill",
                        color: .blue
                    )
                    
                    ProgressStatCard(
                        title: "Calories Burned",
                        value: String(format: "%.0f", stats.totalCaloriesBurned),
                        icon: "flame.fill",
                        color: .orange
                    )
                    
                    ProgressStatCard(
                        title: "Total Volume",
                        value: String(format: "%.0f lbs", stats.totalVolume),
                        icon: "chart.bar.fill",
                        color: .green
                    )
                    
                    ProgressStatCard(
                        title: "Current Streak",
                        value: "\(stats.currentStreak) days",
                        icon: "flame.fill",
                        color: .red
                    )
                }
            }
        }
    }
    
    // MARK: - Progress Charts View
    private var progressChartsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Progress Trends")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 16) {
                // Calories Chart
                ProgressChartView(
                    title: "Calories Burned",
                    data: getChartData(for: .calories),
                    color: .orange,
                    icon: "flame.fill"
                )
                
                // Volume Chart
                ProgressChartView(
                    title: "Volume Lifted",
                    data: getChartData(for: .volume),
                    color: .green,
                    icon: "chart.bar.fill"
                )
                
                // Duration Chart
                ProgressChartView(
                    title: "Workout Duration",
                    data: getChartData(for: .duration),
                    color: .blue,
                    icon: "clock.fill"
                )
            }
        }
    }
    
    // MARK: - Personal Records View
    private var personalRecordsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Personal Records")
                .font(.headline)
                .fontWeight(.semibold)
            
            if progressViewModel.personalRecords.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "trophy")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    
                    Text("No personal records yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("Complete some workouts to start tracking your personal records")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(progressViewModel.personalRecords.prefix(5)) { record in
                        PersonalRecordRowView(record: record)
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Functions
    private func getChartData(for metric: ProgressMetric) -> [Double] {
        switch (metric, selectedTimeframe) {
        case (.calories, .week):
            return progressViewModel.weeklyProgress.map { $0.totalCalories }
        case (.calories, .month):
            return progressViewModel.monthlyProgress.map { $0.totalCalories }
        case (.volume, .week):
            return progressViewModel.weeklyProgress.map { $0.totalVolume }
        case (.volume, .month):
            return progressViewModel.monthlyProgress.map { $0.totalVolume }
        case (.duration, .week):
            return progressViewModel.weeklyProgress.map { $0.totalDuration / 3600 } // Convert to hours
        case (.duration, .month):
            return progressViewModel.monthlyProgress.map { $0.totalDuration / 3600 } // Convert to hours
        default:
            return []
        }
    }
}

// MARK: - Progress Stat Card
struct ProgressStatCard: View {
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

// MARK: - Progress Chart View
struct ProgressChartView: View {
    let title: String
    let data: [Double]
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.subheadline)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
            }
            
            if data.isEmpty {
                VStack(spacing: 8) {
                    Text("No data available")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(height: 100)
                .frame(maxWidth: .infinity)
                .background(Color(.systemGray6))
                .cornerRadius(8)
            } else {
                SimpleLineChart(data: data, color: color)
                    .frame(height: 100)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Simple Line Chart
struct SimpleLineChart: View {
    let data: [Double]
    let color: Color
    
    var body: some View {
        GeometryReader { geometry in
            let maxValue = data.max() ?? 1
            let minValue = data.min() ?? 0
            let range = maxValue - minValue
            
            Path { path in
                guard !data.isEmpty else { return }
                
                let stepX = geometry.size.width / CGFloat(max(data.count - 1, 1))
                
                for (index, value) in data.enumerated() {
                    let x = CGFloat(index) * stepX
                    let normalizedValue = range > 0 ? (value - minValue) / range : 0.5
                    let y = geometry.size.height * (1 - normalizedValue)
                    
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(color, lineWidth: 2)
            
            // Data points
            ForEach(Array(data.enumerated()), id: \.offset) { index, value in
                let stepX = geometry.size.width / CGFloat(max(data.count - 1, 1))
                let x = CGFloat(index) * stepX
                let normalizedValue = range > 0 ? (value - minValue) / range : 0.5
                let y = geometry.size.height * (1 - normalizedValue)
                
                Circle()
                    .fill(color)
                    .frame(width: 6, height: 6)
                    .position(x: x, y: y)
            }
        }
    }
}

// MARK: - Personal Record Row View
struct PersonalRecordRowView: View {
    let record: PersonalRecord
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(record.exerciseName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(record.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "%.0f lbs", record.maxWeight))
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("\(record.maxReps) reps")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Enums
enum TimeFrame {
    case week
    case month
    case year
}

#Preview {
    FitnessProgressView()
        .environmentObject(WorkoutViewModel())
}
