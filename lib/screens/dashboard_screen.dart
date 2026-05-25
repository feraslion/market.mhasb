import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../utils/format_utils.dart';

class DashboardScreen extends StatefulWidget {
  final void Function(int index)? onNavigate;

  const DashboardScreen({super.key, this.onNavigate});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final db = DatabaseHelper();
  Map<String, dynamic>? summary;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final data = await db.getDashboardSummary();
    setState(() => summary = data);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadSummary,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('مرحباً بك في النظام المحاسبي',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('ملخص الشهر الحالي',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600])),
          const SizedBox(height: 24),
          if (summary != null) ...[
            _buildSummaryGrid(),
            const SizedBox(height: 24),
            _buildQuickActions(context),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildCard('إجمالي المبيعات', FormatUtils.currency(summary!['monthly_sales']),
            Icons.trending_up, Colors.green),
        _buildCard('إجمالي المشتريات',
            FormatUtils.currency(summary!['monthly_purchases']),
            Icons.shopping_cart, Colors.orange),
        _buildCard('عدد العملاء', '${summary!['customer_count']}',
            Icons.people, Colors.blue),
        _buildCard('عدد الموردين', '${summary!['supplier_count']}',
            Icons.person_add, Colors.purple),
      ],
    );
  }

  Widget _buildCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const Spacer(),
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            Text(value,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('إجراءات سريعة',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.add_circle, size: 18),
              label: const Text('قيد يومية'),
              onPressed: () => _navigateTo(context, 2),
            ),
            ActionChip(
              avatar: const Icon(Icons.receipt_long, size: 18),
              label: const Text('فاتورة جديدة'),
              onPressed: () => _navigateTo(context, 3),
            ),
            ActionChip(
              avatar: const Icon(Icons.assessment, size: 18),
              label: const Text('ميزان المراجعة'),
              onPressed: () => _navigateToReport(context, 'trial_balance'),
            ),
            ActionChip(
              avatar: const Icon(Icons.account_balance, size: 18),
              label: const Text('دليل الحسابات'),
              onPressed: () => _navigateTo(context, 1),
            ),
          ],
        ),
      ],
    );
  }

  void _navigateTo(BuildContext context, int index) {
    widget.onNavigate?.call(index);
  }

  void _navigateToReport(BuildContext context, String report) {}
}
