import '../../domain/entities/leader.dart';

class LeaderModel extends Leader {
  const LeaderModel({
    required super.id,
    required super.name,
    required super.email,
    required super.buses,
  });

  factory LeaderModel.fromFirestore(String id, Map<String, dynamic> data) {
    final busesData = (data['buses'] as List<dynamic>? ?? [])
        .map((bus) => BusReference(
              id: bus['id'] as String,
              index: bus['index'] as int? ?? 0,
            ))
        .toList();

    return LeaderModel(
      id: id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      buses: busesData,
    );
  }
}
