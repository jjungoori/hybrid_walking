import '../../domain/entities/student.dart';

class StudentModel extends Student {
  const StudentModel({
    required super.id,
    required super.name,
    required super.busId,
    required super.description,
    required super.isArrived,
    required super.isAbsent,
  });

  factory StudentModel.fromFirestore(String id, Map<String, dynamic> data) {
    return StudentModel(
      id: id,
      name: data['name'] as String? ?? '',
      busId: data['busId'] as String? ?? '',
      description: data['description'] as String? ?? 'No description',
      isArrived: data['isArrived'] as bool? ?? false,
      isAbsent: data['isAbsent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'busId': busId,
      'description': description,
      'isArrived': isArrived,
      'isAbsent': isAbsent,
    };
  }
}
