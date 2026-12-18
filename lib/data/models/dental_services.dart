
class DentalService {
  final String id;
  final String name;
  final String description;
  final String duration;
  final int displayOrder;
  final bool isActive;

  const DentalService({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.displayOrder,
    required this.isActive,
  });

  factory DentalService.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return DentalService(
      id: id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      duration: data['duration'] as String? ?? '',
      displayOrder: (data['displayOrder'] as num?)?.toInt() ?? 0,
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'duration': duration,
      'displayOrder': displayOrder,
      'isActive': isActive,
    };
  }
}
