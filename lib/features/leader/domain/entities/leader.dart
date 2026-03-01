class BusReference {
  final String id;
  final int index;

  const BusReference({
    required this.id,
    required this.index,
  });
}

class Leader {
  final String id;
  final String name;
  final String email;
  final List<BusReference> buses;

  const Leader({
    required this.id,
    required this.name,
    required this.email,
    required this.buses,
  });
}
