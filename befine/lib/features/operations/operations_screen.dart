import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import 'widgets/add_entity_dialog.dart';
import 'widgets/add_transaction_dialog.dart';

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
          _QuickAddCard(icon: Icons.download, title: 'وارد جديد', subtitle: 'سجّل بضاعة واردة', color: Colors.blue, onTap: () => showDialog(context: context, builder: (_) => const AddTransactionDialog(transactionType: 'import'))),
          _QuickAddCard(icon: Icons.upload, title: 'صادر جديد', subtitle: 'سجّل بضاعة صادرة', color: Colors.orange, onTap: () => showDialog(context: context, builder: (_) => const AddTransactionDialog(transactionType: 'export'))),
          _QuickAddCard(icon: Icons.swap_horiz, title: 'نقل مخزون', subtitle: 'انقل بضاعة بين المواقع', color: Colors.purple, onTap: () {}),
          _QuickAddCard(icon: Icons.person_add, title: 'مورد جديد', subtitle: 'أضف مورداً', color: Colors.teal, onTap: () => showDialog(context: context, builder: (_) => const AddEntityDialog(entityType: 'supplier'))),
          _QuickAddCard(icon: Icons.support_agent, title: 'مندوب جديد', subtitle: 'أضف مندوباً', color: Colors.indigo, onTap: () => showDialog(context: context, builder: (_) => const AddEntityDialog(entityType: 'delegate'))),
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

class _TransactionListTab extends StatefulWidget {
  final String type;
  const _TransactionListTab({required this.type});
  @override
  State<_TransactionListTab> createState() => _TransactionListTabState();
}

class _TransactionListTabState extends State<_TransactionListTab> {
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    try {
      final sb = Supabase.instance.client;
      final uid = sb.auth.currentUser?.id;
      if (uid == null) return;
      final cid = (await sb.from('profiles').select('company_id').eq('id', uid).single())['company_id'];
      final data = await sb.from('transactions').select('*, external_entities(name)').eq('company_id', cid).eq('type', widget.type).order('created_at', ascending: false).limit(50);
      if (mounted) setState(() { _items = List<Map<String, dynamic>>.from(data); _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final isImport = widget.type == 'import';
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
                onPressed: () async {
                  final result = await showDialog(context: context, builder: (_) => AddTransactionDialog(transactionType: widget.type));
                  if (result == true) _fetch();
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('جديد'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
              ? Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(isImport ? Icons.download_outlined : Icons.upload_outlined, size: 56, color: Colors.grey.shade600),
                    const SizedBox(height: 12),
                    Text(isImport ? 'لا توجد واردات بعد' : 'لا توجد صادرات بعد', style: const TextStyle(fontSize: 16)),
                  ],
                ))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _items.length,
                  itemBuilder: (ctx, i) {
                    final item = _items[i];
                    final entity = item['external_entities'];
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
                        title: Text(entity != null ? entity['name'] : (isImport ? 'وارد غير محدد' : 'صادر غير محدد'), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('المبلغ: ${item['total_amount']} د'),
                        trailing: Text(item['created_at'].toString().substring(0, 10), style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _SuppliersTab extends StatefulWidget {
  @override
  State<_SuppliersTab> createState() => _SuppliersTabState();
}

class _SuppliersTabState extends State<_SuppliersTab> {
  List<Map<String, dynamic>> _entities = [];
  bool _isLoading = true;

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    try {
      final sb = Supabase.instance.client;
      final uid = sb.auth.currentUser?.id;
      if (uid == null) return;
      final cid = (await sb.from('profiles').select('company_id').eq('id', uid).single())['company_id'];
      final data = await sb.from('external_entities').select().eq('company_id', cid).inFilter('type', ['supplier', 'delegate']).order('name');
      if (mounted) setState(() { _entities = List<Map<String, dynamic>>.from(data); _isLoading = false; });
    } catch (_) { if (mounted) setState(() => _isLoading = false); }
  }

  Future<void> _showAddDialog(String type) async {
    final result = await showDialog(context: context, builder: (_) => AddEntityDialog(entityType: type));
    if (result == true) _fetch();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              const Expanded(child: Text('الموردون والمندوبون', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
              TextButton.icon(onPressed: () => _showAddDialog('supplier'), icon: const Icon(Icons.add, size: 16), label: const Text('مورد')),
              TextButton.icon(onPressed: () => _showAddDialog('delegate'), icon: const Icon(Icons.add, size: 16), label: const Text('مندوب')),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _entities.isEmpty
              ? Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline, size: 56, color: Colors.grey.shade600),
                    const SizedBox(height: 12),
                    const Text('لا يوجد موردون أو مندوبون حتى الآن', style: TextStyle(fontSize: 16)),
                  ],
                ))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _entities.length,
                  itemBuilder: (ctx, i) {
                    final entity = _entities[i];
                    final isDelegate = entity['type'] == 'delegate';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: (isDelegate ? Colors.indigo : Colors.teal).withValues(alpha: 0.15),
                          child: Icon(isDelegate ? Icons.support_agent : Icons.local_shipping, color: isDelegate ? Colors.indigo : Colors.teal),
                        ),
                        title: Text(entity['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(isDelegate ? 'مندوب مبيعات' : 'مورد بضائع'),
                        trailing: entity['contact_info'] != null && entity['contact_info'].toString().isNotEmpty
                          ? IconButton(icon: const Icon(Icons.phone), onPressed: () {})
                          : null,
                      ),
                    );
                  },
                ),
        ),
      ],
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
