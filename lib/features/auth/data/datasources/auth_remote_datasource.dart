import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel?> getCurrentUser();
  Stream<UserModel?> authStateChanges();
  Future<UserModel> loginWithKakao();
  Future<void> signOut();
}
