import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';

class AddEntityDialog extends StatefulWidget {
  final String entityType; // 'supplier' or 'delegate'
  const AddEntityDialog({super.key, required this.entityType});

  @override
  State<AddEntityDialog> createState() => _AddEntityDialogState();
}

class _AddEntityDialogState extends State<AddEntityDialog> {
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  bool _isLoading = false;

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('المستخدم غير مسجل الدخول');

      final profile = await supabase.from('profiles').select('company_id').eq('id', user.id).single();
      
      await supabase.from('external_entities').insert({
        'company_id': profile['company_id'],
        'name': _nameCtrl.text.trim(),
        'contact_info': _contactCtrl.text.trim(),
        'type': widget.entityType,
      });

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: AppColors.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.entityType == 'supplier' ? 'مورد' : 'مندوب';
    
    return AlertDialog(
      title: Text('إضافة $title جديد'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'اسم ال$title')),
          const SizedBox(height: 12),
          TextField(controller: _contactCtrl, decoration: const InputDecoration(labelText: 'رقم الهاتف / للتواصل')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        ElevatedButton(
          onPressed: _isLoading ? null : _save,
          child: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('حفظ'),
        ),
      ],
    );
  }
}
