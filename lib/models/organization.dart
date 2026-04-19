import 'package:flutter/foundation.dart';
import '/models/budget.dart';
import '/models/transaction.dart';

class Organization {
  final String id;
  final String name;
  final String? description;
  final String? logoUrl;
  final List<Budget> budgets;
  final List<Transaction> transactions;
  final double totalBudget;
  final double totalIncome;
  final double totalExpenses;
  final double balance;

  Organization({
    required this.id,
    required this.name,
    this.description,
    this.logoUrl,
    required this.budgets,
    required this.transactions,
    required this.totalBudget,
    required this.totalIncome,
    required this.totalExpenses,
    required this.balance,
  });

  factory Organization.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawName = json['name'] ?? json['org_name'] ?? json['organization_name'];

    final budgetsJson = json['budgets'] as List<dynamic>? ?? [];
    final transactionsJson = json['transactions'] as List<dynamic>? ?? [];

    final budgetList = budgetsJson
        .map((item) => Budget.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();

    final transactionList = transactionsJson
        .map((item) => Transaction.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();

    // Debug logging for budgets
    debugPrint('[Organization.fromJson] $rawName: Found ${budgetList.length} budgets');
    for (final budget in budgetList) {
      debugPrint('[Organization.fromJson] Budget: ${budget.academicYear} - ₱${budget.amount}');
    }
    final totalBudget = budgetList.fold<double>(0.0, (sum, budget) => sum + budget.amount);
    debugPrint('[Organization.fromJson] $rawName: Total Budget = ₱$totalBudget');
    
    double totalIncome = 0.0;
    double totalExpenses = 0.0;
    
    for (final tx in transactionList) {
      if (tx.type.toLowerCase() == 'income') {
        totalIncome += tx.amount;
      } else {
        totalExpenses += tx.amount;
      }
    }
    
    // Correct formula: Remaining = Budget + Income - Expenses
    final remainingBalance = totalBudget + totalIncome - totalExpenses;

    return Organization(
      id: rawId?.toString() ?? '',
      name: rawName?.toString() ?? 'Organization',
      description: json['description']?.toString(),
      logoUrl: json['logo_url']?.toString(),
      budgets: budgetList,
      transactions: transactionList,
      totalBudget: totalBudget,
      totalIncome: totalIncome,
      totalExpenses: totalExpenses,
      balance: remainingBalance,
    );
  }
}