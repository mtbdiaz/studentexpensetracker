import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '/core/providers/data_provider.dart';
import '/core/providers/auth_provider.dart';
import '/models/organization.dart';
import '/widgets/common/organization_card.dart';
import '/widgets/common/empty_state.dart';
import '/widgets/common/trend_sparkline_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DataProvider>(context, listen: false).loadDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    final totalBalance = dataProvider.totalBalance;
    final totalOrganizations = dataProvider.organizations.length;
    final totalReceipts = dataProvider.totalReceipts;
    final totalSystemIncome = dataProvider.totalSystemIncome;

    // Sort organizations by total income descending
    final sortedOrganizations = List<Organization>.from(dataProvider.organizations)
      ..sort((a, b) => b.totalIncome.compareTo(a.totalIncome));

    // Get personalized greeting
    String getGreeting() {
      if (auth.loginType == 'Guest') return 'Guest';
      if (auth.loginType == 'Google' && auth.fullName != null) {
        return auth.fullName!.split(' ').first; // First name only
      }
      if (auth.email != null) {
        return auth.email!.split('@').first; // Part before @ in email
      }
      return 'Student';
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await dataProvider.loadDashboardData();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        children: [
                          const TextSpan(text: 'Hi, '),
                          TextSpan(
                            text: '${getGreeting()}!',
                            style: const TextStyle(color: Color(0xFF34C759)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              Text(
                'Total Remaining Balance',
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '₱${totalBalance.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 32),

              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/organizations', arguments: {'showFinancials': false}),
                      child: _buildSummaryCard(
                        title: 'Organizations',
                        value: totalOrganizations.toString(),
                        icon: Icons.business,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/all-receipts'),
                      child: _buildSummaryCard(
                        title: 'Receipts',
                        value: totalReceipts.toString(),
                        icon: Icons.receipt,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/income-leaderboard'),
                  child: _buildSummaryCard(
                    title: 'Total Income',
                    value: '₱${totalSystemIncome.toStringAsFixed(2)}',
                    icon: Icons.trending_up,
                    color: Colors.purple,
                    isWide: true,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Trend Sparkline Cards
              const TrendSparklineSection(),

              const SizedBox(height: 40),

              const Text(
                'Top Organizations by Income',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              if (dataProvider.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (sortedOrganizations.isEmpty)
                const EmptyState(
                  title: "No organizations yet",
                  subtitle: "Organizations will appear here",
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sortedOrganizations.length > 3
                      ? 3
                      : sortedOrganizations.length,
                  itemBuilder: (context, index) {
                    final org = sortedOrganizations[index];
                    return OrganizationCard(
                      org: org,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/organization-details',
                        arguments: org,
                      ),
                      showFinancials: false,
                      showIncomeWhenFinancialsHidden: true,
                    );
                  },
                ),

              const SizedBox(height: 40),

              const Text(
                'Organizations in Deficit',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              if (dataProvider.isLoading)
                const Center(child: CircularProgressIndicator())
              else
                Builder(
                  builder: (context) {
                    final deficitOrganizations = dataProvider.organizations
                        .where((org) => org.balance < 0)
                        .toList()
                      ..sort((a, b) => a.balance.compareTo(b.balance)); // Most negative first

                    if (deficitOrganizations.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: EmptyState(
                          title: "No organizations in deficit",
                          subtitle: "All organizations are in good financial standing.",
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: deficitOrganizations.length,
                      itemBuilder: (context, index) {
                        final org = deficitOrganizations[index];
                        return OrganizationCard(
                          org: org,
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/organization-details',
                            arguments: org,
                          ),
                        );
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

Widget _buildSummaryCard({
  required String title,
  required String value,
  String? subtitle,
  required IconData icon,
  required Color color,
  bool isWide = false,
}) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: isWide
          ? Row(
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          value,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(height: 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ],
            ),
    ),
  );
}
}