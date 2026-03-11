import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final List<Map<String, dynamic>> _cartItems = [];
  double _total = 0;

  void _addItem(String name, double price) {
    setState(() {
      final existing = _cartItems.indexWhere((item) => item['name'] == name);
      if (existing != -1) {
        _cartItems[existing]['qty']++;
      } else {
        _cartItems.add({'name': name, 'price': price, 'qty': 1});
      }
      _recalcTotal();
    });
  }

  void _removeItem(int index) {
    setState(() {
      _cartItems.removeAt(index);
      _recalcTotal();
    });
  }

  void _recalcTotal() {
    _total = _cartItems.fold(0, (sum, item) => sum + (item['price'] as double) * (item['qty'] as int));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('نقطة البيع'),
        actions: [
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.history, size: 18),
            label: const Text('السجل'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Scanner Area
          Expanded(
            flex: 2,
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.qr_code_scanner_rounded, size: 80, color: Colors.white24),
                      SizedBox(height: 12),
                      Text('اضغط لمسح الباركود أو ابحث عن منتج', style: TextStyle(color: Colors.white54, fontSize: 14)),
                    ],
                  ),
                  Positioned(
                    top: 12, left: 12, right: 12,
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'ابحث بالاسم أو الباركود...',
                        hintStyle: const TextStyle(color: Colors.white38),
                        prefixIcon: const Icon(Icons.search, color: Colors.white38),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.1),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      ),
                      onSubmitted: (value) {
                        if (value.isNotEmpty) _addItem(value, 25.0);
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 12, left: 12, right: 12,
                    child: Row(
                      children: [
                        _QuickProductChip(name: 'منتج أ', price: 15, onTap: () => _addItem('منتج أ', 15)),
                        const SizedBox(width: 8),
                        _QuickProductChip(name: 'منتج ب', price: 25, onTap: () => _addItem('منتج ب', 25)),
                        const SizedBox(width: 8),
                        _QuickProductChip(name: 'منتج ج', price: 40, onTap: () => _addItem('منتج ج', 40)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Cart
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, -4))],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('سلة المشتريات (${_cartItems.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        if (_cartItems.isNotEmpty)
                          TextButton(
                            onPressed: () => setState(() { _cartItems.clear(); _total = 0; }),
                            child: const Text('مسح الكل', style: TextStyle(color: AppColors.error)),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _cartItems.isEmpty
                        ? const Center(child: Text('امسح أو أضف منتجات للسلة', style: TextStyle(color: Colors.grey)))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _cartItems.length,
                            itemBuilder: (ctx, i) {
                              final item = _cartItems[i];
                              return Dismissible(
                                key: ValueKey('${item['name']}_$i'),
                                direction: DismissDirection.startToEnd,
                                background: Container(
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.only(left: 20),
                                  color: AppColors.error.withValues(alpha: 0.1),
                                  child: const Icon(Icons.delete, color: AppColors.error),
                                ),
                                onDismissed: (_) => _removeItem(i),
                                child: ListTile(
                                  title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                                  subtitle: Text('${item['price']} د × ${item['qty']}'),
                                  trailing: Text(
                                    '${((item['price'] as double) * (item['qty'] as int)).toStringAsFixed(2)} د',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(top: BorderSide(color: Colors.grey.shade800)),
                    ),
                    child: SafeArea(
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('الإجمالي', style: TextStyle(color: Colors.grey, fontSize: 13)),
                              Text('${_total.toStringAsFixed(2)} د', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: SizedBox(
                              height: 56,
                              child: ElevatedButton.icon(
                                onPressed: _cartItems.isEmpty ? null : () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('تمت عملية البيع بنجاح!'), backgroundColor: AppColors.success),
                                  );
                                  setState(() { _cartItems.clear(); _total = 0; });
                                },
                                icon: const Icon(Icons.check_circle),
                                label: const Text('إتمام البيع', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickProductChip extends StatelessWidget {
  final String name;
  final double price;
  final VoidCallback onTap;
  const _QuickProductChip({required this.name, required this.price, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(name, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Text('$price د', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
