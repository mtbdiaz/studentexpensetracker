import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/organization.dart';

class OrganizationCard extends StatelessWidget {
  final Organization org;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool showFinancials;
  final bool showIncomeWhenFinancialsHidden;

  const OrganizationCard({
    super.key,
    required this.org,
    required this.onTap,
    this.onLongPress,
    this.showFinancials = true,
    this.showIncomeWhenFinancialsHidden = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = org.balance >= 0;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: org.logoUrl != null
                    ? CachedNetworkImage(
                        imageUrl: org.logoUrl!,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: Colors.grey[200]),
                      )
                    : Container(
                        width: 56,
                        height: 56,
                        color: Colors.grey[300],
                        child: const Icon(Icons.business, size: 28),
                      ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(org.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                      'Organization',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (showFinancials)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₱${org.balance.abs().toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isPositive ? const Color(0xFF34C759) : const Color(0xFFFF3B30),
                      ),
                    ),
                    Text(isPositive ? 'Surplus' : 'Deficit',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                          fontSize: 13,
                        )),
                  ],
                )
              else if (showIncomeWhenFinancialsHidden)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₱${org.totalIncome.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF34C759),
                      ),
                    ),
                    Text('Income',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                          fontSize: 13,
                        )),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}