import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/di/service_locator.dart';
import '../../domain/entities/user.dart';

class AuthActionState {
  final bool isLoading;
  final String? error;

  const AuthActionState({
    this.isLoading = false,
    this.error,
  });

  AuthActionState copyWith({
    bool? isLoading,
    String? error,
  }) {
    return AuthActionState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthActionNotifier extends StateNotifier<AuthActionState> {
  final Ref _ref;

  AuthActionNotifier(this._ref) : super(const AuthActionState());

  Future<void> loginWithKakao() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final useCase = _ref.read(loginWithKakaoUseCaseProvider);
      await useCase.call();
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final useCase = _ref.read(logoutUseCaseProvider);
      await useCase.call();
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final authActionProvider = StateNotifierProvider<AuthActionNotifier, AuthActionState>((ref) {
  return AuthActionNotifier(ref);
});

final authStateProvider = StreamProvider<User?>((ref) {
  final useCase = ref.watch(authStateUseCaseProvider);
  return useCase.call();
});
