import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/user_model.dart';
import '../../../data/repositories/app_repository.dart';

@immutable
class AuthState {
  const AuthState({
    this.user,
    this.rememberMe = true,
  });

  final UserModel? user;
  final bool rememberMe;

  bool get isAuthenticated => user != null;
  bool get isGuest => user?.isGuest ?? false;
  bool get isRegisteredUser => user != null && !user!.isGuest;

  AuthState copyWith({
    UserModel? user,
    bool clearUser = false,
    bool? rememberMe,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  void setRememberMe(bool value) {
    state = state.copyWith(rememberMe: value);
  }

  /// Authenticates against [AppRepository] (backed by database/seed users).
  /// Returns `true` on success and `false` if credentials do not match.
  bool login({
    required String identifier,
    required String password,
    bool? rememberMe,
  }) {
    final authenticatedUser = ref.read(appRepositoryProvider).authenticate(
          identifier: identifier,
          password: password,
        );
    if (authenticatedUser == null) {
      return false;
    }

    state = state.copyWith(
      user: authenticatedUser,
      rememberMe: rememberMe ?? state.rememberMe,
    );
    return true;
  }

  void register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) {
    final registeredUser = ref.read(appRepositoryProvider).registerUser(
          name: name,
          phone: phone,
          email: email,
          password: password,
        );

    state = state.copyWith(user: registeredUser);
  }

  void loginAsGuest() {
    state = state.copyWith(user: UserModel.guest);
  }

  void updateProfile({
    required String name,
    required String phone,
    required String email,
  }) {
    final current = state.user;
    final updatedUser = UserModel(
      id: (current == null || current.isGuest)
          ? 'usr-${DateTime.now().millisecondsSinceEpoch}'
          : current.id,
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      isGuest: false,
    );
    state = state.copyWith(user: updatedUser);
  }

  void logout() {
    state = state.copyWith(clearUser: true);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
