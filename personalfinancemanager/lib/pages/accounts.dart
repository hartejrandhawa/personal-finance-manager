import 'package:flutter/material.dart';
import 'manual_entry.dart';
import 'add_new_receipt.dart';
import 'account_details.dart'; // Import AccountDetailsPage
import 'add_new_bill.dart';
import '../widgets/action_icon_button.dart';
import '../widgets/expense_charts.dart';
import 'package:personalfinancemanager/models/expense_data.dart' as expense;

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  static const String _iconPathBill = 'assets/icons/add_new_bill.png';
  static const String _iconPathReceipt = 'assets/icons/add_new_receipt.png';
  static const String _iconPathCashTransaction = 'assets/icons/add_cash_transaction.png';
  static const String _iconPathAccountDetails = 'assets/icons/account_details.png';

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  int _selectedAccountIndex = 0; // Default to the first account

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final selectedAccount = mockAccounts[_selectedAccountIndex];
    final spendingData = mockAccountSpendingData[selectedAccount.id]!;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              titlePadding: const EdgeInsetsDirectional.only(start: 16.0, bottom: 16.0),
              expandedTitleScale: 2.0,
              title: Text(
                'Accounts',
                style: textTheme.headlineMedium,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Your Accounts',
                    style: textTheme.headlineLarge,
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 20),
                  // Account ComboBox
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _selectedAccountIndex,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down),
                        borderRadius: BorderRadius.circular(12),
                        onChanged: (int? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedAccountIndex = newValue;
                            });
                          }
                        },
                        items: mockAccounts.asMap().entries.map((entry) {
                          final index = entry.key;
                          final account = entry.value;
                          return DropdownMenuItem<int>(
                            value: index,
                            child: Row(
                              children: [
                                Icon(
                                  account.type == AccountType.cash
                                      ? Icons.money
                                      : Icons.account_balance,
                                  color: Theme.of(context).primaryColor,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      style: textTheme.bodyLarge,
                                      children: [
                                        TextSpan(
                                          text: account.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        if (account.last4.isNotEmpty)
                                          TextSpan(
                                            text: ' (**** ${account.last4})',
                                            style: textTheme.bodySmall?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                Text(
                                  '\$${account.balance.toStringAsFixed(2)}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                  // Dynamic Buttons Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: _buildActionButtonsForAccount(selectedAccount),
                    ),
                  ),

                  const SizedBox(height: 40),
                  // Spending Summary
                  Text(
                    'Spending Summary (${selectedAccount.name})',
                    style: textTheme.headlineLarge,
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 20),
                  AspectRatio(
                    aspectRatio: 1.6,
                    child: ExpenseBarChart(data: spendingData.monthlyExpenses),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Category Breakdown',
                    style: textTheme.headlineMedium,
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 400,
                    child: ExpensePieChart(data: spendingData.categoryExpenses),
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

  List<Widget> _buildActionButtonsForAccount(Account account) {
    List<Widget> buttons = [];

    if (account.type == AccountType.cash) {
      // Cash Account Buttons
      buttons = [
        ActionIconButton(
          iconPath: AccountsPage._iconPathReceipt,
          label: 'Add New Receipt',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddNewReceiptPage(),
              ),
            );
          },
        ),
        const SizedBox(width: 20),
        ActionIconButton(
          iconPath: AccountsPage._iconPathCashTransaction,
          label: 'Add Cash Transaction Manually',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ManualEntryPage()),
            );
          },
          labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 12),
        ),
        const SizedBox(width: 20),
        ActionIconButton(
          iconPath: AccountsPage._iconPathAccountDetails,
          label: 'Account Details',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AccountDetailsPage(account: account)),
            );
          },
        ),
      ];
    } else {
      // Bank Account Buttons (e.g. Checking, Savings, Credit Card)
      buttons = [
        ActionIconButton(
          iconPath: AccountsPage._iconPathBill,
          label: 'Add New Bill',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddNewBillPage(defaultAccount: account),
              ),
            );
          },
        ),
        const SizedBox(width: 20),
        ActionIconButton(
          iconPath: AccountsPage._iconPathReceipt,
          label: 'Add New Receipt',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddNewReceiptPage(),
              ),
            );
          },
        ),
        const SizedBox(width: 20),
        ActionIconButton(
          iconPath: AccountsPage._iconPathAccountDetails,
          label: 'Account Details',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AccountDetailsPage(account: account)),
            );
          },
        ),
      ];
    }
    return buttons;
  }
}

// -------------------- Models & Mock Data --------------------

enum AccountType { cash, bank }

class Account {
  final String id;
  final String name;
  final String last4;
  final double balance;
  final AccountType type;

  Account({
    required this.id,
    required this.name,
    this.last4 = '',
    required this.balance,
    required this.type,
  });
}

class SpendingData {
  final List<expense.MonthlyExpense> monthlyExpenses;
  final List<expense.CategoryExpense> categoryExpenses;

  SpendingData({required this.monthlyExpenses, required this.categoryExpenses});
}

// Mock Accounts
final List<Account> mockAccounts = [
  Account(id: '1', name: 'Cash', balance: 150.00, type: AccountType.cash),
  Account(id: '2', name: 'Chase Checking', last4: '1234', balance: 5400.00, type: AccountType.bank),
  Account(id: '3', name: 'Amex Gold', last4: '5678', balance: -320.50, type: AccountType.bank),
];

// Mock Spending Data per Account
final Map<String, SpendingData> mockAccountSpendingData = {
  '1': SpendingData(
    monthlyExpenses: [
      expense.MonthlyExpense('Sept', 300),
      expense.MonthlyExpense('Oct', 250),
      expense.MonthlyExpense('Nov', 400),
      expense.MonthlyExpense('Dec', 500),
    ],
    categoryExpenses: [
      expense.CategoryExpense('Food', 300, Colors.orange),
      expense.CategoryExpense('Transport', 200, Colors.blue),
    ]
  ),
  '2': SpendingData(
      monthlyExpenses: [
        expense.MonthlyExpense('Sept', 2000),
        expense.MonthlyExpense('Oct', 2200),
        expense.MonthlyExpense('Nov', 1800),
        expense.MonthlyExpense('Dec', 2500),
      ],
      categoryExpenses: [
        expense.CategoryExpense('Rent', 1500, Colors.red),
        expense.CategoryExpense('Utilities', 500, Colors.green),
        expense.CategoryExpense('Groceries', 800, Colors.amber),
      ]
  ),
  '3': SpendingData(
      monthlyExpenses: [
        expense.MonthlyExpense('Sept', 1200),
        expense.MonthlyExpense('Oct', 800),
        expense.MonthlyExpense('Nov', 1500),
        expense.MonthlyExpense('Dec', 1000),
      ],
      categoryExpenses: [
        expense.CategoryExpense('Travel', 1000, Colors.purple),
        expense.CategoryExpense('Dining', 500, Colors.cyan),
      ]
  ),
};
