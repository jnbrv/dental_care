# dental_care

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.
 
## file directory

dental_care/
│
├── android/
├── ios/
├── web/
│
├── lib/
│   │
│   ├── main.dart
│   ├── firebase_options.dart
│   │
│   ├── app/
│   │   ├── app.dart
│   │   ├── router/
│   │   │   ├── app_router.dart
│   │   │   └── route_names.dart
│   │   └── theme/
│   │       ├── app_theme.dart
│   │       ├── app_colors.dart
│   │       └── app_text_styles.dart
│   │
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_constants.dart
│   │   │   └── firebase_constants.dart
│   │   ├── errors/
│   │   │   └── app_exceptions.dart
│   │   ├── utils/
│   │   │   ├── validators.dart
│   │   │   ├── date_formatter.dart
│   │   │   └── helpers.dart
│   │   └── widgets/
│   │       ├── custom_button.dart
│   │       ├── custom_text_field.dart
│   │       ├── loading_indicator.dart
│   │       └── custom_dialog.dart
│   │
│   ├── data/
│   │   ├── models/
│   │   │   ├── user_model.dart
│   │   │   ├── patient_model.dart
│   │   │   ├── staff_model.dart
│   │   │   ├── appointment_model.dart
│   │   │   └── dental_service_model.dart
│   │   │
│   │   ├── services/
│   │   │   ├── firebase_auth_service.dart
│   │   │   └── firestore_service.dart
│   │   │
│   │   └── repositories/
│   │       ├── auth_repository.dart
│   │       ├── user_repository.dart
│   │       ├── appointment_repository.dart
│   │       └── service_repository.dart
│   │
│   ├── features/
│   │   │
│   │   ├── authentication/
│   │   │   ├── screens/
│   │   │   │   ├── patient_login_screen.dart
│   │   │   │   ├── patient_register_screen.dart
│   │   │   │   ├── staff_login_screen.dart
│   │   │   │   └── admin_login_screen.dart
│   │   │   └── view_models/
│   │   │       └── auth_view_model.dart
│   │   │
│   │   ├── patient/
│   │   │   ├── screens/
│   │   │   │   ├── patient_dashboard_screen.dart
│   │   │   │   ├── services_screen.dart
│   │   │   │   ├── booking_screen.dart
│   │   │   │   ├── my_appointments_screen.dart
│   │   │   │   └── patient_profile_screen.dart
│   │   │   ├── widgets/
│   │   │   └── view_models/
│   │   │
│   │   ├── reception/
│   │   │   ├── screens/
│   │   │   │   ├── reception_dashboard_screen.dart
│   │   │   │   ├── appointment_requests_screen.dart
│   │   │   │   ├── booking_details_screen.dart
│   │   │   │   └── patients_screen.dart
│   │   │   ├── widgets/
│   │   │   └── view_models/
│   │   │
│   │   └── admin/
│   │       ├── screens/
│   │       │   ├── admin_dashboard_screen.dart
│   │       │   ├── patient_accounts_screen.dart
│   │       │   ├── staff_accounts_screen.dart
│   │       │   └── account_details_screen.dart
│   │       ├── widgets/
│   │       └── view_models/
│   │
│   └── shared/
│       ├── widgets/
│       └── models/
│
├── test/
│   ├── unit/
│   ├── widget/
│   └── integration/
│
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
│
├── pubspec.yaml
└── analysis_options.yaml
