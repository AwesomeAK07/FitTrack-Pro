//
//  RestTimerView.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI

struct RestTimerView: View {
    @State private var timeRemaining: TimeInterval
    @State private var isRunning = false
    @State private var timer: Timer?
    @State private var selectedDuration: TimeInterval
    @Environment(\.dismiss) private var dismiss
    
    let onTimerComplete: () -> Void
    
    init(timeRemaining: TimeInterval = 60, onTimerComplete: @escaping () -> Void) {
        self._timeRemaining = State(initialValue: timeRemaining)
        self._selectedDuration = State(initialValue: timeRemaining)
        self.onTimerComplete = onTimerComplete
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Timer Display
                timerDisplayView
                
                // Progress Ring
                progressRingView
                
                // Duration Selector
                durationSelectorView
                
                // Control Buttons
                controlButtonsView
                
                Spacer()
            }
            .padding()
            .navigationTitle("Rest Timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    // MARK: - Timer Display View
    private var timerDisplayView: some View {
        VStack(spacing: 8) {
            Text("Rest Time")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(formatTime(timeRemaining))
                .font(.system(size: 60, weight: .bold, design: .monospaced))
                .foregroundColor(isRunning ? .blue : .primary)
        }
    }
    
    // MARK: - Progress Ring View
    private var progressRingView: some View {
        ZStack {
            Circle()
                .stroke(Color(.systemGray5), lineWidth: 8)
                .frame(width: 200, height: 200)
            
            Circle()
                .trim(from: 0, to: 1 - (timeRemaining / selectedDuration))
                .stroke(
                    isRunning ? Color.blue : Color.gray,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .frame(width: 200, height: 200)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: timeRemaining)
            
            VStack {
                Text("Progress")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("\(Int((1 - (timeRemaining / selectedDuration)) * 100))%")
                    .font(.title2)
                    .fontWeight(.bold)
            }
        }
    }
    
    // MARK: - Duration Selector View
    private var durationSelectorView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Rest Duration")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 12) {
                ForEach([30, 60, 90, 120, 180], id: \.self) { duration in
                    Button(action: { selectDuration(TimeInterval(duration)) }) {
                        Text("\(duration)s")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(selectedDuration == TimeInterval(duration) ? .white : .blue)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(selectedDuration == TimeInterval(duration) ? Color.blue : Color.blue.opacity(0.1))
                            .cornerRadius(20)
                    }
                    .disabled(isRunning)
                }
            }
        }
    }
    
    // MARK: - Control Buttons View
    private var controlButtonsView: some View {
        HStack(spacing: 20) {
            // Reset Button
            Button(action: resetTimer) {
                Image(systemName: "arrow.clockwise")
                    .font(.title2)
                    .foregroundColor(.blue)
                    .frame(width: 50, height: 50)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())
            }
            .disabled(isRunning)
            
            // Play/Pause Button
            Button(action: toggleTimer) {
                Image(systemName: isRunning ? "pause.fill" : "play.fill")
                    .font(.title)
                    .foregroundColor(.white)
                    .frame(width: 70, height: 70)
                    .background(isRunning ? Color.orange : Color.blue)
                    .clipShape(Circle())
            }
            
            // Skip Button
            Button(action: skipTimer) {
                Image(systemName: "forward.fill")
                    .font(.title2)
                    .foregroundColor(.blue)
                    .frame(width: 50, height: 50)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())
            }
        }
    }
    
    // MARK: - Helper Functions
    private func selectDuration(_ duration: TimeInterval) {
        selectedDuration = duration
        timeRemaining = duration
    }
    
    private func toggleTimer() {
        if isRunning {
            stopTimer()
        } else {
            startTimer()
        }
    }
    
    private func startTimer() {
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                timerComplete()
            }
        }
    }
    
    private func stopTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    private func resetTimer() {
        stopTimer()
        timeRemaining = selectedDuration
    }
    
    private func skipTimer() {
        timerComplete()
    }
    
    private func timerComplete() {
        stopTimer()
        timeRemaining = 0
        onTimerComplete()
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Rest Timer Button (for use in other views)
struct RestTimerButton: View {
    @State private var showingRestTimer = false
    let restDuration: TimeInterval
    let onTimerComplete: () -> Void
    
    var body: some View {
        Button(action: { showingRestTimer = true }) {
            HStack {
                Image(systemName: "timer")
                Text("Rest Timer")
            }
            .font(.subheadline)
            .foregroundColor(.blue)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(16)
        }
        .sheet(isPresented: $showingRestTimer) {
            RestTimerView(
                timeRemaining: restDuration,
                onTimerComplete: {
                    onTimerComplete()
                    showingRestTimer = false
                }
            )
        }
    }
}

#Preview {
    RestTimerView(
        timeRemaining: 60,
        onTimerComplete: {}
    )
}

