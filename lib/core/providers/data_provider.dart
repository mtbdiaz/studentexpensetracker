import 'package:flutter/material.dart';
import '/models/organization.dart';
import '/models/transaction.dart';
import '/models/receipt.dart';
import '/models/budget.dart';
import '/services/supabase_service.dart';

class DataProvider with ChangeNotifier {
  final SupabaseService _service = SupabaseService.instance;

  List<Organization> _organizations = [];
  List<Organization> get organizations => _organizations;

  List<Transaction> _transactions = [];
  List<Transaction> get transactions => _transactions;
  List<Transaction> get recentTransactions {
    final all = _organizations.expand((org) => org.transactions).toList();
    all.sort((a, b) => b.date.compareTo(a.date));
    return all.take(5).toList();
  }

  List<Receipt> _receipts = [];
  List<Receipt> get receipts => _receipts;

  List<Budget> _budgets = [];
  List<Budget> get budgets => _budgets;

  Map<String, dynamic>? _profile;
  Map<String, dynamic>? get profile => _profile;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  double get totalBalance {
    return _organizations.fold<double>(0.0, (sum, org) => sum + org.balance);
  }

  double get totalSystemIncome {
    return _organizations.fold<double>(0.0, (sum, org) => sum + org.totalIncome);
  }

  int get totalReceipts {
    return _organizations.fold<int>(0, (sum, org) => sum + org.transactions.where((tx) => tx.receiptUrl != null && tx.receiptUrl!.isNotEmpty).length);
  }

  Future<void> loadOrganizations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _organizations = await _service.fetchOrganizations();
    } catch (e) {
      _error = e.toString();
      _organizations = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadReceipts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _receipts = await _service.fetchReceipts();
    } catch (e) {
      _error = e.toString();
      _receipts = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadBudgets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _budgets = await _service.fetchBudgets();
    } catch (e) {
      _error = e.toString();
      _budgets = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final organizations = await _service.fetchOrganizations();
      final receipts = await _service.fetchReceipts();
      final transactions = await _service.fetchAllTransactions();

      _organizations = organizations;
      _receipts = receipts;
      _transactions = transactions;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Transaction>> loadTransactions(String orgId) async {
    try {
      return await _service.fetchTransactions(orgId);
    } catch (e) {
      debugPrint('[DataProvider] Error loading transactions for orgId=$orgId: $e');
      return [];
    }
  }

  Future<void> loadProfile(String userId) async {
    try {
      _profile = await _service.getProfile(userId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
