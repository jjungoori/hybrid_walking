import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> getCurrentUser();
  Stream<User?> authStateChanges();
  Future<User> loginWithKakao();
  Future<void> signOut();
}
