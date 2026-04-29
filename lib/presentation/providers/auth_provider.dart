import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'subscription_provider.dart';
import 'wallet_provider.dart';
import 'merchant_provider.dart';

enum AuthStatus { unauthenticated, authenticated }

class AuthState {
  final AuthStatus status;
  final String? phone;
  AuthState({required this.status, this.phone});
}

class AuthNotifier extends StateNotifier<AuthState> {
  final SubscriptionNotifier _subNotifier;
  final WalletNotifier _walletNotifier;
  final MerchantNotifier _merchantNotifier;

  AuthNotifier(this._subNotifier, this._walletNotifier, this._merchantNotifier)
      : super(AuthState(status: AuthStatus.unauthenticated));

  Future<void> login(String phone) async {
    // Генерируем демо-данные
    _subNotifier.generateDemo();
    _walletNotifier.generateDemo();
    _merchantNotifier.generateDemo();
    state = AuthState(status: AuthStatus.authenticated, phone: phone);
  }

  void logout() {
    _subNotifier.clear();
    _walletNotifier.clear();
    _merchantNotifier.clear();
    state = AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.read(subscriptionNotifierProvider.notifier),
    ref.read(walletNotifierProvider.notifier),
    ref.read(merchantNotifierProvider.notifier),
  );
});