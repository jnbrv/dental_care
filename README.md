# DentalCare – Dental Appointment Booking Application

DentalCare is a mobile application developed using **Flutter and Firebase** to simplify dental appointment scheduling and management. It provides patients with a convenient way to explore dental services, book appointments, and manage their visit history, while allowing reception staff to manage appointment requests and patient bookings.

The application is designed to provide an organized, accessible, and user-friendly dental appointment experience.

## Project Objectives

- Provide patients with an easy way to browse available dental services.
- Allow patients to register and securely access their accounts.
- Simplify dental appointment scheduling.
- Help reception staff manage appointment requests and patient records.
- Reduce scheduling conflicts and prevent appointment slot overcapacity.

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application development |
| Dart | Application programming language |
| Firebase Authentication | Patient and staff authentication |
| Cloud Firestore | Database for users, services, and appointments |
| Firebase Cloud Messaging | Push notifications and reminders (planned) |
| Google Sign-In | Google account authentication |
| Provider | State management |
| GoRouter | Application navigation |

## User Roles

### 1. Patient
Patients can:
- Register and log in using email and password.
- Sign in using a Google account.
- View available dental services.
- Select multiple dental services when booking.
- Choose an available appointment date and time.
- Review appointment details before confirmation.
- View upcoming and previous appointments.
- Manage their profile information.
- Receive appointment-related notifications.

### 2. Reception Staff
Reception staff can:
- Access the staff dashboard.
- View appointment requests.
- Review appointment details.
- Manage patient appointments.
- Update appointment statuses.
- View patient information.

## Main Features

### Authentication
- Patient registration and login.
- Reception staff login.
- Google Sign-In.
- Forgot-password and password-reset functionality.
- Firebase Authentication integration.

### Dental Services
- Display available dental services.
- View service descriptions and estimated durations.
- Organize services using Firestore data.

### Appointment Booking
The patient booking process consists of three steps:

1. **Select Services** – Choose one or more dental services.
2. **Choose Schedule** – Select an available appointment date and time.
3. **Review Booking** – Review the selected services and appointment details before confirmation.

### Appointment Scheduling Rules

The application follows these scheduling rules:

- Clinic operating hours: 8:00 AM–5:00 PM.
- Operating days: Monday to Saturday.
- Closed every Sunday.
- Appointment slots are scheduled at two-hour intervals.
- Maximum capacity: Five appointments per date and time slot.

The booking system is designed to prevent double bookings and appointments exceeding the allowed slot capacity.

### Patient Profiles and Booking History
- Store patient profile information.
- Display upcoming appointments.
- Display previous appointments.
- Keep patient booking records organized.

### Notifications
- Provide an in-app notification page.
- Display appointment-related updates.
- Support appointment reminders and notifications.

## Project Structure

The project follows a feature-based architecture to organize application screens, reusable widgets, data models, services, and repositories.

```text
dental_care/
│
├── android/
├── ios/
├── web/
│
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   │
│   ├── app/
│   │   ├── app.dart
│   │   ├── router/
│   │   └── theme/
│   │
│   ├── core/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── utils/
│   │   └── widgets/
│   │
│   ├── data/
│   │   ├── models/
│   │   ├── services/
│   │   └── repositories/
│   │
│   ├── features/
│   │   ├── authentication/
│   │   │   ├── screens/
│   │   │   └── view_models/
│   │   │
│   │   ├── patient/
│   │   │   ├── screens/
│   │   │   ├── widgets/
│   │   │   └── view_models/
│   │   │
│   │   ├── reception/
│   │   │   ├── screens/
│   │   │   ├── widgets/
│   │   │   └── view_models/
│   │   │
│   │   └── admin/
│   │       ├── screens/
│   │       ├── widgets/
│   │       └── view_models/
│   │
│   └── shared/
│       ├── widgets/
│       └── models/
│
├── functions/
│   ├── index.js
│   ├── package.json
│   └── package-lock.json
│
├── test/
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
│
├── pubspec.yaml
└── analysis_options.yaml
```

*Note: This is an architectural overview. Some directories and files may still be under development.*

## Installation and Setup

### Prerequisites

Before running the project, make sure you have installed:

- Flutter SDK
- Dart SDK
- Visual Studio Code or another compatible IDE
- Git
- A Firebase project

### 1. Clone the Repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

Navigate to the project directory:

```bash
cd dental_care
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

Connect the Flutter application to your own Firebase project.

Make sure the following Firebase services are configured:

- Firebase Authentication
- Cloud Firestore

For Android, configure the Firebase application and place the appropriate `google-services.json` file in:

```text
android/app/google-services.json
```

Ensure that `firebase_options.dart` contains the configuration generated for your Firebase project.

### 4. Run the Application

Connect an Android device or start an emulator, then execute:

```bash
flutter run
```

## Development Status

DentalCare is currently under development.

Implemented and ongoing work includes:

- Patient authentication and registration.
- Google Sign-In integration.
- Firebase Authentication.
- Firestore patient profiles.
- Dental service management.
- Patient appointment booking interface.
- Appointment booking backend and capacity validation.
- Reception staff appointment management.
- Patient notifications.

Some features and integrations are still being refined and tested.

## Future Improvements

- Complete appointment scheduling and validation.
- Improve appointment status management.
- Complete notification and reminder integration.
- Improve application testing.
- Refine the user interface and overall user experience.

## Project Information

**Project Name:** DentalCare  
**Platform:** Mobile Application  
**Framework:** Flutter  
**Backend:** Firebase  
**Programming Language:** Dart  

---

*DentalCare – Making dental appointment scheduling easier and more convenient.*