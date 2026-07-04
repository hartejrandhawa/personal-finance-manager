import 'package:flutter/material.dart';
import '../widgets/transactions_list.dart';
import 'accounts.dart';
import 'manual_entry.dart';

import '../models/transaction.dart';

class AccountDetailsPage extends StatefulWidget {
  final Account account;

  const AccountDetailsPage({super.key, required this.account});

  @override
  State<AccountDetailsPage> createState() => _AccountDetailsPageState();
}

class _AccountDetailsPageState extends State<AccountDetailsPage> {

  // Mock state
  String _sortBy = 'Date';
  String _filterBy = 'All';
  String _order = 'Descending';
  String _yearRange = '2025';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            automaticallyImplyLeading: false,
            flexibleSpace: SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  // Determine the collapse percentage
                  final double top = constraints.biggest.height;
                  final double safePadding = MediaQuery.of(context).padding.top;
                  final double collapsedHeight = kToolbarHeight + safePadding;
                  // t varies from 0.0 (fully expanded) to 1.0 (fully collapsed)
                  final t = ((120.0 - top) / (120.0 - collapsedHeight)).clamp(
                    0.0,
                    1.0,
                  );

                  return FlexibleSpaceBar(
                    centerTitle: false,
                    titlePadding: const EdgeInsetsDirectional.only(
                      start: 16.0,
                      bottom: 16.0,
                    ),
                    expandedTitleScale: 1.6,
                    title: Container(
                      width: double.infinity,
                      // Interploate alignment from Left (expanded) to Center (collapsed)
                      alignment: Alignment.lerp(
                        Alignment.centerLeft,
                        Alignment.center,
                        t,
                      ),
                      // Gradually reduce the left padding to zero as we center the text
                      padding: EdgeInsetsDirectional.only(
                        start: (1.0 - t) * 16.0,
                      ),
                      child: Text(
                        'Account Detail for ${widget.account.name}',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          fontSize: 18,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Filters
                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Calculate width for dropdowns to fit nicely (2 per row on phone)
                      final double itemWidth = (constraints.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: itemWidth,
                            child: _buildDropdown(
                              context,
                              'Sort by',
                              ['Date', 'Amount', 'Name'],
                              _sortBy,
                              (val) => setState(() => _sortBy = val!),
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: _buildDropdown(
                              context,
                              'Filter by',
                              ['All', 'Income', 'Expense'],
                              _filterBy,
                              (val) => setState(() => _filterBy = val!),
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: _buildDropdown(
                              context,
                              'Order',
                              ['Ascending', 'Descending'],
                              _order,
                              (val) => setState(() => _order = val!),
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: _buildDropdown(
                              context,
                              'Year',
                              ['2023', '2024', '2025'],
                              _yearRange,
                              (val) => setState(() => _yearRange = val!),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),
                  // Transactions
                  TransactionsList(
                    transactions: _mockTransactions,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    onTransactionTap: (index) async {
                      final transaction = _mockTransactions[index];
                      final updatedTransaction = await Navigator.push<TransactionModel>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ManualEntryPage(
                            transaction: transaction,
                          ),
                        ),
                      );

                      if (updatedTransaction != null) {
                        setState(() {
                          _mockTransactions[index] = updatedTransaction;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    BuildContext context,
    String label,
    List<String> items,
    String currentValue,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: currentValue,
              isDense: true,
              isExpanded: true,
              onChanged: onChanged,
              items: items.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(
                    value,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  final List<TransactionModel> _mockTransactions = [
    TransactionModel(
      accountId: 1,
      transactionDate: DateTime(2025, 1, 10),
      transactionName: 'Walmart',
      amount: -150.25,
      transactionType: TransactionType.debit,
      categoryName: 'Groceries',
      description: 'Weekly grocery run',
    ),
    TransactionModel(
      accountId: 1,
      transactionDate: DateTime(2025, 1, 8),
      transactionName: 'Shell Station',
      amount: -45.00,
      transactionType: TransactionType.debit,
      categoryName: 'Transportation',
      description: 'Fuel',
    ),
    TransactionModel(
      accountId: 1,
      transactionDate: DateTime(2025, 1, 5),
      transactionName: 'Salary',
      amount: 4500.00,
      transactionType: TransactionType.credit,
      categoryName: 'Salary',
      description: 'Monthly Slip',
    ),
    TransactionModel(
      accountId: 1,
      transactionDate: DateTime(2025, 1, 2),
      transactionName: 'Netflix',
      amount: -15.99,
      transactionType: TransactionType.debit,
      categoryName: 'Entertainment',
      description: 'Subscription',
    ),
    TransactionModel(
      accountId: 1,
      transactionDate: DateTime(2025, 1, 1),
      transactionName: 'Target',
      amount: -35.50,
      transactionType: TransactionType.debit,
      categoryName: 'Home',
      description: 'New Towels',
    ),
  ];
}
