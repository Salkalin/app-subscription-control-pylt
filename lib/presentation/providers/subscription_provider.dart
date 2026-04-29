import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/date_utils.dart' as utils;

class SubscriptionData {
  final int id;
  final String name;
  final String category;
  final double amount;
  final String period; // 'monthly', 'yearly'
  final DateTime nextPaymentDate;
  final bool isActive;

  SubscriptionData({
    required this.id,
    required this.name,
    required this.category,
    required this.amount,
    required this.period,
    required this.nextPaymentDate,
    this.isActive = true,
  });

  String get iconLetter => name.isNotEmpty ? name[0].toUpperCase() : '?';

  SubscriptionData copyWith({
    int? id,
    String? name,
    String? category,
    double? amount,
    String? period,
    DateTime? nextPaymentDate,
    bool? isActive,
  }) {
    return SubscriptionData(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      period: period ?? this.period,
      nextPaymentDate: nextPaymentDate ?? this.nextPaymentDate,
      isActive: isActive ?? this.isActive,
    );
  }
}

class SubscriptionState {
  final List<SubscriptionData> subscriptions;
  SubscriptionState(this.subscriptions);
}

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  SubscriptionNotifier() : super(SubscriptionState([]));

  void generateDemo() {
    final demo = [
      SubscriptionData(id: 1, name: 'Netflix', category: 'Видео', amount: 799, period: 'monthly', nextPaymentDate: DateTime.now().add(const Duration(days: 5))),
      SubscriptionData(id: 2, name: 'Spotify', category: 'Музыка', amount: 169, period: 'monthly', nextPaymentDate: DateTime.now().add(const Duration(days: 2))),
      SubscriptionData(id: 3, name: 'Яндекс.Плюс', category: 'Прочее', amount: 299, period: 'monthly', nextPaymentDate: DateTime.now().add(const Duration(days: 12))),
      SubscriptionData(id: 4, name: 'iCloud 50GB', category: 'Хранение', amount: 59, period: 'monthly', nextPaymentDate: DateTime.now().add(const Duration(days: 20))),
    ];
    state = SubscriptionState(demo);
  }

  void add(SubscriptionData sub) {
    final newList = [...state.subscriptions, sub.copyWith(id: _nextId())];
    state = SubscriptionState(newList);
  }

  void update(SubscriptionData updated) {
    final newList = state.subscriptions.map((s) => s.id == updated.id ? updated : s).toList();
    state = SubscriptionState(newList);
  }

  void delete(int id) {
    final newList = state.subscriptions.where((s) => s.id != id).toList();
    state = SubscriptionState(newList);
  }

  void markAsPaid(int id) {
    final sub = state.subscriptions.firstWhere((s) => s.id == id);
    final newDate = utils.nextPaymentDateFromPeriod(sub.period, sub.nextPaymentDate);
    update(sub.copyWith(nextPaymentDate: newDate));
  }

  void clear() => state = SubscriptionState([]);

  int _nextId() => state.subscriptions.isEmpty ? 1 : state.subscriptions.map((s) => s.id).reduce((a, b) => a > b ? a : b) + 1;
}

final subscriptionNotifierProvider = StateNotifierProvider<SubscriptionNotifier, SubscriptionState>((ref) => SubscriptionNotifier());

// Удобные селекторы
final activeSubscriptionsProvider = Provider<List<SubscriptionData>>((ref) {
  return ref.watch(subscriptionNotifierProvider).subscriptions.where((s) => s.isActive).toList();
});

final archivedSubscriptionsProvider = Provider<List<SubscriptionData>>((ref) {
  return ref.watch(subscriptionNotifierProvider).subscriptions.where((s) => !s.isActive).toList();
});

final subscriptionByIdProvider = Provider.family<SubscriptionData?, int>((ref, id) {
  return ref.watch(subscriptionNotifierProvider).subscriptions.firstWhere((s) => s.id == id, orElse: () => throw Exception('Not found'));
});

final monthlyCostProvider = Provider<double>((ref) {
  final active = ref.watch(activeSubscriptionsProvider);
  double total = 0;
  for (final s in active) {
    if (s.period == 'monthly') {
      total += s.amount;
    } else if (s.period == 'yearly') {
      total += s.amount / 12;
    } else {
      total += s.amount;
    }
  }
  return total;
});

final yearlyCostProvider = Provider<double>((ref) => ref.watch(monthlyCostProvider) * 12);

final averageCheckProvider = Provider<double>((ref) {
  final active = ref.watch(activeSubscriptionsProvider);
  if (active.isEmpty) return 0;
  return active.fold<double>(0, (sum, s) => sum + s.amount) / active.length;
});

final nextPaymentDateProvider = Provider<DateTime?>((ref) {
  final active = ref.watch(activeSubscriptionsProvider);
  if (active.isEmpty) return null;
  return active.map((s) => s.nextPaymentDate).reduce((a, b) => a.isBefore(b) ? a : b);
});

final upcomingSubscriptionsProvider = Provider.family<List<SubscriptionData>, int>((ref, limit) {
  final active = ref.watch(activeSubscriptionsProvider).toList()
    ..sort((a, b) => a.nextPaymentDate.compareTo(b.nextPaymentDate));
  return active.take(limit).toList();
});

final categoryBreakdownProvider = Provider<Map<String, double>>((ref) {
  final active = ref.watch(activeSubscriptionsProvider);
  final map = <String, double>{};
  for (final s in active) {
    map[s.category] = (map[s.category] ?? 0) + s.amount;
  }
  return map;
});