import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '/core/providers/data_provider.dart';
import '/widgets/common/empty_state.dart';
import '/screens/receipt_viewer_screen.dart';

class AllReceiptsScreen extends StatefulWidget {
  const AllReceiptsScreen({super.key});

  @override
  State<AllReceiptsScreen> createState() => _AllReceiptsScreenState();
}

class _AllReceiptsScreenState extends State<AllReceiptsScreen> {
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

    // Get all transactions with receipts, sorted by date descending
    final allTransactions = dataProvider.organizations
        .expand((org) => org.transactions.map((tx) => {'org': org, 'tx': tx}))
        .where((item) => (item['tx'] as dynamic).receiptUrl != null && (item['tx'] as dynamic).receiptUrl!.isNotEmpty)
        .toList()
      ..sort((a, b) => (b['tx'] as dynamic).date.compareTo((a['tx'] as dynamic).date));

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Receipts'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await dataProvider.loadDashboardData();
        },
        child: dataProvider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : allTransactions.isEmpty
                ? const EmptyState(
                    title: 'No receipts found',
                    subtitle: 'No receipts have been uploaded in the system.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: allTransactions.length,
                    itemBuilder: (context, index) {
                      final item = allTransactions[index];
                      final org = item['org'] as dynamic;
                      final tx = item['tx'] as dynamic;

                      final formattedDate = DateFormat('MMM dd, yyyy').format(tx.date);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReceiptViewerScreen(imageUrl: tx.receiptUrl!),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                // Receipt Thumbnail
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.grey[200],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: CachedNetworkImage(
                                      imageUrl: tx.receiptUrl!,
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) => const Icon(Icons.receipt, size: 30),
                                      errorWidget: (_, __, ___) => const Icon(Icons.error),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        org.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        tx.title,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        formattedDate,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Amount
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '₱${tx.amount.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: tx.type == 'income' ? Colors.green : Colors.red,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      tx.type == 'income' ? 'Income' : 'Expense',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}