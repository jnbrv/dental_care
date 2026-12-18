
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
}
