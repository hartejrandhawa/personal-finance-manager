# Personal Finance Manager

A new personal finance manager to help users track their income, expenses, and savings goals.

## Building Guide
To build and run the application, follow these steps:
1. Ensure you have Flutter installed. If not, follow the instructions at [flutter.dev](https://flutter.dev/docs/get-started/install).
2. Clone the repository to your local machine.
3. Navigate to the project directory.
4. Run `flutter pub get` to install the required dependencies.
5. Run `dart run flutter_launcher_icons` to generate the app icons.
6. Connect a device or start an emulator.
7. Run `flutter run` to build and launch the application.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Where to put the code?  
```
lib/  
├── models/  
├── pages/  
├── repositories/  
├── routers/  
├── services/  
├── utils/  
├── viewmodels/  
└── main.dart  
```

- 'models/' - Defines the core domain entities used throughout the application.
  These classes represent structured data such as accounts, transactions, user profiles, and chart points.  
- 'pages/' - Contains Contains all UI screens and widgets.
  Each page binds to one or more ViewModels to display data and handle user interactions.  
- 'repositories/' - Implements the data‑access layer.
  Repositories abstract away the underlying database and provide clean APIs for fetching and modifying data.
- 'routers/' - Manages application navigation.
  This includes route definitions, navigation logic, and transition animations between pages.  
- 'services/' - Contains business logic and application services.
  Services handle tasks such as authentication, data synchronization, notifications, and analytics.
- 'utils/' - Provides utility functions and helper classes.
  This includes external adapters, database connectors, and other reusable components that support the main application logic.  
- 'viewmodels/' - Implements the ViewModel layer that connects UI pages to business logic.
  ViewModels expose reactive state and orchestrate calls to repositories and services.  