import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';

class StoreDetailScreen extends StatefulWidget {
  final String storeId;
  final String storeName;

  const StoreDetailScreen({super.key, required this.storeId, required this.storeName});

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<Map<String, dynamic>> _products = [];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      // 1. Fetch stock levels for this specific store
      final stockData = await _supabase
          .from('stock_levels')
          .select('quantity, products(*)')
          .eq('location_id', widget.storeId);

      if (mounted) {
        setState(() {
          _products = List<Map<String, dynamic>>.from(stockData);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching products: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAddProductDialog() {
    // Basic dialog to simulate adding a new product directly to this store
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة منتج جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم المنتج')),
              const SizedBox(height: 12),
              TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر البيع')),
              const SizedBox(height: 12),
              TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية الأولية')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              Navigator.pop(ctx);
              
              try {
                final user = _supabase.auth.currentUser;
                final profile = await _supabase.from('profiles').select('company_id').eq('id', user!.id).single();
                
                // 1. Create Product
                final productRes = await _supabase.from('products').insert({
                  'company_id': profile['company_id'],
                  'name': nameCtrl.text.trim(),
                  'sale_price': double.tryParse(priceCtrl.text) ?? 0,
                }).select().single();

                // 2. Add Stock to this Store
                await _supabase.from('stock_levels').insert({
                  'location_id': widget.storeId,
                  'product_id': productRes['id'],
                  'quantity': int.tryParse(qtyCtrl.text) ?? 0,
                });

                _fetchProducts();
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('متجر: ${widget.storeName}', style: const TextStyle(fontSize: 18)),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _showAddProductDialog),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade600),
                      const SizedBox(height: 16),
                      const Text('لا توجد منتجات في هذا المتجر', style: TextStyle(fontSize: 18)),
                      TextButton.icon(
                        onPressed: _showAddProductDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة منتج'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _products.length,
                  itemBuilder: (ctx, i) {
                    final item = _products[i];
                    final product = item['products'];
                    final quantity = item['quantity'];
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          width: 48, height: 48,
                          decoration: BoxDecoration(color: Colors.grey.shade800, borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.image, color: Colors.white54),
                        ),
                        title: Text(product['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('السعر: ${product['sale_price']} د'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('المخزون', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            Text('$quantity', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: quantity < 5 ? AppColors.error : AppColors.success)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
