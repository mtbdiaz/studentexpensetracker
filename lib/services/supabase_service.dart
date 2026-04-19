import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '/models/organization.dart';
import '/models/transaction.dart';
import '/models/receipt.dart';
import '/models/budget.dart';

class SupabaseService {
  static final SupabaseService instance = SupabaseService._internal();
  SupabaseService._internal();

  final SupabaseClient _client = Supabase.instance.client;

  // Fetch Organizations - using your actual table name 'orgs'
  Future<List<Organization>> fetchOrganizations() async {
    debugPrint('[SupabaseService] fetchOrganizations: SELECT * FROM orgs WITH budgets, transactions ORDER BY name ASC');
    final response = await _client
        .from('orgs')
        .select('*, budgets(*), transactions(*)')
        .order('name', ascending: true);
    debugPrint('[SupabaseService] fetchOrganizations raw response: $response');

    var organizations = (response as List<dynamic>)
        .map((json) => Organization.fromJson(json))
        .toList();

    // Fetch receipts for all transactions
    if (organizations.isNotEmpty) {
      final allTransactionIds = organizations
          .expand((org) => org.transactions.map((tx) => tx.id))
          .toList();

      if (allTransactionIds.isNotEmpty) {
        debugPrint('[SupabaseService] fetchOrganizations fetching receipts for ${allTransactionIds.length} transactions');
        try {
          final receiptResponse = await _client
              .from('receipts')
              .select()
              .inFilter('transaction_id', allTransactionIds);

          debugPrint('[SupabaseService] fetchOrganizations receipt response: $receiptResponse');

          final receiptMap = <String, String>{};
          for (final receipt in receiptResponse) {
            receiptMap[receipt['transaction_id'].toString()] = receipt['image_url'] as String;
          }

          // Update organizations with receipt URLs
          organizations = organizations.map((org) {
            final updatedTransactions = org.transactions.map((tx) {
              return Transaction(
                id: tx.id,
                orgId: tx.orgId,
                title: tx.title,
                amount: tx.amount,
                type: tx.type,
                date: tx.date,
                receiptUrl: receiptMap[tx.id] ?? tx.receiptUrl,
              );
            }).toList();

            return Organization(
              id: org.id,
              name: org.name,
              description: org.description,
              logoUrl: org.logoUrl,
              budgets: org.budgets,
              transactions: updatedTransactions,
              totalBudget: org.totalBudget,
              totalIncome: org.totalIncome,
              totalExpenses: org.totalExpenses,
              balance: org.balance,
            );
          }).toList();
        } catch (e) {
          debugPrint('[SupabaseService] fetchOrganizations receipt fetch failed: $e');
        }
      }
    }

    return organizations;
  }

  // Fetch Transactions for a specific organization
  Future<List<Transaction>> fetchTransactions(String organizationId) async {
    debugPrint('[SupabaseService] fetchTransactions: org_id=$organizationId');
    // Try transaction_date first, fallback to created_at if column doesn't exist
    dynamic response;
    try {
      response = await _client
          .from('transactions')
          .select()
          .eq('org_id', organizationId)           // Using your actual column name
          .order('transaction_date', ascending: false);
    } catch (error) {
      debugPrint('[SupabaseService] fetchTransactions fallback ordering: $error');
      response = await _client
          .from('transactions')
          .select()
          .eq('org_id', organizationId)
          .order('created_at', ascending: false);
    }

    debugPrint('[SupabaseService] fetchTransactions raw response: $response');

    final transactions = (response as List<dynamic>)
        .map((json) => Transaction.fromJson(json))
        .toList();

    if (transactions.isEmpty) {
      return transactions;
    }

    // Fetch associated receipts
    final ids = transactions.map((tx) => tx.id).toList();
    debugPrint('[SupabaseService] fetchTransactions matching receipts for ids: $ids');
    final receiptResponse = await _client
        .from('receipts')
        .select()
        .filter('transaction_id', 'in', '(${ids.join(',')})');

    debugPrint('[SupabaseService] fetchTransactions receipt raw response: $receiptResponse');

    final receiptList = (receiptResponse as List<dynamic>)
        .map((json) => Receipt.fromJson(json))
        .toList();

    final receiptMap = {
      for (var r in receiptList) r.transactionId: r.imageUrl,
    };

    return transactions.map((tx) {
      return Transaction(
        id: tx.id,
        orgId: tx.orgId,
        title: tx.title,
        amount: tx.amount,
        type: tx.type,
        date: tx.date,
        receiptUrl: receiptMap[tx.id],
      );
    }).toList();
  }

  // Fetch all transactions for dashboard
  Future<List<Transaction>> fetchAllTransactions() async {
    debugPrint('[SupabaseService] fetchAllTransactions: SELECT * FROM transactions ORDER BY transaction_date DESC');
    dynamic response;
    try {
      response = await _client
          .from('transactions')
          .select()
          .order('transaction_date', ascending: false);
    } catch (error) {
      debugPrint('[SupabaseService] fetchAllTransactions fallback ordering: $error');
      response = await _client
          .from('transactions')
          .select()
          .order('created_at', ascending: false);
    }
    debugPrint('[SupabaseService] fetchAllTransactions raw response: $response');

    return (response as List<dynamic>)
        .map((json) => Transaction.fromJson(json))
        .toList();
  }

  // Keep these for future use (read-only)
  Future<List<Receipt>> fetchReceipts() async {
    debugPrint('[SupabaseService] fetchReceipts: SELECT * FROM receipts ORDER BY created_at DESC');
    final response = await _client
        .from('receipts')
        .select()
        .order('created_at', ascending: false);
    debugPrint('[SupabaseService] fetchReceipts raw response: $response');

    return (response as List<dynamic>)
        .map((json) => Receipt.fromJson(json))
        .toList();
  }

  Future<List<Budget>> fetchBudgets() async {
    debugPrint('[SupabaseService] fetchBudgets: SELECT * FROM budgets ORDER BY academic_year DESC');
    final response = await _client
        .from('budgets')
        .select()
        .order('academic_year', ascending: false);
    debugPrint('[SupabaseService] fetchBudgets raw response: $response');

    return (response as List<dynamic>)
        .map((json) => Budget.fromJson(json))
        .toList();
  }

  Future<Map<String, dynamic>> getProfile(String userId) async {
    debugPrint('[SupabaseService] getProfile: SELECT * FROM profiles WHERE id=$userId');
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    debugPrint('[SupabaseService] getProfile raw response: $response');
    return response;
  }
}