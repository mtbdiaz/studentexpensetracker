import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/models/organization.dart';
import '/models/transaction.dart';
import '/core/providers/data_provider.dart';
import '/widgets/common/transaction_card.dart';
import '/widgets/common/empty_state.dart';
import '/widgets/common/variance_analysis_section.dart';
import 'receipt_viewer_screen.dart';

class OrganizationDetailsScreen extends StatefulWidget {
  final Organization organization;

  const OrganizationDetailsScreen({super.key, required this.organization});

  @override
  State<OrganizationDetailsScreen> createState() => _OrganizationDetailsScreenState();
}

class _OrganizationDetailsScreenState extends State<OrganizationDetailsScreen> {
  late List<Transaction> _transactions;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _transactions = widget.organization.transactions;
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    _loadTransactionsIfNeeded();
  }

  Future<void> _loadTransactionsIfNeeded() async {
    if (_transactions.isNotEmpty) {
      _transactions.sort((a, b) => b.date.compareTo(a.date));
      setState(() => _loading = false);
      return;
    }

    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    try {
      _transactions = await dataProvider.loadTransactions(widget.organization.id);
      // `date` is parsed from `transaction_date`; descending means newest first.
      _transactions.sort((a, b) => b.date.compareTo(a.date));
    } catch (error) {
      _transactions = [];
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final org = widget.organization;
    final isPositive = org.balance >= 0;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: Theme.of(context).colorScheme.surface,
              elevation: 0,
              scrolledUnderElevation: 0,
              iconTheme: IconTheme.of(context).copyWith(color: Theme.of(context).colorScheme.onSurface),
              title: Text(org.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
              centerTitle: false,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  children: [
                    // Large Logo - Centered and Prominent
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? Colors.grey[800]! 
                            : Colors.grey[100]!,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? Colors.grey[700]! 
                              : Colors.grey[200]!,
                          width: 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: org.logoUrl != null
                            ? Image.network(
                                org.logoUrl!,
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: Theme.of(context).brightness == Brightness.dark 
                                    ? Colors.grey[800]! 
                                    : Colors.grey[200]!,
                                child: Icon(
                                  Icons.business,
                                  size: 60,
                                  color: Theme.of(context).brightness == Brightness.dark 
                                      ? Colors.grey[600]! 
                                      : Colors.grey[400]!,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Organization Name - Bold and Large
                    Text(
                      org.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Organization Description
                    if (org.description != null && org.description!.isNotEmpty)
                      Text(
                        org.description!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                          height: 1.5,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Financial Overview Cards - Clean 2x2 Grid
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Financial Overview Grid
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? Colors.grey[900]!.withValues(alpha: 0.5)
                            : Colors.grey[50]!,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? Colors.grey[800]! 
                              : Colors.grey[200]!,
                          width: 1,
                        ),
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          // Header
                          Row(
                            children: [
                              Text(
                                'Financial Overview',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Row 1: Budget & Income
                          Row(
                            children: [
                              Expanded(
                                child: _FinancialMetricTile(
                                  label: 'Budget',
                                  value: '₱${org.totalBudget.toStringAsFixed(2)}',
                                  valueColor: Theme.of(context).colorScheme.onSurface,
                                  backgroundColor: Theme.of(context).brightness == Brightness.dark 
                                      ? Colors.grey[800]! 
                                      : Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _FinancialMetricTile(
                                  label: 'Income',
                                  value: '+₱${org.totalIncome.toStringAsFixed(2)}',
                                  valueColor: const Color(0xFF34C759),
                                  backgroundColor: const Color(0xFF34C759).withValues(alpha: 0.1),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Row 2: Expenses & Remaining
                          Row(
                            children: [
                              Expanded(
                                child: _FinancialMetricTile(
                                  label: 'Expenses',
                                  value: '-₱${org.totalExpenses.toStringAsFixed(2)}',
                                  valueColor: const Color(0xFFFF3B30),
                                  backgroundColor: const Color(0xFFFF3B30).withValues(alpha: 0.1),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _FinancialMetricTile(
                                  label: 'Remaining',
                                  value: '₱${org.balance.toStringAsFixed(2)}',
                                  valueColor: isPositive 
                                      ? const Color(0xFF34C759) 
                                      : const Color(0xFFFF3B30),
                                  backgroundColor: isPositive 
                                      ? const Color(0xFF34C759).withValues(alpha: 0.1)
                                      : const Color(0xFFFF3B30).withValues(alpha: 0.1),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            // Variance Analysis Charts
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: VarianceAnalysisSection(organization: org),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            // Transactions Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Transactions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverToBoxAdapter(
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : _transactions.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                          child: EmptyState(
                            title: 'No transactions yet',
                            subtitle: 'This organization has not recorded any transactions.',
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _transactions.length,
                          itemBuilder: (context, index) {
                            final tx = _transactions[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: TransactionCard(
                                tx: tx,
                                onTap: () {
                                  if (tx.receiptUrl != null && tx.receiptUrl!.isNotEmpty) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ReceiptViewerScreen(imageUrl: tx.receiptUrl!),
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('No receipt uploaded for this transaction.'),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                              ),
                            );
                          },
                        ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}

// Financial Metric Tile Widget
class _FinancialMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color backgroundColor;

  const _FinancialMetricTile({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}