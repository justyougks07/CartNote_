import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item_model.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _showEditDialog(
      BuildContext context, CartItemModel item) {
    final qtyCtrl =
        TextEditingController(text: item.quantity.toString());
    final priceCtrl = TextEditingController(
        text: item.priceEstimate.toStringAsFixed(0));
    final noteCtrl =
        TextEditingController(text: item.note);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom:
              MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.productName,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Jumlah',
                      border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Harga (Rp)',
                      border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              decoration: InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                item.quantity =
                    int.tryParse(qtyCtrl.text) ?? 1;
                item.priceEstimate =
                    double.tryParse(priceCtrl.text) ?? 0;
                item.note = noteCtrl.text;
                context
                    .read<CartProvider>()
                    .updateItem(item);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B6D11),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(12)),
                padding:
                    const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Simpan',
                  style:
                      TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    if (cart.activeList == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7FAF3),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_outlined,
                    size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text('Belum ada daftar belanja aktif',
                    style: TextStyle(
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                const Text(
                  'Buat daftar baru di halaman Home',
                  style: TextStyle(
                      color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF3),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text('Daftar Belanja',
                                style: TextStyle(
                                    fontSize: 22,
                                    fontWeight:
                                        FontWeight.bold,
                                    color:
                                        Color(0xFF3B6D11))),
                            Text(
                              cart.activeList!.title,
                              style: const TextStyle(
                                  color: Color(0xFF639922),
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: cart.totalItems == 0
                            ? null
                            : () async {
                                final confirm =
                                    await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) =>
                                      AlertDialog(
                                    title: const Text(
                                        'Selesaikan Belanja?'),
                                    content: const Text(
                                        'Daftar ini akan dipindahkan ke riwayat.'),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(
                                                  ctx, false),
                                          child: const Text(
                                              'Batal')),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.pop(
                                                ctx, true),
                                        style: ElevatedButton
                                            .styleFrom(
                                          backgroundColor:
                                              const Color(
                                                  0xFF3B6D11),
                                        ),
                                        child: const Text(
                                            'Selesai',
                                            style: TextStyle(
                                                color: Colors
                                                    .white)),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await cart.completeList();
                                }
                              },
                        icon: const Icon(Icons.check_circle,
                            size: 16),
                        label: const Text('Selesai'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFF3B6D11),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(10)),
                          padding:
                              const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Progress
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
  borderRadius:
      BorderRadius.circular(10),
  child: LinearProgressIndicator(
    value: cart.progress,
    backgroundColor:
        const Color(0xFFEAF3DE),
    color: const Color(0xFF3B6D11),
    minHeight: 8,
  ),
),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${cart.checkedItems}/${cart.totalItems}',
                        style: const TextStyle(
                            color: Color(0xFF3B6D11),
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Total
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3DE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.monetization_on_outlined,
                        color: Color(0xFF3B6D11), size: 18),
                    const SizedBox(width: 8),
                    const Text('Total Estimasi:',
                        style: TextStyle(
                            color: Color(0xFF3B6D11),
                            fontSize: 13)),
                    const Spacer(),
                    Text(
                      'Rp${NumberFormat('#,###').format(cart.totalEstimate)}',
                      style: const TextStyle(
                          color: Color(0xFF3B6D11),
                          fontWeight: FontWeight.bold,
                          fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // List items
            Expanded(
              child: cart.items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_shopping_cart,
                              size: 64,
                              color: Colors.grey.shade300),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada item. Cari produk\ndi tab Search!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.grey.shade400),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      itemCount: cart.items.length,
                      itemBuilder: (ctx, i) {
                        final item = cart.items[i];
                        return Dismissible(
                          key: Key(item.id),
                          direction:
                              DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(
                                right: 20),
                            decoration: BoxDecoration(
                              color: Colors.red.shade400,
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.delete,
                                color: Colors.white),
                          ),
                          onDismissed: (_) =>
                              cart.deleteItem(item.id),
                          child: Container(
                            margin: const EdgeInsets.only(
                                bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: item.isChecked
                                  ? const Color(0xFFF0F7E8)
                                  : Colors.white,
                              borderRadius:
                                  BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withOpacity(0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                )
                              ],
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () =>
                                      cart.toggleItem(item),
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: item.isChecked
                                          ? const Color(
                                              0xFF3B6D11)
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: item.isChecked
                                            ? const Color(
                                                0xFF3B6D11)
                                            : Colors
                                                .grey.shade300,
                                        width: 2,
                                      ),
                                      borderRadius:
                                          BorderRadius.circular(
                                              6),
                                    ),
                                    child: item.isChecked
                                        ? const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 16)
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (item.imageUrl.isNotEmpty)
                                  ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(
                                            8),
                                    child: CachedNetworkImage(
                                      imageUrl: item.imageUrl,
                                      width: 48,
                                      height: 48,
                                      fit: BoxFit.cover,
                                      errorWidget:
                                          (ctx, url, err) =>
                                              Container(
                                        width: 48,
                                        height: 48,
                                        color: const Color(
                                            0xFFEAF3DE),
                                        child: const Icon(
                                          Icons.image_outlined,
                                          color:
                                              Color(0xFF639922),
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: const Color(
                                          0xFFEAF3DE),
                                      borderRadius:
                                          BorderRadius.circular(
                                              8),
                                    ),
                                    child: const Icon(
                                      Icons
                                          .inventory_2_outlined,
                                      color: Color(0xFF639922),
                                      size: 22,
                                    ),
                                  ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                    children: [
                                      Text(
                                        item.productName,
                                        style: TextStyle(
                                          fontWeight:
                                              FontWeight.w600,
                                          fontSize: 13,
                                          decoration: item
                                                  .isChecked
                                              ? TextDecoration
                                                  .lineThrough
                                              : null,
                                          color: item.isChecked
                                              ? Colors
                                                  .grey.shade400
                                              : null,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow
                                            .ellipsis,
                                      ),
                                      Text(
                                        '${item.quantity}x • Rp${NumberFormat('#,###').format(item.priceEstimate)}',
                                        style: TextStyle(
                                          color: Colors
                                              .grey.shade500,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (item.note.isNotEmpty)
                                        Text(
                                          item.note,
                                          style: const TextStyle(
                                              color: Color(
                                                  0xFF639922),
                                              fontSize: 11),
                                        ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18),
                                  color: Colors.grey.shade400,
                                  onPressed: () =>
                                      _showEditDialog(
                                          context, item),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final ctrl = TextEditingController();
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20))),
            builder: (ctx) => Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom:
                    MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  const Text('Tambah Item Manual',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Nama produk',
                      border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: Color(0xFF3B6D11),
                              width: 2)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      if (ctrl.text.trim().isEmpty) return;
                      await context
                          .read<CartProvider>()
                          .addManualItem(ctrl.text.trim());
                      if (context.mounted)
                        Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF3B6D11),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(
                          vertical: 14),
                    ),
                    child: const Text('Tambah',
                        style: TextStyle(
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          );
        },
        backgroundColor: const Color(0xFF3B6D11),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}