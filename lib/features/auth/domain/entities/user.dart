class User{
  final String id;
  final String name;
  final String email;

  const User({
    required this.id,
    required this.name,
    required this.email,
  });

  bool get isAdmin => id == 'admin';

  String getDisplayName() => name.isEmpty ? email : name;
}