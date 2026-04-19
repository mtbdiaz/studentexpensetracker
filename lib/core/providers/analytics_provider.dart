import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '/models/organization.dart';
import '/models/transaction.dart';

class AnalyticsProvider with ChangeNotifier {
  List<Transaction> _resolveTransactions(
    List<Organization> organizations, {
    List<Transaction>? transactions,
  }) {
    if (transactions != null && transactions.isNotEmpty) {
      return transactions;
    }
    return organizations.expand((org) => org.transactions).toList();
  }

  bool _isIncomeType(String type) {
    final normalized = type.trim().toLowerCase();
    return normalized == 'income' ||
        normalized == 'revenue' ||
        normalized == 'credit' ||
        normalized == 'deposit' ||
        normalized == 'inflow';
  }

  bool _isExpenseType(String type) {
    final normalized = type.trim().toLowerCase();
    return normalized == 'expense' ||
        normalized == 'expenditure' ||
        normalized == 'debit' ||
        normalized == 'cost' ||
        normalized == 'payment' ||
        normalized == 'outflow';
  }

  bool _belongsToMonth(DateTime date, DateTime monthDate) {
    return date.year == monthDate.year && date.month == monthDate.month;
  }

  /// Generates monthly income data for sparklines (last 3 months)
  List<FlSpot> generateMonthlyIncomeSpots(
    List<Organization> organizations, {
    List<Transaction>? transactions,
  }) {
    final now = DateTime.now();
    const monthsWindow = 3;
    final spots = <FlSpot>[];
    final sourceTransactions = _resolveTransactions(
      organizations,
      transactions: transactions,
    );

    for (int i = monthsWindow - 1; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      double monthlyIncome = 0;

      for (final tx in sourceTransactions) {
        if (_isIncomeType(tx.type) && _belongsToMonth(tx.date, monthDate)) {
          monthlyIncome += tx.amount;
        }
      }

      spots.add(FlSpot((monthsWindow - 1 - i).toDouble(), monthlyIncome));
    }

    return spots;
  }

  /// Generates monthly expense data for sparklines (last 3 months)
  List<FlSpot> generateMonthlyExpenseSpots(
    List<Organization> organizations, {
    List<Transaction>? transactions,
  }) {
    final now = DateTime.now();
    const monthsWindow = 3;
    final spots = <FlSpot>[];
    final sourceTransactions = _resolveTransactions(
      organizations,
      transactions: transactions,
    );

    for (int i = monthsWindow - 1; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      double monthlyExpenses = 0;

      for (final tx in sourceTransactions) {
        final isExpense = _isExpenseType(tx.type) || !_isIncomeType(tx.type);
        if (isExpense && _belongsToMonth(tx.date, monthDate)) {
          monthlyExpenses += tx.amount;
        }
      }

      spots.add(FlSpot((monthsWindow - 1 - i).toDouble(), monthlyExpenses));
    }

    return spots;
  }

  /// Calculates percentage change in income (current month vs previous month)
  double getIncomePercentageChange(
    List<Organization> organizations, {
    List<Transaction>? transactions,
  }) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    final previousMonth = DateTime(now.year, now.month - 1, 1);
    final sourceTransactions = _resolveTransactions(
      organizations,
      transactions: transactions,
    );

    double currentMonthIncome = 0;
    double previousMonthIncome = 0;

    for (final tx in sourceTransactions) {
      if (_isIncomeType(tx.type) && _belongsToMonth(tx.date, currentMonth)) {
        currentMonthIncome += tx.amount;
      } else if (_isIncomeType(tx.type) && _belongsToMonth(tx.date, previousMonth)) {
        previousMonthIncome += tx.amount;
      }
    }

    if (previousMonthIncome == 0) return 0;
    return ((currentMonthIncome - previousMonthIncome) / previousMonthIncome) * 100;
  }

  /// Calculates percentage change in expenses (current month vs previous month)
  double getExpensePercentageChange(
    List<Organization> organizations, {
    List<Transaction>? transactions,
  }) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    final previousMonth = DateTime(now.year, now.month - 1, 1);
    final sourceTransactions = _resolveTransactions(
      organizations,
      transactions: transactions,
    );

    double currentMonthExpenses = 0;
    double previousMonthExpenses = 0;

    for (final tx in sourceTransactions) {
      final isExpense = _isExpenseType(tx.type) || !_isIncomeType(tx.type);
      if (isExpense && _belongsToMonth(tx.date, currentMonth)) {
        currentMonthExpenses += tx.amount;
      } else if (isExpense && _belongsToMonth(tx.date, previousMonth)) {
        previousMonthExpenses += tx.amount;
      }
    }

    if (previousMonthExpenses == 0) return 0;
    return ((currentMonthExpenses - previousMonthExpenses) / previousMonthExpenses) * 100;
  }

  /// Calculates budget vs actual comparison for an organization
  Map<String, double> getBudgetVariance(Organization organization) {
    return {
      'budget': organization.totalBudget,
      'income': organization.totalIncome,
      'expenses': organization.totalExpenses,
      'variance': organization.totalIncome - organization.totalExpenses - organization.totalBudget,
    };
  }

  /// Groups transactions by type and calculates totals
  Map<String, List<Transaction>> groupTransactionsByType(List<Transaction> transactions) {
    final grouped = <String, List<Transaction>>{
      'income': [],
      'expense': [],
    };

    for (final tx in transactions) {
      if (_isIncomeType(tx.type)) {
        grouped['income']!.add(tx);
      } else {
        grouped['expense']!.add(tx);
      }
    }

    return grouped;
  }

  double getIncomeFallbackTotal(List<Organization> organizations) {
    return organizations.fold<double>(0.0, (sum, org) => sum + org.totalIncome);
  }

  double getExpenseFallbackTotal(List<Organization> organizations) {
    return organizations.fold<double>(0.0, (sum, org) => sum + org.totalExpenses);
  }

  Map<String, double> getExpenseCategoryTotals(List<Transaction> transactions) {
    final categoryTotals = <String, double>{};
    for (final tx in transactions) {
      final isExpense = _isExpenseType(tx.type) || !_isIncomeType(tx.type);
      if (!isExpense) {
        continue;
      }
      final category = tx.title.trim().isEmpty ? 'Uncategorized' : tx.title.trim();
      categoryTotals[category] = (categoryTotals[category] ?? 0) + tx.amount;
    }
    return categoryTotals;
  }

  /// Generates pie chart data for expense breakdown (by type)
  List<PieChartSectionData> generateExpensePieChartData(List<Transaction> transactions) {
    final categoryTotals = getExpenseCategoryTotals(transactions);

    if (categoryTotals.isEmpty) {
      return [
        PieChartSectionData(
          value: 1,
          title: 'No Data',
          radius: 60,
          color: const Color(0xFF9E9E9E),
          titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ];
    }

    final total = categoryTotals.values.fold<double>(0, (sum, val) => sum + val);
    final colors = [
      const Color(0xFFFF3B30),
      const Color(0xFFFF9500),
      const Color(0xFFFFCC00),
      const Color(0xFF34C759),
      const Color(0xFF00C7FF),
      const Color(0xFF007AFF),
      const Color(0xFF9D5CFF),
      const Color(0xFFFF2D55),
    ];

    int colorIndex = 0;
    return categoryTotals.entries.map((entry) {
      final percentage = (entry.value / total) * 100;
      final section = PieChartSectionData(
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 60,
        color: colors[colorIndex % colors.length],
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
      colorIndex++;
      return section;
    }).toList();
  }

  /// Generates bar chart data for budget vs actual
  List<BarChartGroupData> generateBudgetBarChartData(Organization organization) {
    return [
      BarChartGroupData(
        x: 0,
        barRods: [
          BarChartRodData(
            toY: organization.totalBudget,
            color: Colors.grey,
            width: 24,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
      BarChartGroupData(
        x: 1,
        barRods: [
          BarChartRodData(
            toY: organization.totalIncome,
            color: const Color(0xFF34C759),
            width: 24,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
      BarChartGroupData(
        x: 2,
        barRods: [
          BarChartRodData(
            toY: organization.totalExpenses,
            color: const Color(0xFFFF3B30),
            width: 24,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    ];
  }
}
