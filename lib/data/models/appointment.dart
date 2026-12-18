
import 'package:cloud_firestore/cloud_firestore.dart';

enum AppointmentStatus {
  pending,
  confirmed,
  completed,
  cancelled,
}

class AppointmentModel {
  final String id;

  // Patient information
  final String patientId;
  final String patientName;
  final String patientEmail;
  final String patientMobileNumber;

  // Selected dental services
  final List<String> serviceIds;
  final List<String> serviceNames;
  final List<String> serviceDurations;

  // Appointment schedule
  final DateTime appointmentDate;
  final String appointmentTime;

  // Appointment management
  final AppointmentStatus status;
  final String? staffNote;

  // Record timestamps
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AppointmentModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientEmail,
    required this.patientMobileNumber,
    required this.serviceIds,
    required this.serviceNames,
    required this.serviceDurations,
    required this.appointmentDate,
    required this.appointmentTime,
    this.status = AppointmentStatus.pending,
    this.staffNote,
    this.createdAt,
    this.updatedAt,
  });

  // Convenient status string for Firestore.
  String get statusValue => status.name;

  // Convert Firestore document into AppointmentModel.
  factory AppointmentModel.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return AppointmentModel(
      id: id,

      patientId: data['patientId']?.toString() ?? '',
      patientName: data['patientName']?.toString() ?? '',
      patientEmail: data['patientEmail']?.toString() ?? '',
      patientMobileNumber:
          data['patientMobileNumber']?.toString() ?? '',

      serviceIds: _stringList(data['serviceIds']),
      serviceNames: _stringList(data['serviceNames']),
      serviceDurations: _stringList(data['serviceDurations']),

      appointmentDate:
          _readDate(data['appointmentDate']) ?? DateTime.now(),

      appointmentTime:
          data['appointmentTime']?.toString() ?? '',

      status: AppointmentStatus.values.firstWhere(
        (value) => value.name == data['status'],
        orElse: () => AppointmentStatus.pending,
      ),

      staffNote: data['staffNote']?.toString(),

      createdAt: _readDate(data['createdAt']),
      updatedAt: _readDate(data['updatedAt']),
    );
  }

  // Convert AppointmentModel into Firestore-compatible data.
  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'patientName': patientName,
      'patientEmail': patientEmail,
      'patientMobileNumber': patientMobileNumber,

      'serviceIds': serviceIds,
      'serviceNames': serviceNames,
      'serviceDurations': serviceDurations,

      'appointmentDate': Timestamp.fromDate(appointmentDate),
      'appointmentTime': appointmentTime,

      'status': status.name,
      'staffNote': staffNote,

      'createdAt': createdAt == null
          ? null
          : Timestamp.fromDate(createdAt!),

      'updatedAt': updatedAt == null
          ? null
          : Timestamp.fromDate(updatedAt!),
    };
  }

  // Create a copy with selected fields changed.
  AppointmentModel copyWith({
    String? id,
    String? patientId,
    String? patientName,
    String? patientEmail,
    String? patientMobileNumber,
    List<String>? serviceIds,
    List<String>? serviceNames,
    List<String>? serviceDurations,
    DateTime? appointmentDate,
    String? appointmentTime,
    AppointmentStatus? status,
    String? staffNote,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      patientEmail: patientEmail ?? this.patientEmail,
      patientMobileNumber:
          patientMobileNumber ?? this.patientMobileNumber,
      serviceIds: serviceIds ?? this.serviceIds,
      serviceNames: serviceNames ?? this.serviceNames,
      serviceDurations: serviceDurations ?? this.serviceDurations,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      status: status ?? this.status,
      staffNote: staffNote ?? this.staffNote,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return [];

    return value
        .where((item) => item != null)
        .map((item) => item.toString())
        .toList();
  }

  static DateTime? _readDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }
}
