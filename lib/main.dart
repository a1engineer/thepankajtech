import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/intl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const PaisaPlannerApp());
}

const salary = 93000.0;
final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

class PaisaPlannerApp extends StatelessWidget {
  const PaisaPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Paisa Planner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F8FB),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

enum ExpenseCategory { food, travel, groceries, mobile, rent, emi, other }

class ExpenseEntry {
  const ExpenseEntry(this.date, this.category, this.amount, this.notes);
  final DateTime date;
  final ExpenseCategory category;
  final double amount;
  final String notes;
}

class EmiItem {
  const EmiItem(this.loanName, this.amount, this.dueDate, this.isPaid);
  final String loanName;
  final double amount;
  final DateTime dueDate;
  final bool isPaid;
}

class CreditCardItem {
  const CreditCardItem(this.name, this.limit, this.outstanding, this.dueDate);
  final String name;
  final double limit;
  final double outstanding;
  final DateTime dueDate;
  double get utilization => outstanding / limit;
}

class DebtItem {
  const DebtItem(this.name, this.amount, this.color);
  final String name;
  final double amount;
  final Color color;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final expenses = <ExpenseEntry>[
    ExpenseEntry(DateTime(2026, 6, 1), ExpenseCategory.rent, 18000, 'Monthly rent'),
    ExpenseEntry(DateTime(2026, 6, 3), ExpenseCategory.food, 850, 'Dinner'),
    ExpenseEntry(DateTime(2026, 6, 5), ExpenseCategory.travel, 2200, 'Fuel and cab'),
    ExpenseEntry(DateTime(2026, 6, 8), ExpenseCategory.groceries, 6400, 'Monthly groceries'),
    ExpenseEntry(DateTime(2026, 6, 10), ExpenseCategory.mobile, 699, 'Mobile recharge'),
    ExpenseEntry(DateTime(2026, 6, 12), ExpenseCategory.emi, 42500, 'Loan EMIs'),
  ];

  final emis = <EmiItem>[
    EmiItem('Personal Loan 1', 22500, DateTime(2026, 6, 28), false),
    EmiItem('Personal Loan 2', 16000, DateTime(2026, 7, 2), false),
    EmiItem('Home Loan', 41000, DateTime(2026, 7, 5), false),
    EmiItem('Airtel Finance', 3500, DateTime(2026, 6, 25), true),
  ];

  final cards = <CreditCardItem>[
    CreditCardItem('Axis Bank Credit Card', 72000, 19000, DateTime(2026, 6, 30)),
    CreditCardItem('HSBC Credit Card', 200000, 200000, DateTime(2026, 7, 4)),
  ];

  final debts = <DebtItem>[
    DebtItem('Personal Loan 1', 1200000, Color(0xFF0F766E)),
    DebtItem('Personal Loan 2', 900000, Color(0xFF2563EB)),
    DebtItem('Home Loan', 1800000, Color(0xFF7C3AED)),
    DebtItem('Airtel Finance', 45000, Color(0xFFF97316)),
    DebtItem('Axis Card', 19000, Color(0xFF14B8A6)),
    DebtItem('HSBC Card', 200000, Color(0xFFEF4444)),
  ];

  double get totalExpenses => expenses.fold(0, (sum, item) => sum + item.amount);
  double get totalDebt => debts.fold(0, (sum, item) => sum + item.amount);
  double get remainingCash => salary - totalExpenses;
  EmiItem get nextEmi => emis.where((e) => !e.isPaid).reduce((a, b) => a.dueDate.isBefore(b.dueDate) ? a : b);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(totalExpenses: totalExpenses, totalDebt: totalDebt, remainingCash: remainingCash, nextEmi: nextEmi, cards: cards),
      ExpensesPage(expenses: expenses),
      EmiPage(emis: emis, cards: cards, debts: debts),
      ReportsPage(expenses: expenses, debts: debts),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Paisa Planner'), actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_active_outlined))]),
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Expenses'),
          NavigationDestination(icon: Icon(Icons.credit_card_outlined), label: 'Debt'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Reports'),
        ],
      ),
      floatingActionButton: selectedIndex == 1 ? FloatingActionButton.extended(onPressed: () => _showAddExpenseSheet(context), icon: const Icon(Icons.add), label: const Text('Expense')) : null,
    );
  }

  void _showAddExpenseSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Add daily expense', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          TextField(decoration: InputDecoration(labelText: 'Amount', prefixText: '₹ ', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
          const SizedBox(height: 12),
          DropdownMenu<ExpenseCategory>(initialSelection: ExpenseCategory.food, label: const Text('Category'), dropdownMenuEntries: ExpenseCategory.values.map((e) => DropdownMenuEntry(value: e, label: e.label)).toList()),
          const SizedBox(height: 12),
          TextField(decoration: InputDecoration(labelText: 'Notes', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.cloud_upload_outlined), label: const Text('Save to Firebase')),
        ]),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.totalExpenses, required this.totalDebt, required this.remainingCash, required this.nextEmi, required this.cards});
  final double totalExpenses;
  final double totalDebt;
  final double remainingCash;
  final EmiItem nextEmi;
  final List<CreditCardItem> cards;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0F766E), Color(0xFF14B8A6)]), borderRadius: BorderRadius.circular(28)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Monthly salary', style: TextStyle(color: Colors.white70)),
          Text(currency.format(salary), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
          const SizedBox(height: 20),
          Wrap(spacing: 12, runSpacing: 12, children: [
            MetricChip('Expenses', currency.format(totalExpenses)),
            MetricChip('Debt', currency.format(totalDebt)),
            MetricChip('Cash left', currency.format(remainingCash)),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      SectionCard(title: 'Upcoming EMI due', child: ListTile(contentPadding: EdgeInsets.zero, leading: const CircleAvatar(child: Icon(Icons.event)), title: Text(nextEmi.loanName), subtitle: Text(DateFormat('dd MMM yyyy').format(nextEmi.dueDate)), trailing: Text(currency.format(nextEmi.amount), style: const TextStyle(fontWeight: FontWeight.w800)))),
      SectionCard(title: 'Credit utilization alerts', child: Column(children: cards.map((card) => CardUsage(card: card)).toList())),
      SectionCard(title: 'Connected bank accounts', child: const Wrap(spacing: 8, runSpacing: 8, children: [BankPill('HDFC Salary'), BankPill('Bank of Baroda'), BankPill('Axis Bank'), BankPill('Airtel Payments')]))
    ]);
  }
}

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key, required this.expenses});
  final List<ExpenseEntry> expenses;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Daily Expense Tracker', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    const SizedBox(height: 12),
    ...expenses.map((expense) => SectionCard(title: expense.category.label, child: ListTile(contentPadding: EdgeInsets.zero, title: Text(expense.notes), subtitle: Text(DateFormat('dd MMM yyyy').format(expense.date)), trailing: Text(currency.format(expense.amount), style: const TextStyle(fontWeight: FontWeight.w800)))))
  ]);
}

class EmiPage extends StatelessWidget {
  const EmiPage({super.key, required this.emis, required this.cards, required this.debts});
  final List<EmiItem> emis;
  final List<CreditCardItem> cards;
  final List<DebtItem> debts;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('EMI Tracker', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    ...emis.map((emi) => SectionCard(title: emi.loanName, child: ListTile(contentPadding: EdgeInsets.zero, title: Text(currency.format(emi.amount)), subtitle: Text('Due ${DateFormat('dd MMM yyyy').format(emi.dueDate)}'), trailing: Chip(label: Text(emi.isPaid ? 'Paid' : 'Pending'), backgroundColor: emi.isPaid ? Colors.green.shade50 : Colors.orange.shade50)))),
    const Text('Credit Card Tracker', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    ...cards.map((card) => SectionCard(title: card.name, child: CardUsage(card: card))),
    const Text('Debt Tracker', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    ...debts.map((debt) => ListTile(leading: CircleAvatar(backgroundColor: debt.color), title: Text(debt.name), trailing: Text(currency.format(debt.amount), style: const TextStyle(fontWeight: FontWeight.w800)))),
  ]);
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key, required this.expenses, required this.debts});
  final List<ExpenseEntry> expenses;
  final List<DebtItem> debts;
  @override
  Widget build(BuildContext context) {
    final categoryTotals = {for (final category in ExpenseCategory.values) category: expenses.where((e) => e.category == category).fold(0.0, (sum, item) => sum + item.amount)};
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Reports', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      SectionCard(title: 'Monthly spending chart', child: SizedBox(height: 180, child: BarChart(BarChartData(borderData: FlBorderData(show: false), titlesData: const FlTitlesData(leftTitles: AxisTitles(), topTitles: AxisTitles(), rightTitles: AxisTitles()), barGroups: List.generate(expenses.length, (i) => BarChartGroupData(x: i, barRods: [BarChartRodData(toY: expenses[i].amount / 1000, color: const Color(0xFF0F766E), width: 14, borderRadius: BorderRadius.circular(6))]))))),
      SectionCard(title: 'Expense category chart', child: SizedBox(height: 190, child: PieChart(PieChartData(sections: categoryTotals.entries.where((e) => e.value > 0).map((e) => PieChartSectionData(value: e.value, title: e.key.label, radius: 55)).toList()))),
      SectionCard(title: 'Debt reduction chart', child: Column(children: debts.map((debt) => ListTile(title: Text(debt.name), subtitle: LinearProgressIndicator(value: (1 - (debt.amount / 1800000)).clamp(0.05, 1.0).toDouble()), trailing: Text(currency.format(debt.amount)))).toList())),
      SectionCard(title: 'Notifications', child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('• EMI reminder 3 days before due date'), Text('• Credit card due reminder'), Text('• Monthly budget exceeded alert')]))
    ]);
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 14), child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)), const SizedBox(height: 10), child])));
}

class MetricChip extends StatelessWidget {
  const MetricChip(this.label, this.value, {super.key});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white70)), Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))]));
}

class BankPill extends StatelessWidget {
  const BankPill(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Chip(avatar: const Icon(Icons.account_balance, size: 18), label: Text(label));
}

class CardUsage extends StatelessWidget {
  const CardUsage({super.key, required this.card});
  final CreditCardItem card;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(card.name, style: const TextStyle(fontWeight: FontWeight.w700)), Text('${(card.utilization * 100).round()}%')]),
    const SizedBox(height: 8),
    LinearProgressIndicator(value: card.utilization.clamp(0.0, 1.0).toDouble(), minHeight: 10, borderRadius: BorderRadius.circular(20), color: card.utilization > .8 ? Colors.red : const Color(0xFF0F766E)),
    const SizedBox(height: 8),
    Text('${currency.format(card.outstanding)} outstanding of ${currency.format(card.limit)} limit • Due ${DateFormat('dd MMM').format(card.dueDate)}'),
  ]);
}

extension ExpenseCategoryLabel on ExpenseCategory {
  String get label => switch (this) {
        ExpenseCategory.food => 'Food',
        ExpenseCategory.travel => 'Travel',
        ExpenseCategory.groceries => 'Groceries',
        ExpenseCategory.mobile => 'Mobile',
        ExpenseCategory.rent => 'Rent',
        ExpenseCategory.emi => 'EMI',
        ExpenseCategory.other => 'Other',
      };
}
