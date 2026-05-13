import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/search_provider.dart';
import '../providers/cart_provider.dart';
import '../models/product_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  final _debounce = ValueNotifier<String>('');

  @override
  void initState() {
    super.initState();
    _debounce.addListener(() {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (_debounce.value == _searchCtrl.text) {
          context.read<SearchProvider>().search(_searchCtrl.text);
        }
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF3),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Cari Produk',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3B6D11))),
                  const Text('Cari dan tambahkan ke daftar belanja',
                      style: TextStyle(
                          color: Color(0xFF639922), fontSize: 13)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => _debounce.value = v,
                    decoration: InputDecoration(
                      hintText: 'Cari produk... (Indomie, susu, dll)',
                      prefixIcon: const Icon(Icons.search,
                          color: Color(0xFF639922)),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                context
                                    .read<SearchProvider>()
                                    .clear();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: Color(0xFF3B6D11), width: 2)),
                    ),
                  ),
                ],
              ),
            ),

            // Info active list
            if (cart.activeList != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3DE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shopping_bag_outlined,
                          color: Color(0xFF3B6D11), size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Menambahkan ke: ${cart.activeList!.title}',
                          style: const TextStyle(
                              color: Color(0xFF3B6D11),
                              fontSize: 12,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),

            // Results
            Expanded(
              child: search.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF3B6D11)))
                  : search.error.isNotEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Icon(Icons.wifi_off,
                                  color: Colors.grey.shade300,
                                  size: 48),
                              const SizedBox(height: 12),
                              Text(search.error,
                                  style: TextStyle(
                                      color: Colors.grey.shade400)),
                            ],
                          ),
                        )
                      : search.results.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.search,
                                      size: 64,
                                      color: Colors.grey.shade300),
                                  const SizedBox(height: 12),
                                  Text(
                                    _searchCtrl.text.isEmpty
                                        ? 'Ketik nama produk untuk mencari'
                                        : 'Produk tidak ditemukan',
                                    style: TextStyle(
                                        color: Colors.grey.shade400),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 8),
                              itemCount: search.results.length,
                              itemBuilder: (ctx, i) =>
                                  _ProductCard(
                                product: search.results[i],
                                onAdd: cart.activeList == null
    ? null
    : () async {
        final qtyCtrl =
            TextEditingController(text: '1');

        final priceCtrl =
            TextEditingController();

        final result = await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(16),
            ),
            title: Text(
              search.results[i].name,
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: qtyCtrl,
                  keyboardType:
                      TextInputType.number,
                  decoration:
                      const InputDecoration(
                    labelText: 'Jumlah',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  keyboardType:
                      TextInputType.number,
                  decoration:
                      const InputDecoration(
                    labelText:
                        'Estimasi Harga',
                    prefixText: 'Rp ',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx, true);
                },
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF3B6D11),
                  foregroundColor:
                      Colors.white,
                ),
                child: const Text(
                    'Tambahkan'),
              ),
            ],
          ),
        );

        if (result == true) {
          await cart.addFromProduct(
            search.results[i],
            quantity:
                int.tryParse(qtyCtrl.text) ?? 1,
            price: double.tryParse(
      priceCtrl.text
          .replaceAll('.', '')
          .replaceAll(',', ''),
    ) ??
    0,
          );

          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(
              SnackBar(
                content: Text(
                  '${search.results[i].name} ditambahkan!',
                ),
                backgroundColor:
                    const Color(0xFF3B6D11),
              ),
            );
          }
        }
      },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onAdd;

  const _ProductCard({required this.product, this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: product.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    placeholder: (ctx, url) => Container(
                      width: 64,
                      height: 64,
                      color: const Color(0xFFEAF3DE),
                      child: const Icon(Icons.image_outlined,
                          color: Color(0xFF639922)),
                    ),
                    errorWidget: (ctx, url, err) => Container(
                      width: 64,
                      height: 64,
                      color: const Color(0xFFEAF3DE),
                      child: const Icon(Icons.broken_image_outlined,
                          color: Color(0xFF639922)),
                    ),
                  )
                : Container(
                    width: 64,
                    height: 64,
                    color: const Color(0xFFEAF3DE),
                    child: const Icon(Icons.inventory_2_outlined,
                        color: Color(0xFF639922)),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (product.brand.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(product.brand,
                      style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11)),
                ],
                if (product.category.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3DE),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      product.category,
                      style: const TextStyle(
                          color: Color(0xFF3B6D11),
                          fontSize: 10),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              backgroundColor: onAdd != null
                  ? const Color(0xFF3B6D11)
                  : Colors.grey.shade300,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('+ Add',
                style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}