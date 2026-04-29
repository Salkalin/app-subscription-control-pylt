import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionData {
  final int id;
  final String type; // 'topup' или 'payment'
  final double amount;
  final DateTime date;
  final String description;
  final int? subscriptionId;

  TransactionData({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.description,
    this.subscriptionId,
  });
}

class WalletState {
  final double balance;
  final bool autoTopUpEnabled;
  final double autoTopUpThreshold;
  final double autoTopUpAmount;
  final List<TransactionData> transactions;

  WalletState({
    required this.balance,
    required this.autoTopUpEnabled,
    required this.autoTopUpThreshold,
    required this.autoTopUpAmount,
    required this.transactions,
  });

  WalletState copyWith({
    double? balance,
    bool? autoTopUpEnabled,
    double? autoTopUpThreshold,
    double? autoTopUpAmount,
    List<TransactionData>? transactions,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      autoTopUpEnabled: autoTopUpEnabled ?? this.autoTopUpEnabled,
      autoTopUpThreshold: autoTopUpThreshold ?? this.autoTopUpThreshold,
      autoTopUpAmount: autoTopUpAmount ?? this.autoTopUpAmount,
      transactions: transactions ?? this.transactions,
    );
  }
}

class WalletNotifier extends StateNotifier<WalletState> {
  WalletNotifier()
      : super(WalletState(
    balance: 0,
    autoTopUpEnabled: false,
    autoTopUpThreshold: 1000,
    autoTopUpAmount: 5000,
    transactions: [],
  ));

  void generateDemo() {
    state = WalletState(
      balance: 15000,
      autoTopUpEnabled: false,
      autoTopUpThreshold: 1000,
      autoTopUpAmount: 5000,
      transactions: [
        TransactionData(id: 1, type: 'topup', amount: 5000, date: DateTime.now().subtract(const Duration(days: 10)), description: 'Пополнение'),
        TransactionData(id: 2, type: 'payment', amount: 799, date: DateTime.now().subtract(const Duration(days: 5)), description: 'Netflix', subscriptionId: 1),
      ],
    );
  }

  void topUp(double amount) {
    if (amount <= 0) return;
    final newTransactions = [
      ...state.transactions,
      TransactionData(
        id: _nextId(),
        type: 'topup',
        amount: amount,
        date: DateTime.now(),
        description: 'Пополнение',
      ),
    ];
    state = state.copyWith(
      balance: state.balance + amount,
      transactions: newTransactions,
    );
  }

  bool deduct(double amount, String description, {int? subscriptionId}) {
    if (state.balance < amount) return false;
    final newTransactions = [
      ...state.transactions,
      TransactionData(
        id: _nextId(),
        type: 'payment',
        amount: amount,
        date: DateTime.now(),
        description: description,
        subscriptionId: subscriptionId,
      ),
    ];
    state = state.copyWith(
      balance: state.balance - amount,
      transactions: newTransactions,
    );
    return true;
  }

  void clear() {
    state = WalletState(balance: 0, autoTopUpEnabled: false, autoTopUpThreshold: 1000, autoTopUpAmount: 5000, transactions: []);
  }

  void updateAutoTopUp({bool? enabled, double? threshold, double? amount}) {
    state = state.copyWith(
      autoTopUpEnabled: enabled ?? state.autoTopUpEnabled,
      autoTopUpThreshold: threshold ?? state.autoTopUpThreshold,
      autoTopUpAmount: amount ?? state.autoTopUpAmount,
    );
  }

  int _nextId() => state.transactions.isEmpty ? 1 : state.transactions.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1;
}

final walletNotifierProvider = StateNotifierProvider<WalletNotifier, WalletState>((ref) => WalletNotifier());

// Селекторы
final walletBalanceProvider = Provider<double>((ref) => ref.watch(walletNotifierProvider).balance);

final filteredTransactionsProvider = Provider.family<List<TransactionData>, String>((ref, period) {
  final all = ref.watch(walletNotifierProvider).transactions;
  final now = DateTime.now();
  DateTime start;
  switch (period) {
    case 'month':
      start = DateTime(now.year, now.month, 1);
      break;
    case 'quarter':
      final quarterStartMonth = ((now.month - 1) ~/ 3) * 3 + 1;
      start = DateTime(now.year, quarterStartMonth, 1);
      break;
    case 'year':
      start = DateTime(now.year, 1, 1);
      break;
    default:
      start = DateTime(now.year, now.month, 1);
  }
  return all.where((t) => t.date.isAfter(start.subtract(const Duration(days: 1)))).toList();
});