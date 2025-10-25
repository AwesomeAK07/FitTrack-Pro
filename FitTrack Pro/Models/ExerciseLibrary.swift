//
//  ExerciseLibrary.swift
//  FitTrack Pro
//
//  Created by Abhishek Sharma on 25/10/25.
//

import Foundation
import Combine

// MARK: - Exercise Library
class ExerciseLibrary: ObservableObject {
    static let shared = ExerciseLibrary()
    
    @Published var exercises: [Exercise] = []
    @Published var favoriteExercises: [Exercise] = []
    
    private init() {
        loadPreloadedExercises()
    }
    
    // MARK: - Preloaded Exercises
    private func loadPreloadedExercises() {
        exercises = [
            // Chest Exercises
            Exercise(
                name: "Push-ups",
                category: .chest,
                description: "A classic bodyweight exercise that targets the chest, shoulders, and triceps.",
                instructions: [
                    "Start in a plank position with hands slightly wider than shoulders",
                    "Lower your body until your chest nearly touches the floor",
                    "Push back up to the starting position",
                    "Keep your core tight and body straight throughout"
                ],
                equipment: .bodyweight,
                difficulty: .beginner,
                muscleGroups: [.chest, .shoulders, .arms]
            ),
            
            Exercise(
                name: "Bench Press",
                category: .chest,
                description: "A compound exercise that primarily targets the chest muscles.",
                instructions: [
                    "Lie on a bench with feet flat on the floor",
                    "Grip the bar with hands slightly wider than shoulders",
                    "Lower the bar to your chest with control",
                    "Press the bar up until arms are fully extended"
                ],
                equipment: .barbell,
                difficulty: .intermediate,
                muscleGroups: [.chest, .shoulders, .arms]
            ),
            
            Exercise(
                name: "Dumbbell Flyes",
                category: .chest,
                description: "An isolation exercise that targets the chest muscles with a focus on the inner chest.",
                instructions: [
                    "Lie on a bench holding dumbbells above your chest",
                    "Lower the weights in a wide arc until you feel a stretch",
                    "Bring the weights back together above your chest",
                    "Keep a slight bend in your elbows throughout"
                ],
                equipment: .dumbbells,
                difficulty: .intermediate,
                muscleGroups: [.chest]
            ),
            
            // Back Exercises
            Exercise(
                name: "Pull-ups",
                category: .back,
                description: "A bodyweight exercise that targets the latissimus dorsi and biceps.",
                instructions: [
                    "Hang from a pull-up bar with palms facing away",
                    "Pull your body up until your chin clears the bar",
                    "Lower yourself with control to full extension",
                    "Keep your core engaged throughout the movement"
                ],
                equipment: .bodyweight,
                difficulty: .intermediate,
                muscleGroups: [.back, .arms]
            ),
            
            Exercise(
                name: "Bent-over Rows",
                category: .back,
                description: "A compound exercise that targets the upper back and lats.",
                instructions: [
                    "Stand with feet hip-width apart, knees slightly bent",
                    "Hinge at the hips and lean forward about 45 degrees",
                    "Pull the bar to your lower chest/upper abdomen",
                    "Squeeze your shoulder blades together at the top"
                ],
                equipment: .barbell,
                difficulty: .intermediate,
                muscleGroups: [.back, .arms]
            ),
            
            Exercise(
                name: "Lat Pulldowns",
                category: .back,
                description: "A machine-based exercise that targets the latissimus dorsi.",
                instructions: [
                    "Sit at the lat pulldown machine with knees secured",
                    "Grip the bar wider than shoulder width",
                    "Pull the bar down to your upper chest",
                    "Control the weight back to the starting position"
                ],
                equipment: .machine,
                difficulty: .beginner,
                muscleGroups: [.back, .arms]
            ),
            
            // Leg Exercises
            Exercise(
                name: "Squats",
                category: .legs,
                description: "A fundamental compound exercise that targets the quadriceps, glutes, and hamstrings.",
                instructions: [
                    "Stand with feet shoulder-width apart",
                    "Lower your body as if sitting back into a chair",
                    "Keep your chest up and knees tracking over toes",
                    "Drive through your heels to return to standing"
                ],
                equipment: .bodyweight,
                difficulty: .beginner,
                muscleGroups: [.legs, .core]
            ),
            
            Exercise(
                name: "Deadlifts",
                category: .legs,
                description: "A compound exercise that targets the posterior chain including hamstrings, glutes, and back.",
                instructions: [
                    "Stand with feet hip-width apart, bar over mid-foot",
                    "Hinge at the hips and bend knees to grip the bar",
                    "Keep your back straight and chest up",
                    "Drive through your heels and extend hips to stand up"
                ],
                equipment: .barbell,
                difficulty: .advanced,
                muscleGroups: [.legs, .back, .core]
            ),
            
            Exercise(
                name: "Lunges",
                category: .legs,
                description: "A unilateral exercise that targets the quadriceps, glutes, and hamstrings.",
                instructions: [
                    "Step forward with one leg and lower your hips",
                    "Both knees should be at 90-degree angles",
                    "Push back to the starting position",
                    "Alternate legs for each repetition"
                ],
                equipment: .bodyweight,
                difficulty: .beginner,
                muscleGroups: [.legs, .core]
            ),
            
            // Arm Exercises
            Exercise(
                name: "Bicep Curls",
                category: .arms,
                description: "An isolation exercise that targets the biceps.",
                instructions: [
                    "Stand with feet hip-width apart, holding dumbbells",
                    "Keep your elbows close to your sides",
                    "Curl the weights up to your shoulders",
                    "Lower with control to full extension"
                ],
                equipment: .dumbbells,
                difficulty: .beginner,
                muscleGroups: [.arms]
            ),
            
            Exercise(
                name: "Tricep Dips",
                category: .arms,
                description: "A bodyweight exercise that targets the triceps.",
                instructions: [
                    "Sit on the edge of a bench with hands gripping the edge",
                    "Slide forward so your body is off the bench",
                    "Lower your body by bending your elbows",
                    "Push back up to the starting position"
                ],
                equipment: .bodyweight,
                difficulty: .intermediate,
                muscleGroups: [.arms]
            ),
            
            Exercise(
                name: "Hammer Curls",
                category: .arms,
                description: "A variation of bicep curls that targets the biceps and forearms.",
                instructions: [
                    "Stand holding dumbbells with neutral grip (palms facing each other)",
                    "Keep your elbows close to your sides",
                    "Curl the weights up while maintaining neutral grip",
                    "Lower with control to full extension"
                ],
                equipment: .dumbbells,
                difficulty: .beginner,
                muscleGroups: [.arms]
            ),
            
            // Shoulder Exercises
            Exercise(
                name: "Overhead Press",
                category: .shoulders,
                description: "A compound exercise that targets the shoulders and triceps.",
                instructions: [
                    "Stand with feet hip-width apart, holding dumbbells at shoulder level",
                    "Press the weights straight up overhead",
                    "Lower with control back to shoulder level",
                    "Keep your core engaged throughout"
                ],
                equipment: .dumbbells,
                difficulty: .intermediate,
                muscleGroups: [.shoulders, .arms]
            ),
            
            Exercise(
                name: "Lateral Raises",
                category: .shoulders,
                description: "An isolation exercise that targets the lateral deltoids.",
                instructions: [
                    "Stand holding dumbbells at your sides",
                    "Raise the weights out to the sides until arms are parallel to floor",
                    "Lower with control back to starting position",
                    "Keep a slight bend in your elbows"
                ],
                equipment: .dumbbells,
                difficulty: .beginner,
                muscleGroups: [.shoulders]
            ),
            
            Exercise(
                name: "Face Pulls",
                category: .shoulders,
                description: "A cable exercise that targets the rear deltoids and upper back.",
                instructions: [
                    "Set up cable at face height",
                    "Grip the rope with both hands",
                    "Pull the rope towards your face, separating your hands",
                    "Squeeze your shoulder blades together at the end"
                ],
                equipment: .cable,
                difficulty: .intermediate,
                muscleGroups: [.shoulders, .back]
            ),
            
            // Core Exercises
            Exercise(
                name: "Plank",
                category: .core,
                description: "An isometric exercise that targets the entire core.",
                instructions: [
                    "Start in a push-up position",
                    "Lower to your forearms, keeping elbows under shoulders",
                    "Hold your body in a straight line",
                    "Engage your core and breathe normally"
                ],
                equipment: .bodyweight,
                difficulty: .beginner,
                muscleGroups: [.core]
            ),
            
            Exercise(
                name: "Crunches",
                category: .core,
                description: "A basic abdominal exercise that targets the rectus abdominis.",
                instructions: [
                    "Lie on your back with knees bent and feet flat",
                    "Place hands behind your head or across your chest",
                    "Lift your shoulders off the ground",
                    "Lower with control to starting position"
                ],
                equipment: .bodyweight,
                difficulty: .beginner,
                muscleGroups: [.core]
            ),
            
            Exercise(
                name: "Russian Twists",
                category: .core,
                description: "A rotational exercise that targets the obliques.",
                instructions: [
                    "Sit on the ground with knees bent and feet lifted",
                    "Lean back slightly and hold your hands together",
                    "Rotate your torso from side to side",
                    "Keep your feet off the ground for added difficulty"
                ],
                equipment: .bodyweight,
                difficulty: .intermediate,
                muscleGroups: [.core]
            ),
            
            // Full Body Exercises
            Exercise(
                name: "Burpees",
                category: .fullBody,
                description: "A high-intensity full-body exercise that combines multiple movements.",
                instructions: [
                    "Start in a standing position",
                    "Drop into a squat and place hands on the floor",
                    "Jump feet back into a plank position",
                    "Do a push-up, then jump feet back to squat",
                    "Jump up with arms overhead"
                ],
                equipment: .bodyweight,
                difficulty: .advanced,
                muscleGroups: [.fullBody, .chest, .legs, .arms, .core]
            ),
            
            Exercise(
                name: "Mountain Climbers",
                category: .fullBody,
                description: "A dynamic exercise that targets the core and improves cardiovascular fitness.",
                instructions: [
                    "Start in a plank position",
                    "Bring one knee towards your chest",
                    "Quickly switch legs, bringing the other knee in",
                    "Continue alternating legs at a fast pace"
                ],
                equipment: .bodyweight,
                difficulty: .intermediate,
                muscleGroups: [.fullBody, .core, .legs]
            )
        ]
    }
    
    // MARK: - Exercise Management
    func toggleFavorite(_ exercise: Exercise) {
        if let index = exercises.firstIndex(where: { $0.id == exercise.id }) {
            exercises[index].isFavorite.toggle()
            updateFavoriteExercises()
        }
    }
    
    private func updateFavoriteExercises() {
        favoriteExercises = exercises.filter { $0.isFavorite }
    }
    
    func getExercisesByCategory(_ category: MuscleGroup) -> [Exercise] {
        return exercises.filter { $0.category == category }
    }
    
    func searchExercises(_ searchText: String) -> [Exercise] {
        if searchText.isEmpty {
            return exercises
        }
        return exercises.filter { exercise in
            exercise.name.localizedCaseInsensitiveContains(searchText) ||
            exercise.description.localizedCaseInsensitiveContains(searchText) ||
            exercise.muscleGroups.contains { $0.rawValue.localizedCaseInsensitiveContains(searchText) }
        }
    }
}

