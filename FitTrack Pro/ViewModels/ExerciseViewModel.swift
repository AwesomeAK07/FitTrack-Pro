//
//  ExerciseViewModel.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import Foundation
import Combine

// MARK: - Exercise ViewModel
class ExerciseViewModel: ObservableObject {
    @Published var exercises: [Exercise] = []
    @Published var favoriteExercises: [Exercise] = []
    @Published var filteredExercises: [Exercise] = []
    @Published var selectedCategory: MuscleGroup? = nil
    @Published var searchText = ""
    @Published var selectedDifficulty: Difficulty? = nil
    @Published var selectedEquipment: Equipment? = nil
    
    private let exerciseLibrary = ExerciseLibrary.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupBindings()
        loadExercises()
    }
    
    // MARK: - Setup
    private func setupBindings() {
        // Bind to exercise library
        exerciseLibrary.$exercises
            .assign(to: \.exercises, on: self)
            .store(in: &cancellables)
        
        exerciseLibrary.$favoriteExercises
            .assign(to: \.favoriteExercises, on: self)
            .store(in: &cancellables)
        
        // Filter exercises when search text changes
        Publishers.CombineLatest4(
            $searchText,
            $selectedCategory,
            $selectedDifficulty,
            $selectedEquipment
        )
        .map { [weak self] searchText, category, difficulty, equipment in
            self?.filterExercises(searchText: searchText, category: category, difficulty: difficulty, equipment: equipment) ?? []
        }
        .assign(to: \.filteredExercises, on: self)
        .store(in: &cancellables)
    }
    
    private func loadExercises() {
        exercises = exerciseLibrary.exercises
        filteredExercises = exercises
    }
    
    // MARK: - Exercise Filtering
    private func filterExercises(searchText: String, category: MuscleGroup?, difficulty: Difficulty?, equipment: Equipment?) -> [Exercise] {
        var filtered = exercises
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { exercise in
                exercise.name.localizedCaseInsensitiveContains(searchText) ||
                exercise.description.localizedCaseInsensitiveContains(searchText) ||
                exercise.muscleGroups.contains { $0.rawValue.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Filter by category
        if let category = category {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Filter by difficulty
        if let difficulty = difficulty {
            filtered = filtered.filter { $0.difficulty == difficulty }
        }
        
        // Filter by equipment
        if let equipment = equipment {
            filtered = filtered.filter { $0.equipment == equipment }
        }
        
        return filtered
    }
    
    // MARK: - Exercise Management
    func toggleFavorite(_ exercise: Exercise) {
        exerciseLibrary.toggleFavorite(exercise)
    }
    
    func getExercisesByCategory(_ category: MuscleGroup) -> [Exercise] {
        return exerciseLibrary.getExercisesByCategory(category)
    }
    
    func searchExercises(_ searchText: String) -> [Exercise] {
        return exerciseLibrary.searchExercises(searchText)
    }
    
    // MARK: - Filter Management
    func clearFilters() {
        selectedCategory = nil
        selectedDifficulty = nil
        selectedEquipment = nil
        searchText = ""
    }
    
    func setCategoryFilter(_ category: MuscleGroup?) {
        selectedCategory = category
    }
    
    func setDifficultyFilter(_ difficulty: Difficulty?) {
        selectedDifficulty = difficulty
    }
    
    func setEquipmentFilter(_ equipment: Equipment?) {
        selectedEquipment = equipment
    }
    
    // MARK: - Statistics
    func getExerciseStats() -> ExerciseStats {
        return ExerciseStats(exercises: exercises, favoriteExercises: favoriteExercises)
    }
    
    func getMostUsedExercises(limit: Int = 5) -> [Exercise] {
        // This would typically come from workout data
        // For now, return most favorited exercises
        return Array(favoriteExercises.prefix(limit))
    }
    
    func getExercisesByMuscleGroup() -> [MuscleGroup: [Exercise]] {
        return Dictionary(grouping: exercises, by: { $0.category })
    }
}

// MARK: - Exercise Statistics
struct ExerciseStats {
    let totalExercises: Int
    let favoriteCount: Int
    let exercisesByCategory: [MuscleGroup: Int]
    let exercisesByDifficulty: [Difficulty: Int]
    let exercisesByEquipment: [Equipment: Int]
    
    init(exercises: [Exercise], favoriteExercises: [Exercise]) {
        self.totalExercises = exercises.count
        self.favoriteCount = favoriteExercises.count
        self.exercisesByCategory = Dictionary(grouping: exercises, by: { $0.category }).mapValues { $0.count }
        self.exercisesByDifficulty = Dictionary(grouping: exercises, by: { $0.difficulty }).mapValues { $0.count }
        self.exercisesByEquipment = Dictionary(grouping: exercises, by: { $0.equipment }).mapValues { $0.count }
    }
}
