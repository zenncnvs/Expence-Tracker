import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense.dart';
import '../models/category.dart';
import 'supabase_provider.dart';

// Categories provider
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getCategories();
});

// Expenses provider
final expensesProvider =
    StateNotifierProvider<ExpensesNotifier, AsyncValue<List<Expense>>>((ref) {
      return ExpensesNotifier(ref.watch(supabaseServiceProvider));
    });

class ExpensesNotifier extends StateNotifier<AsyncValue<List<Expense>>> {
  final dynamic _service;

  ExpensesNotifier(this._service) : super(const AsyncValue.loading()) {
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    state = const AsyncValue.loading();
    try {
      final expenses = await _service.getExpenses() as List<Expense>;
      state = AsyncValue.data(expenses);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addExpense(Expense expense) async {
    try {
      await _service.createExpense(expense);
      await loadExpenses();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateExpense(int id, Expense expense) async {
    try {
      await _service.updateExpense(id, expense);
      await loadExpenses();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteExpense(int id) async {
    try {
      await _service.deleteExpense(id);
      await loadExpenses();
    } catch (e) {
      rethrow;
    }
  }
}
