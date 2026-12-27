import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../helpers/database_helper.dart';
import '../models/product_model.dart';
import 'manage_page.dart';
import 'package:kasirku51/colors.dart';
import '../components/product_image.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  late Future<List<ProductModel>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = DatabaseHelper().getProducts();
  }

  void _reload() {
    setState(() {
      _productsFuture = DatabaseHelper().getProducts();
    });
  }

  Future<void> _openForm([ProductModel? product]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ManagePage(produk: product)),
    );
    if (!mounted) return;
    _reload(); // tugas 5: daftar langsung ter-refresh
  }

  Future<void> _confirmDelete(ProductModel p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus "${p.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await DatabaseHelper().deleteProduct(p.id);
      if (!mounted) return;
      _reload(); // tugas 5
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${p.name} dihapus')),
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Produk'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: () => _openForm(),
          ),
        ],
      ),
      body: FutureBuilder<List<ProductModel>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final products = snapshot.data ?? [];
          if (products.isEmpty) {
            return const Center(child: Text('Belum ada produk.'));
          }
          return GridView.builder(
  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
  itemCount: products.length,
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: 3 / 4.4,
  ),
  itemBuilder: (context, index) {
    final p = products[index];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Appcolors.primary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Appcolors.primary),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ProductImage(url: p.image),
              ),
            ),
          ),
          Text(
            p.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            NumberFormat.currency(
              locale: 'id',
              symbol: 'Rp ',
              decimalDigits: 0,
            ).format(p.price),
          ),
          Text(
            'Stok ${p.stock.toStringAsFixed(0)} ${p.unit}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _openForm(p),
                  style: OutlinedButton.styleFrom(
                    fixedSize: const Size.fromHeight(32),
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text('Edit', style: TextStyle(fontSize: 12)),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(p),
              ),
            ],
          ),
        ],
      ),
    );
  },
);
        },
      ),
    );
  }
}
