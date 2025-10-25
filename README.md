# FitTrack Pro

A comprehensive workout tracking app for iPhone that allows users to log exercises, sets, reps, and track calories burned using Apple HealthKit integration.

## Features

### Core Features
- **Exercise Library**: Preloaded list of exercises categorized by muscle group (Chest, Back, Legs, Arms, Shoulders, Core)
- **Workout Builder**: Create custom workouts by selecting exercises from the library
- **Sets & Reps Tracking**: Input and save sets, reps, and weights for each exercise
- **Apple Health Integration**: Automatically sync workouts and calories with Apple Health
- **Progress Tracking**: View total volume lifted, calories burned, and workout frequency
- **Rest Timer**: Built-in timer for rest periods between sets
- **Favorites**: Mark favorite exercises for quick access

### UI/UX Features
- Clean and minimal design
- Dark and light mode support
- Easy one-tap logging for fast gym use
- Intuitive navigation with tab-based interface
- Real-time workout tracking

## Technical Architecture

### MVVM Pattern
The app follows the Model-View-ViewModel (MVVM) architecture:

- **Models**: Core data structures for exercises, workouts, and sets
- **ViewModels**: Business logic and state management
- **Views**: SwiftUI user interface components

### Key Components

#### Models
- `Exercise.swift`: Exercise data structure with muscle groups, equipment, and difficulty
- `Workout.swift`: Workout and workout exercise models
- `HealthKitManager.swift`: HealthKit integration and permissions
- `ExerciseLibrary.swift`: Preloaded exercise database

#### ViewModels
- `WorkoutViewModel.swift`: Manages workout state and data persistence
- `ExerciseViewModel.swift`: Handles exercise library and filtering
- `ProgressViewModel.swift`: Calculates statistics and progress tracking

#### Views
- `HomeView.swift`: Main dashboard with quick stats and recent workouts
- `WorkoutListView.swift`: List of all workouts with filtering
- `ExerciseLibraryView.swift`: Browse and search exercise library
- `ProgressView.swift`: Statistics and progress charts
- `NewWorkoutView.swift`: Create new workouts
- `ActiveWorkoutView.swift`: Real-time workout tracking
- `RestTimerView.swift`: Rest period timer

## HealthKit Integration

The app integrates with Apple HealthKit to:
- Read and write workout data
- Track active energy burned (calories)
- Monitor heart rate during workouts
- Sync data across all health and fitness apps

### Required Permissions
- Read/Write: Workouts
- Read/Write: Active Energy Burned
- Read: Heart Rate
- Read: Body Mass
- Read: Height

## Data Persistence

The app uses UserDefaults for local data storage, making it suitable for offline use. All workout data is stored locally and synced with HealthKit when available.

## Exercise Library

The app includes a comprehensive library of exercises across all major muscle groups:

### Categories
- **Chest**: Push-ups, Bench Press, Dumbbell Flyes
- **Back**: Pull-ups, Bent-over Rows, Lat Pulldowns
- **Legs**: Squats, Deadlifts, Lunges
- **Arms**: Bicep Curls, Tricep Dips, Hammer Curls
- **Shoulders**: Overhead Press, Lateral Raises, Face Pulls
- **Core**: Plank, Crunches, Russian Twists
- **Full Body**: Burpees, Mountain Climbers

### Exercise Information
Each exercise includes:
- Name and description
- Muscle groups targeted
- Equipment required
- Difficulty level
- Step-by-step instructions

## Usage

### Starting a Workout
1. Tap the "+" button on the Home screen
2. Enter a workout name
3. Select exercises from the library
4. Tap "Create Workout" to begin

### Tracking Sets
1. During an active workout, select an exercise
2. Tap "Add Set" to record reps and weight
3. Use the rest timer between sets
4. Continue until all exercises are complete

### Viewing Progress
1. Navigate to the Progress tab
2. View weekly/monthly statistics
3. Check personal records
4. Monitor workout trends

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 5.0+
- HealthKit framework

## Installation

1. Clone the repository
2. Open `FitTrack Pro.xcodeproj` in Xcode
3. Build and run on a physical device (HealthKit requires a real device)
4. Grant HealthKit permissions when prompted

## Future Enhancements

- Apple Watch compatibility for heart rate tracking
- Nutrition tracking integration
- AI-based workout suggestions
- Social features and sharing
- Advanced analytics and insights
- Custom exercise creation
- Workout templates and programs

## Contributing

This is a personal project, but suggestions and improvements are welcome!

## License

This project is for educational and personal use.
