import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDatasource;

  AuthRepositoryImpl(this._remoteDatasource);

  @override
  Future<User?> getCurrentUser() async {
    return await _remoteDatasource.getCurrentUser();
  }

  @override
  Stream<User?> authStateChanges() {
    return _remoteDatasource.authStateChanges();
  }

  @override
  Future<User> loginWithKakao() async {
    return await _remoteDatasource.loginWithKakao();
  }

  @override
  Future<void> signOut() async {
    return await _remoteDatasource.signOut();
  }
}
