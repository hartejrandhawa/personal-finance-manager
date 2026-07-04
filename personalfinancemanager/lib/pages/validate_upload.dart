import 'package:flutter/material.dart';
import '../widgets/transactions_list.dart';
import 'manual_entry.dart';

import '../utils/ocr_import_session.dart';
import '../models/transaction.dart';

enum ValidateUploadSource { eBill, receipt }

class ValidateUploadPage extends StatefulWidget {
  final ValidateUploadSource source;

  const ValidateUploadPage({super.key, required this.source});

  @override
  State<ValidateUploadPage> createState() => _ValidateUploadPageState();
}

class _ValidateUploadPageState extends State<ValidateUploadPage> {
  final vm = OcrImportSession.viewModel;

  // TODO(AccountViewModel): replace with account list from viewmodel.
  final List<String> _accountOptions = const ['Account 1', 'Account 2'];
  String? _selectedAccount;

  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  @override
  void initState() {
    super.initState();
    _selectedAccount = _accountOptions.isNotEmpty ? _accountOptions.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Validate Upload',
          style: textTheme.headlineLarge,
        ),
      ),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          final txs = vm.transactions;

          return Column(
            children: [
              // Top Section: Account Selection
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Account Details',
                      style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedAccount,
                      decoration: const InputDecoration(
                        labelText: 'Account',
                        border: OutlineInputBorder(),
                      ),
                      items: _accountOptions
                          .map(
                            (account) => DropdownMenuItem(
                              value: account,
                              child: Text(account),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedAccount = value);
                      },
                    ),
                    if (widget.source == ValidateUploadSource.eBill) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Year',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _selectedYear,
                                  items: List.generate(10, (index) {
                                    final year = DateTime.now().year - 5 + index;
                                    return DropdownMenuItem(
                                      value: year,
                                      child: Text(year.toString()),
                                    );
                                  }),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedYear = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Month',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _selectedMonth,
                                  items: List.generate(12, (index) {
                                    final month = index + 1;
                                    return DropdownMenuItem(
                                      value: month,
                                      child: Text(_getMonthName(month)),
                                    );
                                  }),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedMonth = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (vm.lastRawText != null) ...[
                      const SizedBox(height: 12),
                      ExpansionTile(
                        title: Text(
                          'Raw OCR Text',
                          style: textTheme.bodyLarge,
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: SelectableText(
                              vm.lastRawText!,
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ]
                  ],
                ),
              ),

              const Divider(),

              // Middle Section: Transactions List
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Transactions',
                        style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: txs.isEmpty
                            ? Center(
                                child: Text(
                                  'No transactions parsed yet.',
                                  style: textTheme.bodyMedium,
                                ),
                              )
                            : TransactionsList(
                                transactions: txs,
                                physics: const BouncingScrollPhysics(),
                                onTransactionTap: (index) async {
                                  final updatedTransaction =
                                      await Navigator.push<TransactionModel>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ManualEntryPage(
                                        transaction: txs[index],
                                      ),
                                    ),
                                  );

                                  if (updatedTransaction != null) {
                                    vm.updateTransaction(index, updatedTransaction);
                                  }
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Section: Buttons
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'Discard',
                          style: textTheme.labelLarge?.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          await vm.import();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('TODO: Imported via repository'),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'Import',
                          style: textTheme.labelLarge?.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }
}
