import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/transaction.dart';

class ManualEntryPage extends StatefulWidget {
  final TransactionModel? transaction;

  const ManualEntryPage({super.key, this.transaction});

  @override
  State<ManualEntryPage> createState() => _ManualEntryPageState();
}

enum TransactionCategory { food, transit, subscription, entertainment, homeImprovement, grocery, travel, other }

class _ManualEntryPageState extends State<ManualEntryPage> {
  DateTime _selectedDate = DateTime.now();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  TransactionType _selectedType = TransactionType.debit;
  TransactionCategory _selectedCategory = TransactionCategory.food;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      final tx = widget.transaction!;
      _selectedDate = tx.transactionDate;
      _nameController.text = tx.transactionName;
      _amountController.text = tx.amount.abs().toString();
      _descriptionController.text = tx.description ?? '';

      // Parse Type
      switch (tx.transactionType) {
        case TransactionType.credit:
          _selectedType = TransactionType.credit;
        case TransactionType.withdrawal:
          _selectedType = TransactionType.withdrawal;
        case TransactionType.deposit:
          _selectedType = TransactionType.deposit;
        case TransactionType.debit:
        case TransactionType.transfer:
          _selectedType = TransactionType.debit;
      }

      // Parse Category
      final target = (tx.categoryName ?? '').toLowerCase().replaceAll(' ', '');
      _selectedCategory = TransactionCategory.values.firstWhere(
        (e) => e.name.toLowerCase() == target,
        orElse: () => TransactionCategory.other,
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('MM/dd/yyyy').format(date);
  }

  // Helper to get display properties for Types
  (String, String, IconData) _getTypeDetails(TransactionType type) {
    switch (type) {
      case TransactionType.debit:
        return ('Debit', 'Debit - Money out', Icons.stars); // Using stars as generic placeholder if specific icon unknown
      case TransactionType.credit:
        return ('Credit', 'Credit - Money in', Icons.credit_card);
      case TransactionType.withdrawal:
        return ('Withdrawal', 'Cash Withdrawal', Icons.money_off);
      case TransactionType.deposit:
        return ('Deposit', 'Money Deposit', Icons.attach_money);
      case TransactionType.transfer:
        return ('Transfer', 'Account transfer', Icons.swap_horiz);
    }
  }

  // Helper to get display properties for Categories
  (String, IconData) _getCategoryDetails(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.food:
        return ('Food', Icons.fastfood);
      case TransactionCategory.transit:
        return ('Transit', Icons.directions_bus);
      case TransactionCategory.subscription:
        return ('Subscription', Icons.subscriptions);
      case TransactionCategory.entertainment:
        return ('Entertainment', Icons.movie);
      case TransactionCategory.homeImprovement:
        return ('Home Improvement', Icons.home_repair_service);
      case TransactionCategory.grocery:
        return ('Grocery', Icons.local_grocery_store);
      case TransactionCategory.travel:
        return ('Travel', Icons.flight);
      case TransactionCategory.other:
        return ('Other', Icons.category);
    }
  }

  void _showTypePicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return ListView(
          shrinkWrap: true,
          children: TransactionType.values.map((type) {
            var details = _getTypeDetails(type);
            return ListTile(
              leading: Icon(details.$3),
              title: Text(details.$1),
              subtitle: Text(details.$2),
              onTap: () {
                setState(() {
                  _selectedType = type;
                });
                Navigator.pop(context);
              },
            );
          }).toList(),
        );
      },
    );
  }

  void _showCategoryPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return ListView(
          shrinkWrap: true,
          children: TransactionCategory.values.map((category) {
            var details = _getCategoryDetails(category);
            return ListTile(
              leading: Icon(details.$2),
              title: Text(details.$1),
              onTap: () {
                setState(() {
                  _selectedCategory = category;
                });
                Navigator.pop(context);
              },
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final typeDetails = _getTypeDetails(_selectedType);
    final categoryDetails = _getCategoryDetails(_selectedCategory);

    // Common Input Decoration style
    InputDecoration inputDecoration(String label, {IconData? suffixIcon, VoidCallback? onSuffixTap, String? prefixText}) {
      return InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade200,
        prefixText: prefixText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0), // Boxy look like screenshot? Or slightly rounded. Screenshot looks like standard material fill with underline maybe?
          // Actually screenshot looks like a filled box with a bottom line or just filled.
          // Let's stick to standard FilledButton style but with custom bottom border if needed.
          // The screenshot shows a distinct purple border for Date, others are grey filled.
          borderSide: BorderSide.none,
        ),
        enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade600),
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4))
        ),
        focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.deepPurple, width: 2),
            borderRadius: BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4))
        ),
        suffixIcon: suffixIcon != null ? IconButton(icon: Icon(suffixIcon, color: Colors.grey[700]), onPressed: onSuffixTap) : null,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        // The screenshot implies a custom header "Add a Transaction", but we can use AppBar or just body.
        // I will use a clean AppBar or just padding in body. Screenshot shows "Add a Transaction" as a big title.
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text(
                widget.transaction != null ? 'Edit Transaction' : 'Add a Transaction',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 30),

              // Date Selection
              Stack(
                  children: [
                    Container(
                      height: 56, // Standard input height
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.deepPurple, width: 2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDate(_selectedDate),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.black87,
                            ),
                          ),
                          InkWell(
                            onTap: () => _selectDate(context),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(Icons.calendar_today, size: 20, color: Colors.black54),
                            ),
                          )
                        ],
                      ),
                    ),
                     Positioned(
                        left: 12,
                        top: 0,
                         child: Transform.translate(
                           offset: const Offset(0, -10),
                           child: Container(
                             color: Colors.white,
                             padding: const EdgeInsets.symmetric(horizontal: 4),
                             child: Text(
                               'Date',
                               style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                 color: Colors.deepPurple,
                                 fontWeight: FontWeight.bold,
                               ),
                             ),
                           ),
                         ),
                    )
                  ]
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 12),
                child: Text(
                  'MM/DD/YYYY',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Name Input
              TextField(
                controller: _nameController,
                decoration: inputDecoration('Name', suffixIcon: Icons.cancel_outlined, onSuffixTap: () => _nameController.clear()),
              ),
              Padding(
                  padding: const EdgeInsets.only(top: 4, left: 12),
                  child: Text(
                    'Name of the Transaction',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  )
              ),

              const SizedBox(height: 24),

              // Type Selector
              Text(
                'Type:',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _showTypePicker,
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.grey.shade600,
                          radius: 16,
                          child: Icon(typeDetails.$3, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                typeDetails.$1,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                typeDetails.$2,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_right, color: Colors.grey),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Divider(color: Colors.grey.shade300, thickness: 1),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Category Selector
              Text(
                'Category:',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _showCategoryPicker,
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.grey.shade600,
                          radius: 16,
                          child: Icon(categoryDetails.$2, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            categoryDetails.$1,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_right, color: Colors.grey),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Divider(color: Colors.grey.shade300, thickness: 1),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Amount Input
              TextField(
                controller: _amountController,
                 keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: inputDecoration('Amount', prefixText: '\$ ', suffixIcon: Icons.cancel_outlined, onSuffixTap: () => _amountController.clear()),
              ),
              Padding(
                  padding: const EdgeInsets.only(top: 4, left: 12),
                  child: Text(
                    'Transaction Amount',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  )
              ),

              const SizedBox(height: 24),

              // Description Input
              TextField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: inputDecoration('Description', suffixIcon: Icons.cancel_outlined, onSuffixTap: () => _descriptionController.clear()),
              ),
              Padding(
                  padding: const EdgeInsets.only(top: 4, left: 12),
                  child: Text(
                    'Any notes you want to leave for this transaction',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  )
              ),

              const SizedBox(height: 50),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.cancel_outlined, color: Colors.white),
                      label: Text(
                        'Discard',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF5350), // Red shade
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (_nameController.text.isEmpty || _amountController.text.isEmpty) {
                           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in Name and Amount')));
                           return;
                        }

                        // Map State to Transaction Strings
                        TransactionType mappedType;
                        switch (_selectedType) {
                          case TransactionType.debit:
                            mappedType = TransactionType.debit;
                          case TransactionType.credit:
                            mappedType = TransactionType.credit;
                          case TransactionType.withdrawal:
                            mappedType = TransactionType.withdrawal;
                          case TransactionType.deposit:
                            mappedType = TransactionType.deposit;
                          case TransactionType.transfer:
                            mappedType = TransactionType.transfer;
                        }

                        String catStr = _getCategoryDetails(_selectedCategory).$1;

                        double amount = double.tryParse(_amountController.text) ?? 0.0;
                         if (_selectedType == TransactionType.debit || _selectedType == TransactionType.withdrawal) {
                            amount = -amount.abs();
                         } else {
                            amount = amount.abs();
                         }

                        final newTx = TransactionModel(
                          accountId: widget.transaction?.accountId ?? 1,
                          transactionDate: _selectedDate,
                          transactionName: _nameController.text,
                          transactionType: mappedType,
                          amount: amount,
                          categoryName: catStr,
                          description: _descriptionController.text,
                          sourceType: widget.transaction?.sourceType,
                        );

                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaction Saved')));
                        Navigator.of(context).pop(newTx);
                      },
                      icon: const Icon(Icons.check, color: Colors.white), // Changed icon to check
                      label: Text(
                        widget.transaction != null ? 'Save' : 'Add',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF66BB6A), // Green shade
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.transaction != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Delete not implemented in mock')),
                      );
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: Text(
                      'Delete',
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(color: Colors.red),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
} // End of class
