import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/transaction.dart';

class TransactionCard extends StatelessWidget {
  final Transaction tx;
  final VoidCallback onTap;

  const TransactionCard({super.key, required this.tx, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == 'income';
    final formattedDate = DateFormat('MMM dd, yyyy • hh:mm a').format(tx.date);

    return GestureDetector(
      onTap: tx.receiptUrl != null ? onTap : null,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isIncome
                      ? const Color(0xFF34C759).withValues(alpha: 0.1)
                      : const Color(0xFFFF3B30).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isIncome ? const Color(0xFF34C759) : const Color(0xFFFF3B30),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(formattedDate,
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.75),
                        )),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isIncome ? '+' : ''}₱${tx.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: isIncome ? const Color(0xFF34C759) : const Color(0xFFFF3B30),
                    ),
                  ),
                  if (tx.receiptUrl != null)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text('Receipt →', style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}