import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقارير والتحليلات'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'المبيعات'),
              Tab(text: 'المخزون'),
              Tab(text: 'الأرباح'),
            ],
          ),
          actions: [
            IconButton(icon: const Icon(Icons.date_range), onPressed: () {}, tooltip: 'تصفية حسب التاريخ'),
            IconButton(icon: const Icon(Icons.download), onPressed: () {}, tooltip: 'تصدير PDF'),
          ],
        ),
        body: TabBarView(
          children: [_SalesReport(), _StockReport(), _ProfitReport()],
        ),
      ),
    );
  }
}

class _SalesReport extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: _ReportCard(title: 'اليوم', value: '1,250 د', change: '+12%', isPositive: true)),
            const SizedBox(width: 12),
            Expanded(child: _ReportCard(title: 'هذا الأسبوع', value: '8,400 د', change: '+5%', isPositive: true)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _ReportCard(title: 'هذا الشهر', value: '24,500 د', change: '-3%', isPositive: false)),
            const SizedBox(width: 12),
            Expanded(child: _ReportCard(title: 'إجمالي الطلبات', value: '342', change: '+8%', isPositive: true)),
          ]),
          const SizedBox(height: 24),
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey.shade900,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade800),
            ),
            child: const Center(child: Text('📊 منطقة رسم بياني للمبيعات', style: TextStyle(color: Colors.grey, fontSize: 16))),
          ),
          const SizedBox(height: 24),
          const Text('أكثر المنتجات مبيعاً', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...List.generate(5, (i) => ListTile(
            leading: CircleAvatar(backgroundColor: AppColors.primary.withValues(alpha: 0.15), child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold))),
            title: Text('منتج ${i + 1}', style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${(50 - i * 8)} وحدة مباعة'),
            trailing: Text('${(50 - i * 8) * 25} د', style: const TextStyle(fontWeight: FontWeight.bold)),
          )),
        ],
      ),
    );
  }
}

class _StockReport extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: _ReportCard(title: 'إجمالي المنتجات', value: '1,245', change: '', isPositive: true)),
            const SizedBox(width: 12),
            Expanded(child: _ReportCard(title: 'مخزون منخفض', value: '23', change: 'تنبيه!', isPositive: false)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _ReportCard(title: 'نفد المخزون', value: '5', change: 'حرج', isPositive: false)),
            const SizedBox(width: 12),
            Expanded(child: _ReportCard(title: 'قيمة المخزون', value: '156K د', change: '', isPositive: true)),
          ]),
          const SizedBox(height: 24),
          const Text('منتجات بمخزون منخفض', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...List.generate(5, (i) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(Icons.warning_amber, color: i < 2 ? AppColors.error : Colors.orange),
              title: Text('منتج ${i + 20}', style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(i % 2 == 0 ? 'المخزن الرئيسي' : 'مخزن الشرق'),
              trailing: Text('${i + 1} متبق', style: TextStyle(fontWeight: FontWeight.bold, color: i < 2 ? AppColors.error : Colors.orange)),
            ),
          )),
        ],
      ),
    );
  }
}

class _ProfitReport extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: _ReportCard(title: 'الإيرادات', value: '24,500 د', change: '+12%', isPositive: true)),
            const SizedBox(width: 12),
            Expanded(child: _ReportCard(title: 'التكاليف', value: '16,200 د', change: '', isPositive: true)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _ReportCard(title: 'إجمالي الربح', value: '8,300 د', change: '+18%', isPositive: true)),
            const SizedBox(width: 12),
            Expanded(child: _ReportCard(title: 'هامش الربح', value: '33.8%', change: '+2%', isPositive: true)),
          ]),
          const SizedBox(height: 24),
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey.shade900,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade800),
            ),
            child: const Center(child: Text('📈 منطقة رسم بياني للأرباح', style: TextStyle(color: Colors.grey, fontSize: 16))),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title, value, change;
  final bool isPositive;
  const _ReportCard({required this.title, required this.value, required this.change, required this.isPositive});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            if (change.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(change, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isPositive ? AppColors.success : AppColors.error)),
            ],
          ],
        ),
      ),
    );
  }
}
