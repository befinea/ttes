import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';

class AddTransactionDialog extends StatefulWidget {
  final String transactionType; // 'import' or 'export'
  const AddTransactionDialog({super.key, required this.transactionType});

  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;
  
  List<Map<String, dynamic>> _locations = [];
  List<Map<String, dynamic>> _entities = [];
  List<Map<String, dynamic>> _products = [];

  String? _selectedLocationId;
  String? _selectedEntityId;
  String? _selectedProductId;
  
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchDropdownData();
  }

  Future<void> _fetchDropdownData() async {
    final companyId = (await _supabase.from('profiles').select('company_id').eq('id', _supabase.auth.currentUser!.id).single())['company_id'];
    
    // Fetch Warehouses/Stores
    final locs = await _supabase.from('locations').select().eq('company_id', companyId);
    // Fetch Suppliers (for import) or Customers (for export)
    final ents = await _supabase.from('external_entities').select().eq('company_id', companyId).eq('type', widget.transactionType == 'import' ? 'supplier' : 'customer');
    // Fetch Products
    final prods = await _supabase.from('products').select().eq('company_id', companyId).eq('is_active', true);

    if (mounted) {
      setState(() {
        _locations = List<Map<String, dynamic>>.from(locs);
        _entities = List<Map<String, dynamic>>.from(ents);
        _products = List<Map<String, dynamic>>.from(prods);
      });
    }
  }

  Future<void> _save() async {
    if (_selectedLocationId == null || _selectedProductId == null || _qtyCtrl.text.isEmpty || _priceCtrl.text.isEmpty) return;
    setState(() => _isLoading = true);

    try {
      final user = _supabase.auth.currentUser;
      final companyId = (await _supabase.from('profiles').select('company_id').eq('id', user!.id).single())['company_id'];
      
      final qty = int.parse(_qtyCtrl.text);
      final price = double.parse(_priceCtrl.text);

      // 1. Create Transaction Document
      final trans = await _supabase.from('transactions').insert({
        'company_id': companyId,
        'location_id': _selectedLocationId,
        'performed_by': user.id,
        'external_entity_id': _selectedEntityId,
        'type': widget.transactionType,
        'total_amount': qty * price,
      }).select().single();

      // 2. Add Transaction Items (This triggers the stock update function in Supabase)
      await _supabase.from('transaction_items').insert({
        'transaction_id': trans['id'],
        'product_id': _selectedProductId,
        'quantity': qty,
        'unit_price': price,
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
    final isImport = widget.transactionType == 'import';
    final title = isImport ? 'وارد جديد' : 'صادر جديد';

    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'تحديد المخزن/المتجر'),
              value: _selectedLocationId,
              items: _locations.map((e) => DropdownMenuItem<String>(value: e['id'], child: Text(e['name']))).toList(),
              onChanged: (v) => setState(() => _selectedLocationId = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: isImport ? 'تحديد المورد (اختياري)' : 'تحديد العميل/المندوب (اختياري)'),
              value: _selectedEntityId,
              items: _entities.map((e) => DropdownMenuItem<String>(value: e['id'], child: Text(e['name']))).toList(),
              onChanged: (v) => setState(() => _selectedEntityId = v),
            ),
            const Divider(height: 32),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'اختيار المنتج'),
              value: _selectedProductId,
              items: _products.map((e) => DropdownMenuItem<String>(value: e['id'], child: Text(e['name']))).toList(),
              onChanged: (v) => setState(() => _selectedProductId = v),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: _qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية'))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: _priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر الوحدة'))),
              ],
            ),
          ],
        ),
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
