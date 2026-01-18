import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/expense.dart';
import '../models/category.dart';
import '../models/balance.dart';

class SupabaseService {
  final _supabase = Supabase.instance.client;

  // Get all categories
  Future<List<Category>> getCategories() async {
    try {
      final response = await _supabase
          .from('categories')
          .select()
          .order('name');
      
      return (response as List)
          .map((json) => Category.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  // Get all expenses with category
  Future<List<Expense>> getExpenses() async {
    try {
      final response = await _supabase
          .from('expenses')
          .select('*, categories(*)')
          .order('date', ascending: false);
      
      return (response as List)
          .map((json) => Expense.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load expenses: $e');
    }
  }

  // Create expense
  Future<void> createExpense(Expense expense) async {
    try {
      await _supabase
          .from('expenses')
          .insert(expense.toJson());
    } catch (e) {
      throw Exception('Failed to create expense: $e');
    }
  }

  // Update expense
  Future<void> updateExpense(int id, Expense expense) async {
    try {
      await _supabase
          .from('expenses')
          .update(expense.toJson())
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  // Delete expense
  Future<void> deleteExpense(int id) async {
    try {
      await _supabase
          .from('expenses')
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  // Get balance
  Future<Balance?> getBalance() async {
    try {
      final response = await _supabase
          .from('balance')
          .select()
          .order('created_at', ascending: false)
          .limit(1);
      
      if (response.isEmpty) return null;
      return Balance.fromJson(response.first);
    } catch (e) {
      throw Exception('Failed to load balance: $e');
    }
  }

  // Set balance
  Future<void> setBalance(double amount) async {
    try {
      await _supabase
          .from('balance')
          .insert({'initial_balance': amount});
    } catch (e) {
      throw Exception('Failed to set balance: $e');
    }
  }

  // Update balance
  Future<void> updateBalance(int id, double amount) async {
    try {
      await _supabase
          .from('balance')
          .update({'initial_balance': amount})
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to update balance: $e');
    }
  }
}