import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../providers/history_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/order_widgets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final h = context.read<HistoryProvider>();
      _search.text = h.query;
      if (!h.everLoaded && !h.loading) h.load();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final h = context.read<HistoryProvider>();
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: now,
      initialDateRange: h.range,
      helpText: 'Filter orders by date',
    );
    if (picked != null && mounted) h.setRange(picked);
  }

  @override
  Widget build(BuildContext context) {
    final h = context.watch<HistoryProvider>();
    final list = h.filtered;
    final hasFilters = h.range != null || h.statusFilter != null || h.query.isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: h.setQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search order ID, name or phone',
              prefixIcon: const Icon(Icons.search, color: AppColors.gold),
              suffixIcon: h.query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, color: AppColors.muted),
                      onPressed: () {
                        _search.clear();
                        h.setQuery('');
                      },
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _pill(
                label: h.range == null ? 'Any date' : '${formatDate(h.range!.start)} - ${formatDate(h.range!.end)}',
                icon: Icons.date_range,
                selected: h.range != null,
                color: AppColors.gold,
                onTap: _pickRange,
              ),
              const SizedBox(width: 8),
              _pill(
                  label: 'All status',
                  selected: h.statusFilter == null,
                  color: AppColors.gold,
                  onTap: () => h.setStatus(null)),
              for (final s in OrderStatus.all) ...[
                const SizedBox(width: 8),
                _pill(
                    label: s,
                    selected: h.statusFilter == s,
                    color: statusColor(s),
                    onTap: () => h.setStatus(h.statusFilter == s ? null : s)),
              ],
              if (hasFilters) ...[
                const SizedBox(width: 8),
                ActionChip(
                  label: const Text('Clear'),
                  avatar: const Icon(Icons.close, size: 16),
                  onPressed: () {
                    _search.clear();
                    h.clearFilters();
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: _body(h, list, hasFilters)),
      ],
    );
  }

  Widget _body(HistoryProvider h, List list, bool hasFilters) {
    if (h.loading && !h.everLoaded) return const LoadingView(message: 'Loading orders...');
    if (h.error != null && !h.everLoaded) return ErrorState(message: h.error!, onRetry: h.load);

    if (list.isEmpty) {
      return RefreshIndicator(
        onRefresh: h.load,
        child: ListView(
          children: [
            SizedBox(
              height: 380,
              child: EmptyState(
                icon: Icons.history,
                title: h.loadedCount == 0 ? 'No orders found' : 'No orders match your filters',
                message: h.hasMore
                    ? 'Only the latest ${h.loadedCount} orders are loaded. Load more to search further back.'
                    : 'Try a different search, date or status.',
                action: h.hasMore
                    ? ElevatedButton(onPressed: h.loadMore, child: const Text('Load more orders'))
                    : null,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: h.load,
      color: AppColors.gold,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: list.length + 1,
        itemBuilder: (context, i) {
          if (i < list.length) return OrderCard(key: ValueKey(list[i].id), order: list[i], showActions: false);
          if (h.loadingMore) {
            return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
          }
          if (h.hasMore) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: OutlinedButton(onPressed: h.loadMore, child: const Text('Load more orders')),
            );
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text('${h.loadedCount} orders loaded • end of list',
                textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          );
        },
      ),
    );
  }

  Widget _pill({
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color : AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? color : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: selected ? Colors.black : AppColors.gold),
              const SizedBox(width: 6),
            ],
            Text(label,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: selected ? Colors.black : Colors.white)),
          ],
        ),
      ),
    );
  }
}
