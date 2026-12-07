import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/menu_item_model.dart';
import '../providers/menu_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/routes.dart';
import '../widgets/common.dart';
import 'categories_screen.dart';
import 'menu_item_form_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _category = 'All';
  bool _importing = false;

  Future<void> _import() async {
    final ok = await confirmDialog(context,
        title: 'Import starter menu?',
        message: 'This adds the 19 original USMAN KA HOTEL items and 5 categories to your database. You can edit them afterwards.',
        confirmLabel: 'Import');
    if (!ok || !mounted) return;
    setState(() => _importing = true);
    final err = await context.read<MenuProvider>().importStarterMenu();
    if (!mounted) return;
    setState(() => _importing = false);
    showMessage(context, err ?? 'Starter menu imported', error: err != null);
  }

  Future<void> _delete(MenuItemModel item) async {
    final ok = await confirmDialog(context,
        title: 'Delete ${item.name}?',
        message: 'It will be removed from the menu. Past orders are not affected.',
        confirmLabel: 'Delete',
        danger: true);
    if (!ok || !mounted) return;
    final err = await context.read<MenuProvider>().deleteItem(item);
    if (!mounted) return;
    showMessage(context, err ?? '${item.name} deleted', error: err != null);
  }

  Future<void> _toggle(MenuItemModel item, bool value) async {
    final err = await context.read<MenuProvider>().setAvailability(item, value);
    if (!mounted) return;
    if (err != null) showMessage(context, err, error: true);
  }

  void _openForm([MenuItemModel? item]) {
    Navigator.of(context).push(appRoute(MenuItemFormScreen(item: item)));
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<MenuProvider>();
    if (m.error != null) return ErrorState(message: m.error!, onRetry: m.retry);
    if (m.loading) return const LoadingView(message: 'Loading menu...');

    if (m.items.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: EmptyState(
          icon: Icons.restaurant_menu,
          title: 'Your menu is empty',
          message: 'Import the original USMAN KA HOTEL menu, or add your first item.',
          action: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 240,
                child: ElevatedButton.icon(
                  onPressed: _importing ? null : _import,
                  icon: _importing
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black))
                      : const Icon(Icons.download),
                  label: const Text('Import starter menu'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 240,
                child: OutlinedButton.icon(
                    onPressed: () => _openForm(), icon: const Icon(Icons.add), label: const Text('Add item')),
              ),
            ],
          ),
        ),
      );
    }

    final categoryNames = <String>{
      ...m.categories.map((c) => c.name),
      ...m.items.map((i) => i.category),
    }.where((c) => c.isNotEmpty).toList();
    final filterNames = ['All', ...categoryNames];
    if (!filterNames.contains(_category)) _category = 'All';
    final list = m.items.where((i) => _category == 'All' || i.category == _category).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.gold,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Add item', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filterNames.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final n = filterNames[i];
                        final sel = n == _category;
                        return GestureDetector(
                          onTap: () => setState(() => _category = n),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: sel ? AppColors.gold : AppColors.card,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: sel ? AppColors.gold : AppColors.border),
                            ),
                            child: Text(n,
                                style: TextStyle(
                                    fontWeight: FontWeight.w800, color: sel ? Colors.black : Colors.white, fontSize: 13)),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Manage categories',
                  icon: const Icon(Icons.category_outlined, color: AppColors.gold),
                  onPressed: () => Navigator.of(context).push(appRoute(const CategoriesScreen())),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(icon: Icons.search_off, title: 'No items in this category')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: list.length,
                    itemBuilder: (context, i) => _itemTile(list[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _itemTile(MenuItemModel item) {
    return Padding(
      key: ValueKey(item.id),
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _openForm(item),
          child: Opacity(
            opacity: item.isAvailable ? 1 : 0.55,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  NetImage(url: item.imageUrl, size: 62),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                            ),
                            if (item.isPopular) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.local_fire_department, size: 17, color: AppColors.gold),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(item.category, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(formatPrice(item.price),
                            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(value: item.isAvailable, onChanged: (v) => _toggle(item, v)),
                      Text(item.isAvailable ? 'Available' : 'Hidden',
                          style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                    ],
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: AppColors.muted),
                    color: AppColors.card,
                    onSelected: (v) => v == 'edit' ? _openForm(item) : _delete(item),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.error))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
