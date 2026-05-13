import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import '../models/history_model.dart';
import '../services/supabase_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _service = SupabaseService();
  List<HistoryModel> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.getHistory();
      setState(() {
        _history = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSpent = _history.fold<double>(
        0, (s, h) => s + h.totalSpent);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF3),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadHistory,
          color: const Color(0xFF3B6D11),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text('Riwayat Belanja',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3B6D11))),
                      const Text(
                          'Semua belanja yang sudah selesai',
                          style: TextStyle(
                              color: Color(0xFF639922),
                              fontSize: 13)),
                      const SizedBox(height: 20),
                      // Summary cards
                      Row(
                        children: [
                          _SummaryCard(
                            icon: Icons.receipt_long,
                            label: 'Total Belanja',
                            value:
                                '${_history.length}x',
                          ),
                          const SizedBox(width: 12),
                          _SummaryCard(
                            icon: Icons.payments_outlined,
                            label: 'Total Pengeluaran',
                            value:
                                'Rp${NumberFormat('#,###').format(totalSpent)}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              if (_isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF3B6D11)),
                  ),
                )
              else if (_history.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history,
                            size: 64,
                            color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada riwayat belanja',
                          style: TextStyle(
                              color: Colors.grey.shade400,
                              fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Selesaikan daftar belanja untuk\nmelihat riwayat',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) =>
                          _HistoryCard(history: _history[i]),
                      childCount: _history.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _SummaryCard(
      {required this.icon,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon,
                color: const Color(0xFF3B6D11), size: 22),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3B6D11))),
            Text(label,
                style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatefulWidget {
  final HistoryModel history;
  const _HistoryCard({required this.history});
  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final h = widget.history;
    final pct = h.totalItems == 0
        ? 0.0
        : h.checkedItems / h.totalItems;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Column(
        children: [
          InkWell(
            onTap: () =>
                setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF3DE),
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                        child: const Icon(
                            Icons.check_circle_outline,
                            color: Color(0xFF3B6D11),
                            size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(h.listTitle,
                                style: const TextStyle(
                                    fontWeight:
                                        FontWeight.w600,
                                    fontSize: 14)),
                            Text(
                              DateFormat('dd MMM yyyy, HH:mm')
                                  .format(h.completedAt
                                      .toLocal()),
                              style: TextStyle(
                                  color:
                                      Colors.grey.shade400,
                                  fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
  borderRadius:
      BorderRadius.circular(10),
  child: LinearProgressIndicator(
    value: pct,
    backgroundColor:
        const Color(0xFFEAF3DE),
    color: const Color(0xFF3B6D11),
    minHeight: 6,
  ),
),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${h.checkedItems}/${h.totalItems} item',
                        style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.end,
                    children: [
                      Text(
                        'Total: Rp${NumberFormat('#,###').format(h.totalSpent)}',
                        style: const TextStyle(
                            color: Color(0xFF3B6D11),
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: h.itemsSnapshot.length,
              itemBuilder: (ctx, i) {
                final snap = h.itemsSnapshot[i]
                    as Map<String, dynamic>;
                final checked =
                    snap['is_checked'] == true;
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        checked
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: checked
                            ? const Color(0xFF3B6D11)
                            : Colors.grey.shade300,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          snap['product_name'] ?? '',
                          style: TextStyle(
                            fontSize: 13,
                            color: checked
                                ? const Color(0xFF3B6D11)
                                : Colors.grey.shade400,
                            decoration: checked
                                ? null
                                : TextDecoration
                                    .lineThrough,
                          ),
                        ),
                      ),
                      Text(
                        '${snap['quantity']}x',
                        style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 12),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}