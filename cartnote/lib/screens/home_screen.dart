import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../models/shopping_list_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().loadLists();
    });
  }

  void _showCreateListDialog() {
    final titleCtrl = TextEditingController();
    DateTime? selectedDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Buat Daftar Belanja',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Nama daftar',
                  hintText: 'Mis: Belanja Mingguan',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Color(0xFF3B6D11), width: 2)),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today,
                    color: Color(0xFF3B6D11)),
                label: Text(
                  selectedDate == null
                      ? 'Pilih deadline (opsional)'
                      : DateFormat('dd MMM yyyy').format(selectedDate!),
                  style: const TextStyle(color: Color(0xFF3B6D11)),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF3B6D11)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now()
                        .add(const Duration(days: 365)),
                  );
                  if (d != null) {
                    setModalState(() => selectedDate = d);
                  }
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
  onPressed: () async {
    if (titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama daftar wajib diisi'),
        ),
      );
      return;
    }

    try {
      await context.read<CartProvider>().createList(
            titleCtrl.text.trim(),
            selectedDate,
          );

      if (mounted) {
        Navigator.pop(ctx);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Daftar berhasil dibuat'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('CREATE LIST ERROR: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF3B6D11),
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    padding: const EdgeInsets.symmetric(vertical: 14),
  ),
  child: const Text(
    'Buat Daftar',
    style: TextStyle(fontWeight: FontWeight.w600),
  ),
)
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF3),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => cart.loadLists(),
          color: const Color(0xFF3B6D11),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Halo, ${auth.username} 👋',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3B6D11))),
                        const Text('Ayo rencanakan belanja hari ini!',
                            style: TextStyle(
                                color: Color(0xFF639922),
                                fontSize: 13)),
                      ],
                    ),
                    const Spacer(),
                    CircleAvatar(
                      backgroundColor: const Color(0xFF3B6D11),
                      child: Text(
                        auth.username.isNotEmpty
                            ? auth.username[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Stats
                if (cart.activeList != null) ...[
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF3B6D11),
                          Color(0xFF639922),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.shopping_bag_outlined,
                                color: Colors.white70, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              cart.activeList!.title,
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13),
                            ),
                            const Spacer(),
                            if (cart.activeList!.deadline != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),
                                child: Text(
                                  DateFormat('dd MMM').format(
                                      cart.activeList!.deadline!),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _StatBox(
                                label: 'Total',
                                value:
                                    '${cart.totalItems} barang'),
                            const SizedBox(width: 12),
                            _StatBox(
                                label: 'Selesai',
                                value:
                                    '${cart.checkedItems} barang'),
                            const SizedBox(width: 12),
                            _StatBox(
                              label: 'Estimasi',
                              value: 'Rp${NumberFormat('#,###').format(cart.totalEstimate)}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: cart.progress,
                            backgroundColor: Colors.white24,
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(
                                    Colors.white),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${(cart.progress * 100).toStringAsFixed(0)}% selesai',
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Daftar Lists
                Row(
                  children: [
                    const Text('Daftar Belanja',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _showCreateListDialog,
                      icon: const Icon(Icons.add,
                          color: Color(0xFF3B6D11), size: 18),
                      label: const Text('Buat Baru',
                          style: TextStyle(
                              color: Color(0xFF3B6D11),
                              fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (cart.isLoading)
                  const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF3B6D11)))
                else if (cart.lists.isEmpty)
                  _EmptyState(onTap: _showCreateListDialog)
                else
                  ...cart.lists.map((list) => _ListCard(
                        list: list,
                        isActive:
                            cart.activeList?.id == list.id,
                        onTap: () => cart.setActiveList(list),
                        onDelete: () =>
                            cart.deleteList(list.id),
                      )),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateListDialog,
        backgroundColor: const Color(0xFF3B6D11),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
                textAlign: TextAlign.center),
            Text(label,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 11),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final ShoppingListModel list;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ListCard({
    required this.list,
    required this.isActive,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive
                ? const Color(0xFF3B6D11)
                : Colors.transparent,
            width: isActive ? 2 : 0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFF3B6D11)
                    : const Color(0xFFEAF3DE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.shopping_bag_rounded,
                  color: isActive
                      ? Colors.white
                      : const Color(0xFF3B6D11),
                  size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(list.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                  if (list.deadline != null)
                    Text(
                      'Deadline: ${DateFormat('dd MMM yyyy').format(list.deadline!)}',
                      style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12),
                    ),
                ],
              ),
            ),
            if (isActive)
              const Icon(Icons.check_circle,
                  color: Color(0xFF3B6D11), size: 20),
            IconButton(
              icon: Icon(Icons.delete_outline,
                  color: Colors.red.shade300, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyState({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.shopping_cart_outlined,
                size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('Belum ada daftar belanja',
                style: TextStyle(
                    color: Colors.grey.shade400,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onTap,
              child: const Text('Buat sekarang',
                  style: TextStyle(color: Color(0xFF3B6D11))),
            ),
          ],
        ),
      ),
    );
  }
}