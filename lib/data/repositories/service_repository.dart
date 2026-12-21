
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/dental_services.dart';

class ServiceRepository {
  final FirebaseFirestore _firestore;

  ServiceRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _servicesCollection =>
      _firestore.collection('dental_services');

  // Retrieve active dental services in display order.
  Stream<List<DentalService>> getActiveServices() {
    return _servicesCollection.snapshots().map((snapshot) {
      final services = snapshot.docs
          .map(
            (document) => DentalService.fromMap(
              document.id,
              document.data(),
            ),
          )
          .where((service) => service.isActive)
          .toList();

      services.sort(
        (a, b) => a.displayOrder.compareTo(b.displayOrder),
      );

      return services;
    });
  }

  // Retrieve all dental services, including inactive ones.
  Future<List<DentalService>> getAllServices() async {
    final snapshot = await _servicesCollection.get();

    final services = snapshot.docs
        .map(
          (document) => DentalService.fromMap(
            document.id,
            document.data(),
          ),
        )
        .toList();

    services.sort(
      (a, b) => a.displayOrder.compareTo(b.displayOrder),
    );

    return services;
  }

  // ------------------------------------------------------------
  // RECEPTION STAFF: MANAGE SERVICES
  // ------------------------------------------------------------

  // Live list of ALL services (active and hidden) for the staff screen.
  Stream<List<DentalService>> watchAllServices() {
    return _servicesCollection.snapshots().map((snapshot) {
      final services = snapshot.docs
          .map((document) => DentalService.fromMap(document.id, document.data()))
          .toList();

      services.sort((a, b) {
        final byOrder = a.displayOrder.compareTo(b.displayOrder);

        if (byOrder != 0) return byOrder;

        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

      return services;
    });
  }

  void _validate(DentalService service) {
    if (service.name.trim().isEmpty || service.name.trim().length > 60) {
      throw ArgumentError('Service name must be 1 to 60 characters.');
    }

    if (service.duration.trim().isEmpty || service.duration.trim().length > 30) {
      throw ArgumentError('Duration is required, for example "45 min".');
    }

    if (service.description.trim().length > 300) {
      throw ArgumentError('Description cannot exceed 300 characters.');
    }
  }

  Future<void> addService(DentalService service) async {
    _validate(service);

    await _servicesCollection.add({
      ...service.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateService(DentalService service) async {
    _validate(service);

    await _servicesCollection.doc(service.id).update({
      ...service.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Old appointments keep the service NAME they were booked with, so
  // deleting a service never breaks existing bookings.
  Future<void> deleteService(String serviceId) async {
    await _servicesCollection.doc(serviceId).delete();
  }
}
