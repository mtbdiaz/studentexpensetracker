import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/core/providers/data_provider.dart';
import '/widgets/common/receipt_card.dart';
import '/widgets/common/loading_skeleton.dart';
import '/widgets/common/empty_state.dart';
import 'receipt_details_screen.dart';

class ReceiptsListScreen extends StatefulWidget {
  const ReceiptsListScreen({super.key});

  @override
  State<ReceiptsListScreen> createState() => _ReceiptsListScreenState();
}

class _ReceiptsListScreenState extends State<ReceiptsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DataProvider>(context, listen: false).loadReceipts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Receipts')),
      body: RefreshIndicator(
        onRefresh: dataProvider.loadReceipts,
        child: dataProvider.isLoading
            ? const LoadingSkeleton()
            : dataProvider.receipts.isEmpty
                ? const EmptyState(
                    title: "No receipts yet",
                    subtitle: "Receipts will appear here once available",
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: dataProvider.receipts.length,
                    itemBuilder: (context, index) {
                      final receipt = dataProvider.receipts[index];
                      return ReceiptCard(
                        receipt: receipt,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReceiptDetailsScreen(receipt: receipt),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}