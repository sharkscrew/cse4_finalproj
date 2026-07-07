import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/dio_client.dart';
import '../models/auth/login_state.dart';
import '../providers/auth_provider.dart';

class LoginNotifier extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);

    final success =
        await ref.read(authProvider.notifier).login(username, password);

    if (success) {
      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    }

    final authError = ref.read(authProvider).error;
    state = state.copyWith(
      isLoading: false,
      error: authError ?? 'Login failed.',
    );
    return false;
  }

  void reset() {
    state = const LoginState();
  }
}

final loginProvider = NotifierProvider<LoginNotifier, LoginState>(
  LoginNotifier.new,
);
