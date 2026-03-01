class Student {
  final String id;
  final String name;
  final String busId;
  final String description;
  final bool isArrived;
  final bool isAbsent;

  const Student({
    required this.id,
    required this.name,
    required this.busId,
    required this.description,
    required this.isArrived,
    required this.isAbsent,
  });

  Student copyWith({
    String? id,
    String? name,
    String? busId,
    String? description,
    bool? isArrived,
    bool? isAbsent,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      busId: busId ?? this.busId,
      description: description ?? this.description,
      isArrived: isArrived ?? this.isArrived,
      isAbsent: isAbsent ?? this.isAbsent,
    );
  }
}
