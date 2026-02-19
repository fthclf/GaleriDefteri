# GaleriDefteri

A Flutter-based mobile application for small to medium-sized car dealerships in Turkey.

## Features

- Vehicle inventory management
- Customer and meeting tracking
- Profit/loss calculations
- Stock age monitoring
- Simple reporting dashboard
- Offline-first architecture
- Multi-tenant security

## Architecture

This project follows Clean Architecture principles with:
- Feature-based organization
- Riverpod for state management
- Firebase backend integration
- Hive for local storage

## Setup Instructions

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Firebase CLI
- Android Studio / VS Code

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Configure Firebase:
   - Create a new Firebase project
   - Enable Authentication (Phone)
   - Enable Cloud Firestore
   - Enable Cloud Storage
   - Download configuration files and update `firebase_options.dart`

4. Run build_runner for code generation:
   ```bash
   flutter packages pub run build_runner build --delete-conflicting-outputs
   ```

5. Run the app:
   ```bash
   flutter run
   ```

### Development Scripts

- `scripts/build_runner.bat` - Run code generation
- `scripts/clean_build.bat` - Clean build and regenerate code

## Project Structure

```
lib/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── providers/
│   └── utils/
├── features/
│   ├── authentication/
│   ├── vehicle_management/
│   ├── customer_management/
│   ├── profit_calculation/
│   ├── stock_tracking/
│   └── reporting/
└── shared/
    ├── widgets/
    ├── models/
    └── services/
```

## Firebase Configuration

Update the `firebase_options.dart` file with your Firebase project configuration:

1. Replace placeholder values with your actual Firebase config
2. Ensure proper platform-specific configurations for Android and iOS

## Contributing

1. Follow Clean Architecture principles
2. Use Riverpod for state management
3. Write tests for business logic
4. Follow Turkish naming conventions for business terms
5. Ensure mobile-first UX design

## License

Private project for GaleriDefteri application.