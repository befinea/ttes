import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class OperationsScreen extends StatelessWidget {
  const OperationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('العمليات'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.flash_on), text: 'إضافة سريعة'),
              Tab(icon: Icon(Icons.download_rounded), text: 'الواردات'),
              Tab(icon: Icon(Icons.upload_rounded), text: 'الصادرات'),
              Tab(icon: Icon(Icons.people_alt_rounded), text: 'الموردون'),
              Tab(icon: Icon(Icons.task_alt_rounded), text: 'المهام'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _QuickAddTab(),
            _TransactionListTab(type: 'import'),
            _TransactionListTab(type: 'export'),
            _SuppliersTab(),
            _TasksTab(),
          ],
        ),
      ),
    );
  }
}

class _QuickAddTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('إضافة سريعة', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('أضف منتجاً أو عملية أو مورداً بسرعة.', style: TextStyle(color: Colors.grey.shade500)),
          const SizedBox(height: 24),
          _QuickAddCard(icon: Icons.inventory_2, title: 'منتج جديد', subtitle: 'أضف منتجاً لكتالوجك', color: AppColors.primary, onTap: () {}),
          _QuickAddCard(icon: Icons.download, title: 'وارد جديد', subtitle: 'سجّل بضاعة واردة', color: Colors.blue, onTap: () {}),
          _QuickAddCard(icon: Icons.upload, title: 'صادر جديد', subtitle: 'سجّل بضاعة صادرة', color: Colors.orange, onTap: () {}),
          _QuickAddCard(icon: Icons.swap_horiz, title: 'نقل مخزون', subtitle: 'انقل بضاعة بين المواقع', color: Colors.purple, onTap: () {}),
          _QuickAddCard(icon: Icons.person_add, title: 'مورد جديد', subtitle: 'أضف مورداً أو مندوباً', color: Colors.teal, onTap: () {}),
          _QuickAddCard(icon: Icons.tune, title: 'تعديل مخزون', subtitle: 'صحح الكمية يدوياً', color: Colors.brown, onTap: () {}),
        ],
      ),
    );
  }
}

class _QuickAddCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const _QuickAddCard({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
        trailing: const Icon(Icons.arrow_back_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

class _TransactionListTab extends StatelessWidget {
  final String type;
  const _TransactionListTab({required this.type});

  @override
  Widget build(BuildContext context) {
    final isImport = type == 'import';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: isImport ? 'بحث في الواردات...' : 'بحث في الصادرات...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add, size: 18),
                label: const Text('جديد'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 10,
            itemBuilder: (ctx, i) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (isImport ? Colors.blue : Colors.orange).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(isImport ? Icons.download : Icons.upload, color: isImport ? Colors.blue : Colors.orange),
                  ),
                  title: Text('${isImport ? 'وارد' : 'صادر'}-${1000 + i}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${isImport ? 'مورد' : 'عميل'} ${i + 1} • ${3 + i} بنود'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${(i + 1) * 250} د', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('منذ يومين', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SuppliersTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      itemBuilder: (ctx, i) {
        final isDelegate = i % 3 == 0;
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: (isDelegate ? Colors.teal : Colors.indigo).withValues(alpha: 0.15),
              child: Icon(isDelegate ? Icons.support_agent : Icons.local_shipping, color: isDelegate ? Colors.teal : Colors.indigo),
            ),
            title: Text('${isDelegate ? 'مندوب' : 'مورد'} ${i + 1}', style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(isDelegate ? 'مندوب مبيعات' : 'مورد بضائع'),
            trailing: IconButton(icon: const Icon(Icons.phone), onPressed: () {}),
          ),
        );
      },
    );
  }
}

class _TasksTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final taskNames = ['إعادة تعبئة متجر أ', 'جرد مخزن ب', 'تسليم طلبية #44', 'تحديث الأسعار', 'التحقق من الشحنة'];
    final statuses = ['pending', 'in_progress', 'completed', 'pending', 'in_progress'];
    final statusLabels = {'pending': 'معلق', 'in_progress': 'جارٍ', 'completed': 'مكتمل'};
    final colors = {'pending': Colors.orange, 'in_progress': Colors.blue, 'completed': AppColors.success};

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Expanded(child: Text('لوحة المهام', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
              ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.add, size: 18), label: const Text('مهمة جديدة')),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: taskNames.length,
            itemBuilder: (ctx, i) {
              final status = statuses[i];
              final color = colors[status]!;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Checkbox(
                    value: status == 'completed',
                    onChanged: (_) {},
                    activeColor: AppColors.success,
                  ),
                  title: Text('مهمة ${i + 1}: ${taskNames[i]}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: status == 'completed' ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text('موكلة إلى موظف ${i + 1}'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                    child: Text(statusLabels[status]!, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
