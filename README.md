# DentalCare – Dental Appointment Booking Application

DentalCare is a mobile application developed using **Flutter and Firebase** to simplify dental appointment scheduling and management. It provides patients with a convenient way to explore dental services, book appointments, and manage their visit history, while allowing reception staff to manage appointment requests and patient bookings, and an administrator to manage patient and staff accounts.

The application is designed to provide an organized, accessible, and user-friendly dental appointment experience.

## Project Objectives

- Provide patients with an easy way to browse available dental services.
- Allow patients to register and securely access their accounts.
- Simplify dental appointment scheduling.
- Help reception staff manage appointment requests and patient records.
- Give administrators control over who can access the system, including creating and disabling staff accounts.
- Reduce scheduling conflicts and prevent appointment slot overcapacity.

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application development |
| Dart | Application programming language |
| Firebase Authentication | Patient, staff, and admin authentication |
| Cloud Firestore | Database for users, services, and appointments |
| Firestore Security Rules | Role-based access control (patient, reception staff, admin) |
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
Reception staff accounts are created by an Admin. Staff cannot register themselves. They sign in on the same login screen as patients and are taken to the staff dashboard automatically.

Reception staff can:
- View an overview of today's appointments and pending requests.
- Search and filter appointment requests by patient, booking ID, date, and status.
- Review booking details.
- Confirm, complete, or cancel appointments (cancelling releases the time slot).
- Add staff notes to a booking.
- Search patients and view their appointment history.

### 3. Admin
Admins sign in from the **Admin sign in** link on the login screen. The Admin workspace uses a dark theme.

Admins can:
- View account statistics and recently registered accounts.
- Search and filter patient and staff accounts.
- View and edit an account's name and mobile number.
- Create Reception Staff accounts with a temporary password.
- Send password reset emails.
- Disable and re-enable accounts without deleting any records.

## Main Features

### Authentication
- Patient registration and login.
- Reception staff login (accounts are created by an Admin).
- Admin login on a separate sign-in page.
- Role-based redirects after sign-in (patient, reception staff, or admin).
- Disabled accounts are blocked at sign-in and signed out immediately.
- Google Sign-In (patients).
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

### Reception Workspace
- **Overview:** booking totals, pending requests, and today's appointments.
- **Requests:** paged list with search, date filter, and status tabs, plus booking details with confirm, complete, and cancel actions.
- **Patients:** searchable patient list with each patient's appointment history.

### Admin Workspace
- **Dashboard:** totals for patients, staff, active, and disabled accounts, and new registrations in the last 7 days.
- **Patients and Staff:** search, status filter, account details, profile editing, password reset, and disable/enable.
- **Create staff account:** the Admin sets a temporary password. The staff member can choose their own with "Forgot password".

### Security
- Permissions are enforced by Firestore Security Rules, not just by hiding screens.
- Admin accounts cannot be created through the app.
- Only an Admin can create Reception Staff profiles.
- Accounts are never deleted from the app. Disabling keeps all records.
- Passwords are handled only by Firebase Authentication and never stored in Firestore.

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
│   │   │   ├── widgets/
│   │   │   └── view_models/
│   │   │
│   │   ├── patient/
│   │   │   ├── screens/
│   │   │   └── widgets/
│   │   │
│   │   ├── reception/
│   │   │   ├── screens/        # dashboard, overview, requests, booking details, patients
│   │   │   ├── widgets/
│   │   │   └── utils/          # filters and formatters
│   │   │
│   │   └── admin/
│   │       ├── screens/        # login, dashboard, patients, staff, details, edit, create staff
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
├── firestore.rules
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

### 4. Deploy the Firestore Security Rules

The Admin and Reception features depend on the rules in `firestore.rules`. Deploy them with:

```bash
firebase deploy --only firestore:rules
```

You can also paste the file into **Firebase console > Firestore Database > Rules** and click **Publish**.

*On Windows PowerShell, if the command is blocked, run `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned` once, or use Command Prompt.*

### 5. Create the First Admin Account

Admin accounts cannot be created inside the app. Create the first one manually:

1. In **Firebase console > Authentication > Users**, click **Add user**, enter the admin's email and password, and copy the **User UID**.
2. In **Firestore Database**, open the `users` collection and add a document whose ID is that User UID, with these string fields:

| Field | Value |
|---|---|
| `uid` | the same User UID |
| `firstName`, `lastName` | the admin's name |
| `fullName` | first and last name together |
| `email` | the admin's email |
| `mobileNumber` | the admin's mobile number |
| `role` | `admin` |
| `accountStatus` | `active` |

After this, the Admin can create Reception Staff accounts from the app (**Staff > + Invite staff member**).

### 6. Run the Application

Connect an Android device or start an emulator, then execute:

```bash
flutter run
```

### Signing In

| Role | How to sign in |
|---|---|
| Patient | Login screen. New patients can register. |
| Reception Staff | The same login screen, with the account created by an Admin. |
| Admin | **Admin sign in** link at the bottom of the login screen (web: `/admin-login`). |

*The project is designed to work on the free Firebase Spark plan. It does not need Blaze features or Cloud Functions deployment.*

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
- Reception staff workspace: overview, appointment requests, booking actions, and patient records.
- Admin workspace: dashboard, patient and staff account management, and staff account creation.
- Role-based Firestore Security Rules.
- Patient notifications.

Some features and integrations are still being refined and tested.

## Future Improvements

- Complete appointment scheduling and validation.
- Improve appointment status management.
- Complete notification and reminder integration.
- Improve application testing, including Firestore rules tests.
- Let Reception Staff create bookings for walk-in patients.
- Admin management of dental services and appointment reports.
- Require staff to change their temporary password at first sign-in.
- Refine the user interface and overall user experience.

## Project Information

**Project Name:** DentalCare  
**Platform:** Mobile Application  
**Framework:** Flutter  
**Backend:** Firebase  
**Programming Language:** Dart  

---

*DentalCare – Making dental appointment scheduling easier and more convenient.*