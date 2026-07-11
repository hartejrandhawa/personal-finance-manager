import 'package:flutter/material.dart';

import 'add_new_bill.dart';
import 'add_new_receipt.dart';
import 'manual_entry.dart';
import '../widgets/action_icon_button.dart';
import '../widgets/expense_charts.dart';
import 'package:personalfinancemanager/models/expense_data.dart' as expense;

class DashboardPage extends StatelessWidget {
  final String username;

  static const String _iconPathBill = 'assets/icons/add_new_bill.png';
  static const String _iconPathReceipt = 'assets/icons/add_new_receipt.png';
  static const String _iconPathCashTransaction = 'assets/icons/add_cash_transaction.png';

  const DashboardPage({super.key, this.username = 'User'});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140.0,
            floating: false,
            pinned: true,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false, // Align title to the left
              titlePadding: const EdgeInsetsDirectional.only(start: 16.0, bottom: 16.0), // Define padding for the left alignment
              expandedTitleScale: 2.0, // Scales headlineMedium (22 roughly) up to ~44 (close to displayMedium 45)
              title: Text(
                'Dashboard',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold, // Match the visual weight desired when collapsed or interpolating
                  color: Colors.black87, // Ensure text is visible against default background
                ),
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
                    'Welcome, $username!',
                    style: textTheme.headlineLarge,
                    textAlign: TextAlign.left,
                  ),
                  // TODO: Add dynamic notification/message here

                  Text(
                    'What would you like to do today?',
                    style: textTheme.headlineMedium,
                    textAlign: TextAlign.left,
                  ),

                  const SizedBox(height: 20),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child:
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ActionIconButton(
                          iconPath: _iconPathBill,
                          label: 'Add New Bill',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AddNewBillPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 20),
                        ActionIconButton(
                          iconPath: _iconPathReceipt,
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
                          iconPath: _iconPathCashTransaction,
                          label: 'Add Cash Transaction',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const ManualEntryPage()),
                            );
                          },
                        )
                      ],
                    )
                  ),

                  const SizedBox(height: 50),
                  Text(
                    'Your Bookkeeping Streak \u{1F525}',
                    style: textTheme.headlineLarge,
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 20),
                  // Streak Circles Row
                  LayoutBuilder(
                      builder: (context, constraints) {
                        // Mock Data
                        final List<bool> mockHistory = [true, true, true, false, false, false, false];
                        final int currentStreak = _calculateStreak(mockHistory);

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(7, (index) {
                            final int dayNumber = index + 1;
                            final bool isChecked = dayNumber <= currentStreak;

                            return Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isChecked ? Theme.of(context).primaryColor : Colors.transparent,
                                border: Border.all(
                                  color: isChecked ? Theme.of(context).primaryColor : Colors.grey.shade400,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: isChecked
                                    ? const Icon(Icons.check, color: Colors.white, size: 24)
                                    : Text(
                                  '$dayNumber',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }),
                        );
                      }
                  ),

                  const SizedBox(height: 40),
                  Text(
                    'Spending Overview',
                    style: textTheme.headlineLarge,
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 20),
                  // Bar Chart
                  AspectRatio(
                    aspectRatio: 1.6,
                    child: ExpenseBarChart(data: mockMonthlyData),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Category Breakdown',
                    style: textTheme.headlineMedium,
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 20),
                  // Pie Chart
                  SizedBox(
                    height: 400, // Fixed height to accommodate chart + legend
                    child: ExpensePieChart(data: mockCategoryData),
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

  int _calculateStreak(List<bool> statusHistory) {
    // statusHistory index 0 is Today, index 1 is Yesterday (-1day), etc.

    // 1. Check iteratively from -1day to -6day
    int previousStreak = 0;
    for (int i = 1; i < statusHistory.length; i++) {
      if (statusHistory[i]) {
        previousStreak++;
      } else {
        break; // Streak is broken if a day is missed
      }
    }

    bool hasActionToday = statusHistory.isNotEmpty ? statusHistory[0] : false;

    // 2. If not (streak is 0), check if user has performed action today
    if (previousStreak == 0) {
      if (hasActionToday) {
        return 1; // Mark 1st day as checked
      } else {
        return 0; // Keep as is
      }
    }

    // 3. If days checked and user performs action today
    if (hasActionToday) {
      return previousStreak + 1; // Mark circle after previously checked day
    } else {
      // If not, just display whatever days are checked
      return previousStreak;
    }
  }
}

// -------------------- Data Models & Mock Data --------------------
// Mock Data Arrays (Separate from UI)
final List<expense.MonthlyExpense> mockMonthlyData = [
  expense.MonthlyExpense('Sept', 1200),
  expense.MonthlyExpense('Oct', 1850),
  expense.MonthlyExpense('Nov', 940),
  expense.MonthlyExpense('Dec', 1980),
];

final List<expense.CategoryExpense> mockCategoryData = [
  expense.CategoryExpense('Retail & Groceries', 1500, Colors.blue),
  expense.CategoryExpense('Health & Education', 1200, Colors.redAccent),
  expense.CategoryExpense('Hotel, Entertainment & Recreation', 600, Colors.orange),
  expense.CategoryExpense('Restaurant', 450, Colors.green),
  expense.CategoryExpense('Personal & Household', 300, Colors.purple),
  expense.CategoryExpense('Transportation', 250, Colors.amber),
  expense.CategoryExpense('Financial Services', 180, Colors.cyan),
  expense.CategoryExpense('Home & Office', 500, Colors.brown),
];
