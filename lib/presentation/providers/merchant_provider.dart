import 'package:flutter_riverpod/flutter_riverpod.dart';

class MerchantData {
  final int id;
  final String name;
  final String description;
  final double price;
  final String period;
  final int subscriberCount;
  final double earned;

  MerchantData({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.period,
    required this.subscriberCount,
    required this.earned,
  });

  MerchantData copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? period,
    int? subscriberCount,
    double? earned,
  }) {
    return MerchantData(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      period: period ?? this.period,
      subscriberCount: subscriberCount ?? this.subscriberCount,
      earned: earned ?? this.earned,
    );
  }
}

class MerchantState {
  final List<MerchantData> merchants;
  MerchantState(this.merchants);
}

class MerchantNotifier extends StateNotifier<MerchantState> {
  MerchantNotifier() : super(MerchantState([]));

  void generateDemo() {
    state = MerchantState([
      MerchantData(
        id: 1,
        name: 'Мой курс по Flutter',
        description: 'Ежемесячная подписка на курс',
        price: 990,
        period: 'monthly',
        subscriberCount: 12,
        earned: 11880,
      ),
    ]);
  }

  void add(MerchantData merchant) {
    final newList = [...state.merchants, merchant.copyWith(id: _nextId())];
    state = MerchantState(newList);
  }

  void withdraw(int merchantId) {
    final updated = state.merchants.map((m) {
      if (m.id == merchantId && m.earned >= 100) {
        return m.copyWith(earned: 0);
      }
      return m;
    }).toList();
    state = MerchantState(updated);
  }

  void clear() => state = MerchantState([]);

  int _nextId() => state.merchants.isEmpty ? 1 : state.merchants.map((m) => m.id).reduce((a, b) => a > b ? a : b) + 1;
}

final merchantNotifierProvider = StateNotifierProvider<MerchantNotifier, MerchantState>((ref) => MerchantNotifier());

final merchantsProvider = Provider<List<MerchantData>>((ref) {
  return ref.watch(merchantNotifierProvider).merchants;
});