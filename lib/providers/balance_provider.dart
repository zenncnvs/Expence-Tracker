import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/balance.dart';
import '../services/supabase_service.dart';
import 'supabase_provider.dart';

final balanceProvider = StateNotifierProvider<BalanceNotifier, AsyncValue<Balance?>>((ref) {
  return BalanceNotifier(ref.watch(supabaseServiceProvider));
});

class BalanceNotifier extends StateNotifier<AsyncValue<Balance?>> {
  final SupabaseService _service;

  BalanceNotifier(this._service) : super(const AsyncValue.loading()) {
    loadBalance();
  }

  Future<void> loadBalance() async {
    state = const AsyncValue.loading();
    try {
      final balance = await _service.getBalance();
      state = AsyncValue.data(balance);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> setBalance(double amount) async {
    try {
      await _service.setBalance(amount);
      await loadBalance();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateBalance(int id, double amount) async {
    try {
      await _service.updateBalance(id, amount);
      await loadBalance();
    } catch (e) {
      rethrow;
    }
  }
}