import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/core/providers/data_provider.dart';
import '/widgets/common/organization_card.dart';
import '/widgets/common/empty_state.dart';

class IncomeLeaderboardScreen extends StatefulWidget {
  const IncomeLeaderboardScreen({super.key});

  @override
  State<IncomeLeaderboardScreen> createState() => _IncomeLeaderboardScreenState();
}

class _IncomeLeaderboardScreenState extends State<IncomeLeaderboardScreen> {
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

    // Sort organizations by total income descending
    final sortedOrganizations = List.from(dataProvider.organizations)
      ..sort((a, b) => b.totalIncome.compareTo(a.totalIncome));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Organizations by Income'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await dataProvider.loadDashboardData();
        },
        child: dataProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : sortedOrganizations.isEmpty
                ? const EmptyState(
                    title: "No organizations yet",
                    subtitle: "Organizations will appear here once they have income.",
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: sortedOrganizations.length,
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
      ),
    );
  }
}