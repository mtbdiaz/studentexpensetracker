import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '/core/providers/analytics_provider.dart';
import '/core/providers/data_provider.dart';

class TrendSparklineSection extends StatelessWidget {
  const TrendSparklineSection({super.key});

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);
    final analytics = Provider.of<AnalyticsProvider>(context);
    final incomeChange = analytics.getIncomePercentageChange(
      dataProvider.organizations,
      transactions: dataProvider.transactions,
    );
    final expenseChange = analytics.getExpensePercentageChange(
      dataProvider.organizations,
      transactions: dataProvider.transactions,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Financial Trends',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TrendSparklineCard(
                type: 'income',
                percentageChange: incomeChange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TrendSparklineCard(
                type: 'expense',
                percentageChange: expenseChange,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class TrendSparklineCard extends StatelessWidget {
  final String type; // 'income' or 'expense'
  final double percentageChange;

  const TrendSparklineCard({
    super.key,
    required this.type,
    required this.percentageChange,
  });

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);
    final analytics = Provider.of<AnalyticsProvider>(context);

    final isIncome = type == 'income';
    final spots = isIncome
        ? analytics.generateMonthlyIncomeSpots(
            dataProvider.organizations,
            transactions: dataProvider.transactions,
          )
        : analytics.generateMonthlyExpenseSpots(
            dataProvider.organizations,
            transactions: dataProvider.transactions,
          );

    final chartColor = isIncome ? const Color(0xFF34C759) : const Color(0xFFFF3B30);
    final label = isIncome ? 'Income' : 'Expenses';
    final isPositive = percentageChange >= 0;

    final rollingTotal = spots.fold<double>(0, (sum, spot) => sum + spot.y);
    final fallbackTotal = isIncome
      ? analytics.getIncomeFallbackTotal(dataProvider.organizations)
      : analytics.getExpenseFallbackTotal(dataProvider.organizations);
    final displayTotal = rollingTotal > 0 ? rollingTotal : fallbackTotal;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 16,
                      color: isPositive ? (isIncome ? Colors.green : Colors.orange) : Colors.red,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${percentageChange.abs().toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isPositive ? (isIncome ? Colors.green : Colors.orange) : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '₱',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      displayTotal.toStringAsFixed(0),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Last 3 months',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: spots.isEmpty
                  ? Center(
                      child: Text(
                        'No data',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: chartColor,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: chartColor.withValues(alpha: 0.2),
                            ),
                          ),
                        ],
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        minY: 0,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
