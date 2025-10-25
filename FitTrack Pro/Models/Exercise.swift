//
//  Exercise.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import Foundation
import SwiftUI

// MARK: - Exercise Model
struct Exercise: Identifiable, Codable, Hashable {
    let id = UUID()
    let name: String
    let category: MuscleGroup
    let description: String
    let instructions: [String]
    let equipment: Equipment
    let difficulty: Difficulty
    let muscleGroups: [MuscleGroup]
    var isFavorite: Bool = false
    
    init(name: String, category: MuscleGroup, description: String, instructions: [String], equipment: Equipment, difficulty: Difficulty, muscleGroups: [MuscleGroup]) {
        self.name = name
        self.category = category
        self.description = description
        self.instructions = instructions
        self.equipment = equipment
        self.difficulty = difficulty
        self.muscleGroups = muscleGroups
    }
}

// MARK: - Muscle Group Enum
enum MuscleGroup: String, CaseIterable, Codable {
    case chest = "Chest"
    case back = "Back"
    case legs = "Legs"
    case arms = "Arms"
    case shoulders = "Shoulders"
    case core = "Core"
    case fullBody = "Full Body"
    
    var icon: String {
        switch self {
        case .chest: return "figure.strengthtraining.traditional"
        case .back: return "figure.strengthtraining.traditional"
        case .legs: return "figure.strengthtraining.traditional"
        case .arms: return "figure.strengthtraining.traditional"
        case .shoulders: return "figure.strengthtraining.traditional"
        case .core: return "figure.core.training"
        case .fullBody: return "figure.mixed.cardio"
        }
    }
    
    var color: Color {
        switch self {
        case .chest: return .red
        case .back: return .blue
        case .legs: return .green
        case .arms: return .orange
        case .shoulders: return .purple
        case .core: return .yellow
        case .fullBody: return .indigo
        }
    }
}

// MARK: - Equipment Enum
enum Equipment: String, CaseIterable, Codable {
    case bodyweight = "Bodyweight"
    case dumbbells = "Dumbbells"
    case barbell = "Barbell"
    case kettlebell = "Kettlebell"
    case resistanceBands = "Resistance Bands"
    case machine = "Machine"
    case cable = "Cable"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .bodyweight: return "figure.strengthtraining.traditional"
        case .dumbbells: return "dumbbell"
        case .barbell: return "dumbbell"
        case .kettlebell: return "dumbbell"
        case .resistanceBands: return "figure.flexibility"
        case .machine: return "figure.strengthtraining.traditional"
        case .cable: return "figure.strengthtraining.traditional"
        case .other: return "questionmark.circle"
        }
    }
}

// MARK: - Difficulty Enum
enum Difficulty: String, CaseIterable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    
    var color: Color {
        switch self {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}
