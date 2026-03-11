import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../ui/widgets/atoms.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
          const CircleAvatar(radius: 16, child: Icon(Icons.person, size: 18)),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText('مساء الخير، المدير', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            AppText('إليك نظرة عامة على النشاط', style: theme.textTheme.bodyMedium, color: AppColors.textSecondaryDark),
            const SizedBox(height: 24),

            // Stats Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _StatCard(title: 'إجمالي المبيعات', value: '24,500 د', icon: Icons.attach_money, color: AppColors.primary),
                _StatCard(title: 'المنتجات', value: '1,245', icon: Icons.inventory_2, color: AppColors.secondary),
                _StatCard(title: 'مخزون منخفض', value: '23', icon: Icons.warning_amber, color: AppColors.error),
                _StatCard(title: 'مهام معلقة', value: '8', icon: Icons.task_alt, color: AppColors.success),
              ],
            ),

            const SizedBox(height: 28),

            AppText('إجراءات سريعة', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.85,
              children: [
                _QuickAction(icon: Icons.add_box_rounded, label: 'إضافة سريعة', color: AppColors.primary, onTap: () {}),
                _QuickAction(icon: Icons.point_of_sale, label: 'بيع جديد', color: AppColors.success, onTap: () {}),
                _QuickAction(icon: Icons.download_rounded, label: 'وارد', color: Colors.blue, onTap: () {}),
                _QuickAction(icon: Icons.upload_rounded, label: 'صادر', color: Colors.orange, onTap: () {}),
                _QuickAction(icon: Icons.swap_horiz, label: 'نقل مخزون', color: Colors.purple, onTap: () {}),
                _QuickAction(icon: Icons.people_alt, label: 'الموردون', color: Colors.teal, onTap: () {}),
                _QuickAction(icon: Icons.print_rounded, label: 'طباعة BC', color: Colors.indigo, onTap: () {}),
                _QuickAction(icon: Icons.task, label: 'المهام', color: Colors.brown, onTap: () {}),
              ],
            ),

            const SizedBox(height: 28),

            AppText('آخر النشاطات', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            ...List.generate(5, (i) => _ActivityTile(
              title: i % 2 == 0 ? 'بيعية #${1000 + i}' : 'وارد #${500 + i}',
              subtitle: i % 2 == 0 ? 'متجر أ • ${i + 3} منتجات' : 'المخزن الرئيسي • ${(i + 1) * 12} وحدة',
              amount: i % 2 == 0 ? '${(i + 1) * 45} د' : '+${(i + 1) * 20} وحدة',
              icon: i % 2 == 0 ? Icons.shopping_cart : Icons.download,
              color: i % 2 == 0 ? AppColors.success : Colors.blue,
            )),

            const SizedBox(height: 100), // FAB spacing
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 22),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final String title, subtitle, amount;
  final IconData icon;
  final Color color;
  const _ActivityTile({required this.title, required this.subtitle, required this.amount, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      trailing: Text(amount, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
    );
  }
}
