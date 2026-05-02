import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../models/category.dart';
import '../models/budget.dart';
import '../models/assets.dart';
import '../models/liabilities.dart';
import '../models/note.dart';
import '../models/goal.dart';
import '../services/database_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:google_sign_in/google_sign_in.dart';
import '../services/notification_service.dart';
import '../utils/formatters.dart';

class FinanceProvider extends ChangeNotifier {
  String dbName = 'finance.db';

  final List<Transaction> transactions = [];
  final List<Category> categories = [];
  final List<Budget> budgets = [];
  final List<Asset> assets = [];
  final List<Liability> liabilities = [];
  final List<Note> notes = [];
  final List<Goal> goals = [];

  bool isLoading = false;

  FinanceProvider() {
    _loadDefaults();
  }

  Future<void> loadData() async {
    isLoading = true;
    notifyListeners();

    transactions.clear();
    categories.clear();
    budgets.clear();
    assets.clear();
    liabilities.clear();
    notes.clear();
    goals.clear();

    transactions.addAll(await DatabaseService.getTransactions());
    categories.addAll(await DatabaseService.getCategories());
    budgets.addAll(await DatabaseService.getBudgets());
    assets.addAll(await DatabaseService.getAssets());
    liabilities.addAll(await DatabaseService.getLiabilities());
    notes.addAll(await DatabaseService.getNotes());
    goals.addAll(await DatabaseService.getGoals());

    if (categories.isEmpty) {
      _loadDefaults();
      for (final cat in categories) {
        await DatabaseService.insertCategory(cat);
      }
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> switchDatabase(String name) async {
    dbName = name;
    await DatabaseService.switchDatabase(name);
    await loadData();
  }

  double get totalIncome =>
      transactions.where((t) => t.isIncome).fold(0.0, (total, t) => total + t.amount);

  double get totalExpense =>
      transactions.where((t) => !t.isIncome).fold(0.0, (total, t) => total + t.amount);

  double get netWorth => totalIncome - totalExpense;

  Map<String, double> get categoryExpenses {
    final Map<String, double> result = {};
    for (final transaction in transactions) {
      if (!transaction.isIncome) {
        result[transaction.category] =
            (result[transaction.category] ?? 0) + transaction.amount;
      }
    }
    return result;
  }

  // ========== TRANSACTIONS ==========
  Future<void> addTransaction(Transaction transaction) async {
    await DatabaseService.insertTransaction(transaction);
    transactions.add(transaction);
    notifyListeners();
    // Check budget alerts after adding a new expense
    if (!transaction.isIncome) {
      await _checkBudgetAlerts();
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await DatabaseService.updateTransaction(transaction);
    final index = transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      transactions[index] = transaction;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(String id) async {
    await DatabaseService.deleteTransaction(id);
    transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // ========== CATEGORIES ==========
  Future<void> addCategory(Category category) async {
    await DatabaseService.insertCategory(category);
    categories.add(category);
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    await DatabaseService.deleteCategory(id);
    categories.removeWhere((category) => category.id == id);
    notifyListeners();
  }

  // ========== BUDGETS ==========
  Future<void> addBudget(Budget budget) async {
    await DatabaseService.insertBudget(budget);
    budgets.add(budget);
    notifyListeners();
  }

  Future<void> deleteBudget(String id) async {
    await DatabaseService.deleteBudget(id);
    budgets.removeWhere((budget) => budget.id == id);
    notifyListeners();
  }

  // ========== BUDGET ALERT LOGIC ==========
  double getBudgetUsagePercent(Budget budget) {
    final now = DateTime.now();
    if (now.isBefore(budget.startDate) || now.isAfter(budget.endDate)) return 0;
    
    final catMatches = categories.where((c) => c.id == budget.categoryId);
    final catName = catMatches.isNotEmpty ? catMatches.first.name : budget.categoryId;

    final spent = transactions
        .where((t) => !t.isIncome && t.category == catName &&
            t.date.isAfter(budget.startDate.subtract(const Duration(seconds: 1))) &&
            t.date.isBefore(budget.endDate.add(const Duration(days: 1))))
        .fold(0.0, (acc, t) => acc + t.amount);
    return budget.amount > 0 ? (spent / budget.amount) * 100 : 0;
  }

  double getBudgetUsedAmount(Budget budget) {
    final now = DateTime.now();
    if (now.isBefore(budget.startDate) || now.isAfter(budget.endDate)) return 0;
    
    final catMatches = categories.where((c) => c.id == budget.categoryId);
    final catName = catMatches.isNotEmpty ? catMatches.first.name : budget.categoryId;

    return transactions
        .where((t) => !t.isIncome && t.category == catName &&
            t.date.isAfter(budget.startDate.subtract(const Duration(seconds: 1))) &&
            t.date.isBefore(budget.endDate.add(const Duration(days: 1))))
        .fold(0.0, (acc, t) => acc + t.amount);
  }

  /// Returns list of budgets that are at 80%+ usage and currently active
  List<Budget> get alertBudgets {
    final now = DateTime.now();
    return budgets.where((b) {
      if (now.isBefore(b.startDate) || now.isAfter(b.endDate)) return false;
      return getBudgetUsagePercent(b) >= 80;
    }).toList();
  }

  Future<void> _checkBudgetAlerts() async {
    for (final budget in alertBudgets) {
      final percentage = getBudgetUsagePercent(budget);
      final used = getBudgetUsedAmount(budget);
      final categoryName = categories
          .firstWhere((c) => c.id == budget.categoryId,
              orElse: () => Category(id: '', name: budget.categoryId, parentId: null, icon: '📦', color: '#000000'))
          .name;
      await NotificationService.showBudgetWarning(
        id: budget.categoryId.hashCode,
        categoryName: categoryName,
        percentage: percentage,
        usedAmount: formatCurrency(used),
        totalAmount: formatCurrency(budget.amount),
      );
    }
  }

  // ========== ASSETS ==========
  Future<void> addAsset(Asset asset) async {
    await DatabaseService.insertAsset(asset);
    assets.add(asset);
    notifyListeners();
  }

  Future<void> updateAsset(Asset asset) async {
    await DatabaseService.updateAsset(asset);
    final index = assets.indexWhere((a) => a.id == asset.id);
    if (index != -1) {
      assets[index] = asset;
      notifyListeners();
    }
  }

  Future<void> deleteAsset(String id) async {
    await DatabaseService.deleteAsset(id);
    assets.removeWhere((asset) => asset.id == id);
    notifyListeners();
  }

  // ========== LIABILITIES ==========
  Future<void> addLiability(Liability liability) async {
    await DatabaseService.insertLiability(liability);
    liabilities.add(liability);
    notifyListeners();
  }

  Future<void> updateLiability(Liability liability) async {
    await DatabaseService.updateLiability(liability);
    final index = liabilities.indexWhere((l) => l.id == liability.id);
    if (index != -1) {
      liabilities[index] = liability;
      notifyListeners();
    }
  }

  Future<void> deleteLiability(String id) async {
    await DatabaseService.deleteLiability(id);
    liabilities.removeWhere((liability) => liability.id == id);
    notifyListeners();
  }

  // ========== NOTES ==========
  Future<void> addNote(Note note) async {
    await DatabaseService.insertNote(note);
    notes.add(note);
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    await DatabaseService.updateNote(note);
    final index = notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      notes[index] = note;
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    await DatabaseService.deleteNote(id);
    notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  // ========== GOALS ==========
  Future<void> addGoal(Goal goal) async {
    await DatabaseService.insertGoal(goal);
    goals.add(goal);
    notifyListeners();
  }

  Future<void> updateGoal(Goal goal) async {
    await DatabaseService.updateGoal(goal);
    final index = goals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      goals[index] = goal;
      notifyListeners();
    }
  }

  Future<void> deleteGoal(String id) async {
    await DatabaseService.deleteGoal(id);
    goals.removeWhere((g) => g.id == id);
    notifyListeners();
  }

  // ========== CLOUD SYNC ==========
  Future<void> syncWithCloud() async {
    isLoading = true;
    notifyListeners();

    try {
      // 1. Google Sign-In
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) throw Exception("Batal Login Google");

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) throw Exception("Gagal login ke Cloud");

      final userId = user.uid;
      final firestore = FirebaseFirestore.instance;

      // 2. Sync Transactions
      final txBatch = firestore.batch();
      for (var tx in transactions) {
        txBatch.set(firestore.collection('users').doc(userId).collection('transactions').doc(tx.id), tx.toMap());
      }

      // 3. Sync Goals
      for (var goal in goals) {
        txBatch.set(firestore.collection('users').doc(userId).collection('goals').doc(goal.id), goal.toMap());
      }

      // 4. Sync Budgets
      for (var budget in budgets) {
        txBatch.set(firestore.collection('users').doc(userId).collection('budgets').doc(budget.id), budget.toMap());
      }

      await txBatch.commit();
    } catch (e) {
      debugPrint("Sync Error: $e");
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _loadDefaults() {
    categories.clear();
    categories.addAll([
      // Pengeluaran
      Category(id: '1', name: 'Belanja Barang/Jasa', icon: 'shopping_cart', color: '#7C3AED', isIncome: false),
      Category(id: '2', name: 'Gaji & Upah', icon: 'people', color: '#0EA5E9', isIncome: false),
      Category(id: '3', name: 'Lain-lain', icon: 'more_horiz', color: '#64748B', isIncome: false),
      Category(id: '4', name: 'Sosial', icon: 'volunteer_activism', color: '#10B981', isIncome: false),
      Category(id: '5', name: 'Tagihan', icon: 'bolt', color: '#F59E0B', isIncome: false),
      Category(id: '6', name: 'Transport', icon: 'local_shipping', color: '#F472B6', isIncome: false),
      // Pemasukan
      Category(id: '7', name: 'Gaji', icon: 'account_balance', color: '#10B981', isIncome: true),
      Category(id: '8', name: 'Penjualan', icon: 'storefront', color: '#0EA5E9', isIncome: true),
      Category(id: '9', name: 'Investasi', icon: 'trending_up', color: '#7C3AED', isIncome: true),
      Category(id: '10', name: 'Bonus', icon: 'card_giftcard', color: '#F59E0B', isIncome: true),
      Category(id: '11', name: 'Lainnya', icon: 'more_horiz', color: '#64748B', isIncome: true),
    ]);
  }
}
