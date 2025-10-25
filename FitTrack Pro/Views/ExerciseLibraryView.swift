//
//  ExerciseLibraryView.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import SwiftUI

struct ExerciseLibraryView: View {
    @EnvironmentObject var exerciseViewModel: ExerciseViewModel
    @State private var searchText = ""
    @State private var selectedCategory: MuscleGroup? = nil
    @State private var selectedDifficulty: Difficulty? = nil
    @State private var selectedEquipment: Equipment? = nil
    @State private var showingFilters = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                searchBar
                
                // Filter Chips
                filterChips
                
                // Exercise List
                exerciseList
            }
            .navigationTitle("Exercise Library")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Filters") {
                        showingFilters = true
                    }
                }
            }
            .sheet(isPresented: $showingFilters) {
                FilterView(
                    selectedCategory: $selectedCategory,
                    selectedDifficulty: $selectedDifficulty,
                    selectedEquipment: $selectedEquipment
                )
            }
        }
        .onAppear {
            exerciseViewModel.searchText = searchText
            exerciseViewModel.setCategoryFilter(selectedCategory)
            exerciseViewModel.setDifficultyFilter(selectedDifficulty)
            exerciseViewModel.setEquipmentFilter(selectedEquipment)
        }
        .onChange(of: searchText) { newValue in
            exerciseViewModel.searchText = newValue
        }
        .onChange(of: selectedCategory) { newValue in
            exerciseViewModel.setCategoryFilter(newValue)
        }
        .onChange(of: selectedDifficulty) { newValue in
            exerciseViewModel.setDifficultyFilter(newValue)
        }
        .onChange(of: selectedEquipment) { newValue in
            exerciseViewModel.setEquipmentFilter(newValue)
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search exercises...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
    }
    
    // MARK: - Filter Chips
    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(
                    title: "All",
                    isSelected: selectedCategory == nil && selectedDifficulty == nil && selectedEquipment == nil,
                    action: { clearAllFilters() }
                )
                
                if selectedCategory != nil {
                    FilterChip(
                        title: selectedCategory!.rawValue,
                        isSelected: true,
                        action: { selectedCategory = nil }
                    )
                }
                
                if selectedDifficulty != nil {
                    FilterChip(
                        title: selectedDifficulty!.rawValue,
                        isSelected: true,
                        action: { selectedDifficulty = nil }
                    )
                }
                
                if selectedEquipment != nil {
                    FilterChip(
                        title: selectedEquipment!.rawValue,
                        isSelected: true,
                        action: { selectedEquipment = nil }
                    )
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Exercise List
    private var exerciseList: some View {
        List {
            ForEach(exerciseViewModel.filteredExercises) { exercise in
                ExerciseRowView(exercise: exercise)
                    .onTapGesture {
                        // Navigate to exercise detail
                    }
            }
        }
        .listStyle(PlainListStyle())
    }
    
    // MARK: - Helper Functions
    private func clearAllFilters() {
        selectedCategory = nil
        selectedDifficulty = nil
        selectedEquipment = nil
    }
}

// MARK: - Exercise Row View
struct ExerciseRowView: View {
    @EnvironmentObject var exerciseViewModel: ExerciseViewModel
    let exercise: Exercise
    
    var body: some View {
        HStack(spacing: 12) {
            // Exercise Icon
            ZStack {
                Circle()
                    .fill(exercise.category.color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: exercise.category.icon)
                    .foregroundColor(exercise.category.color)
                    .font(.title3)
            }
            
            // Exercise Info
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(exercise.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack(spacing: 8) {
                    // Category
                    Text(exercise.category.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(exercise.category.color.opacity(0.2))
                        .foregroundColor(exercise.category.color)
                        .cornerRadius(4)
                    
                    // Difficulty
                    Text(exercise.difficulty.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(exercise.difficulty.color.opacity(0.2))
                        .foregroundColor(exercise.difficulty.color)
                        .cornerRadius(4)
                    
                    // Equipment
                    Text(exercise.equipment.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color(.systemGray5))
                        .foregroundColor(.secondary)
                        .cornerRadius(4)
                }
            }
            
            Spacer()
            
            // Favorite Button
            Button(action: { exerciseViewModel.toggleFavorite(exercise) }) {
                Image(systemName: exercise.isFavorite ? "heart.fill" : "heart")
                    .foregroundColor(exercise.isFavorite ? .red : .secondary)
                    .font(.title3)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Filter Chip View
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(16)
        }
    }
}

// MARK: - Filter View
struct FilterView: View {
    @Binding var selectedCategory: MuscleGroup?
    @Binding var selectedDifficulty: Difficulty?
    @Binding var selectedEquipment: Equipment?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section("Category") {
                    ForEach(MuscleGroup.allCases, id: \.self) { category in
                        HStack {
                            Text(category.rawValue)
                            Spacer()
                            if selectedCategory == category {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedCategory = selectedCategory == category ? nil : category
                        }
                    }
                }
                
                Section("Difficulty") {
                    ForEach(Difficulty.allCases, id: \.self) { difficulty in
                        HStack {
                            Text(difficulty.rawValue)
                            Spacer()
                            if selectedDifficulty == difficulty {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedDifficulty = selectedDifficulty == difficulty ? nil : difficulty
                        }
                    }
                }
                
                Section("Equipment") {
                    ForEach(Equipment.allCases, id: \.self) { equipment in
                        HStack {
                            Text(equipment.rawValue)
                            Spacer()
                            if selectedEquipment == equipment {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedEquipment = selectedEquipment == equipment ? nil : equipment
                        }
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Clear All") {
                        selectedCategory = nil
                        selectedDifficulty = nil
                        selectedEquipment = nil
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ExerciseLibraryView()
        .environmentObject(ExerciseViewModel())
}
