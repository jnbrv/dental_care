// Pure logic tests. They do not start Firebase, so they run with `flutter test`
// without any setup.
import 'package:flutter_test/flutter_test.dart';

import 'package:dental_care/data/models/appointment.dart';
import 'package:dental_care/data/models/user.dart';
import 'package:dental_care/features/admin/view_models/user_management_view_model.dart';
import 'package:dental_care/features/reception/utils/appointment_filters.dart';
import 'package:dental_care/features/reception/utils/appointment_formatters.dart';

AppointmentModel _appointment({
  String id = 'abcdef123456',
  String name = 'Ana Cruz',
  String email = 'ana@mail.com',
  String mobile = '09171234567',
  DateTime? date,
  String time = '10:00 AM',
  AppointmentStatus status = AppointmentStatus.pending,
}) {
  return AppointmentModel(
    id: id,
    patientId: 'p1',
    patientName: name,
    patientEmail: email,
    patientMobileNumber: mobile,
    serviceIds: const ['s1'],
    serviceNames: const ['Cleaning'],
    serviceDurations: const ['45 min'],
    appointmentDate: date ?? DateTime(2026, 12, 21),
    appointmentTime: time,
    status: status,
  );
}

UserModel _user({
  required String uid,
  required String first,
  required String last,
  required String email,
  String mobile = '09171234567',
  String status = AccountStatus.active,
}) {
  return UserModel(
    uid: uid,
    email: email,
    firstName: first,
    lastName: last,
    mobileNumber: mobile,
    role: UserRoles.receptionStaff,
    accountStatus: status,
  );
}

void main() {
  final now = DateTime(2026, 12, 21, 9);

  group('AppointmentFormatters', () {
    test('booking reference uses the last 6 characters', () {
      expect(AppointmentFormatters.bookingReference(_appointment()), 'BK-123456');
    });

    test('time to minutes', () {
      expect(AppointmentFormatters.timeToMinutes('08:00 AM'), 480);
      expect(AppointmentFormatters.timeToMinutes('12:00 PM'), 720);
      expect(AppointmentFormatters.timeToMinutes('12:00 AM'), 0);
      expect(AppointmentFormatters.timeToMinutes('04:00 PM'), 960);
      expect(AppointmentFormatters.timeToMinutes('nonsense'), isNull);
    });

    test('duration parsing and formatting', () {
      expect(AppointmentFormatters.parseDurationMinutes('45 min'), 45);
      expect(AppointmentFormatters.parseDurationMinutes('2 hours'), 120);
      expect(AppointmentFormatters.formatMinutes(45), '45 min');
      expect(AppointmentFormatters.formatMinutes(90), '1 hr 30 min');
      expect(AppointmentFormatters.formatMinutes(120), '2 hr');
    });

    test('service summary', () {
      expect(AppointmentFormatters.serviceSummary(_appointment()), 'Cleaning');
    });
  });

  group('AppointmentFilters', () {
    test('isToday', () {
      expect(AppointmentFilters.isToday(DateTime(2026, 12, 21, 23), now: now), isTrue);
      expect(AppointmentFilters.isToday(DateTime(2026, 12, 22), now: now), isFalse);
    });

    test('search matches name, email, mobile and reference', () {
      final a = _appointment();
      expect(AppointmentFilters.matchesQuery(a, 'ana'), isTrue);
      expect(AppointmentFilters.matchesQuery(a, 'MAIL.com'), isTrue);
      expect(AppointmentFilters.matchesQuery(a, '0917'), isTrue);
      expect(AppointmentFilters.matchesQuery(a, '#bk-123456'), isTrue);
      expect(AppointmentFilters.matchesQuery(a, 'zzz'), isFalse);
      expect(AppointmentFilters.matchesQuery(a, '  '), isTrue);
    });

    test('date filters', () {
      final past = _appointment(date: DateTime(2026, 12, 1));
      final today = _appointment(date: DateTime(2026, 12, 21));
      final future = _appointment(date: DateTime(2026, 12, 30));

      bool m(AppointmentModel a, RequestDateFilter f) =>
          AppointmentFilters.matchesDate(a, f, now: now);

      expect(m(past, RequestDateFilter.past), isTrue);
      expect(m(past, RequestDateFilter.upcoming), isFalse);
      expect(m(today, RequestDateFilter.today), isTrue);
      expect(m(today, RequestDateFilter.upcoming), isTrue);
      expect(m(future, RequestDateFilter.today), isFalse);
      expect(m(future, RequestDateFilter.all), isTrue);
    });

    test('status filter and count', () {
      final list = [
        _appointment(id: 'a1'),
        _appointment(id: 'a2', status: AppointmentStatus.confirmed),
        _appointment(id: 'a3', status: AppointmentStatus.cancelled),
      ];

      expect(AppointmentFilters.byStatus(list, RequestStatusFilter.all).length, 3);
      expect(AppointmentFilters.byStatus(list, RequestStatusFilter.confirmed).length, 1);
      expect(AppointmentFilters.byStatus(list, RequestStatusFilter.canceled).length, 1);
      expect(AppointmentFilters.count(list, AppointmentStatus.pending), 1);
    });

    test('sorting by date then time', () {
      final early = _appointment(id: 'e', time: '09:00 AM');
      final late = _appointment(id: 'l', time: '03:00 PM');
      final next = _appointment(id: 'n', date: DateTime(2026, 12, 22));
      final list = [next, late, early];

      final soonest = AppointmentFilters.sorted(list, soonestFirst: true);
      expect(soonest.map((a) => a.id), ['e', 'l', 'n']);

      final recent = AppointmentFilters.sorted(list, soonestFirst: false);
      expect(recent.map((a) => a.id), ['n', 'l', 'e']);
    });

    test('page count is never below 1', () {
      expect(AppointmentFilters.pageCount(0, 5), 1);
      expect(AppointmentFilters.pageCount(5, 5), 1);
      expect(AppointmentFilters.pageCount(6, 5), 2);
    });
  });

  group('UserManagementViewModel.filter', () {
    final users = [
      _user(uid: '1', first: 'Maria', last: 'Santos', email: 'maria@clinic.com'),
      _user(
        uid: '2',
        first: 'Jose',
        last: 'Reyes',
        email: 'jose@clinic.com',
        mobile: '0918-555-0000',
        status: AccountStatus.deactivated,
      ),
    ];

    test('status filter', () {
      expect(
        UserManagementViewModel.filter(users, status: AccountStatusFilter.active)
            .map((u) => u.uid),
        ['1'],
      );
      expect(
        UserManagementViewModel.filter(users, status: AccountStatusFilter.disabled)
            .map((u) => u.uid),
        ['2'],
      );
      expect(UserManagementViewModel.filter(users).length, 2);
    });

    test('search by name, email and mobile digits', () {
      expect(UserManagementViewModel.filter(users, query: 'santos').length, 1);
      expect(UserManagementViewModel.filter(users, query: 'jose@').length, 1);
      expect(UserManagementViewModel.filter(users, query: '0918 555').length, 1);
      expect(UserManagementViewModel.filter(users, query: 'nobody'), isEmpty);
    });
  });
}
