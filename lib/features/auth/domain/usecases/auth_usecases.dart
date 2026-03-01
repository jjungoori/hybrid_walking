import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginWithKakaoUseCase {
  final AuthRepository _repository;

  LoginWithKakaoUseCase(this._repository);

  Future<User> call() async {
    return await _repository.loginWithKakao();
  }
}

class LogoutUseCase {
  final AuthRepository _repository;

  LogoutUseCase(this._repository);

  Future<void> call() async {
    return await _repository.signOut();
  }
}

class CurrentUserUseCase {
  final AuthRepository _repository;

  CurrentUserUseCase(this._repository);

  Future<User?> call() async {
    return await _repository.getCurrentUser();
  }
}

class AuthStateChangesUseCase {
  final AuthRepository _repository;

  AuthStateChangesUseCase(this._repository);

  Stream<User?> call() {
    return _repository.authStateChanges();
  }
}
