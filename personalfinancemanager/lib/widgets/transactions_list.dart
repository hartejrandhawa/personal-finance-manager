import 'package:flutter/material.dart';

import '../models/transaction.dart';

class TransactionsList extends StatelessWidget {
  final List<TransactionModel> transactions;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final ValueChanged<int>? onTransactionTap;

  const TransactionsList({
    super.key,
    required this.transactions,
    this.physics,
    this.shrinkWrap = false,
    this.onTransactionTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView.separated(
      physics: physics,
      shrinkWrap: shrinkWrap,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: transactions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final tx = transactions[index];
        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTransactionTap != null ? () => onTransactionTap!(index) : null,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date
                        Text(
                          "${tx.transactionDate.year}-${tx.transactionDate.month.toString().padLeft(2, '0')}-${tx.transactionDate.day.toString().padLeft(2, '0')}",
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        // Name
                        Text(
                          tx.transactionName,
                          style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        // Type
                        Text(
                          tx.displayType,
                          style: textTheme.bodyMedium,
                        ),
                        // Category
                        Text(
                          tx.displayCategory,
                          style: textTheme.bodyMedium,
                        ),
                        // Description
                        if ((tx.description ?? '').isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              tx.description!,
                              style: textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Amount (Right aligned)
                  Text(
                    "\$${tx.amount.toStringAsFixed(2)}",
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}