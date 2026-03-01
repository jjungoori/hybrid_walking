import '../../domain/entities/bus.dart';

class BusModel extends Bus {
  const BusModel({
    required super.id,
    required super.name,
    required super.description,
    required super.leaders,
    required super.ownerId,
  });

  factory BusModel.fromFirestore(String id, Map<String, dynamic> data) {
    return BusModel(
      id: id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      leaders: (data['leaders'] as List<dynamic>? ?? []).cast<String>(),
      ownerId: data['ownerId'] as String? ?? '',
    );
  }
}
