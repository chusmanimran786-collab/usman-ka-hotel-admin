import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/menu_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _controller = TextEditingController();
  bool _adding = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final name = _controller.text.trim();
    if (name.isEmpty || _adding) return;
    setState(() => _adding = true);
    final err = await context.read<MenuProvider>().addCategory(name);
    if (!mounted) return;
    setState(() => _adding = false);
    if (err != null) {
      showMessage(context, err, error: true);
    } else {
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _add(),
                    decoration: const InputDecoration(hintText: 'New category name'),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 54,
                  width: 54,
                  child: ElevatedButton(
                    onPressed: _adding ? null : _add,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(54, 54), padding: EdgeInsets.zero),
                    child: _adding
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black))
                        : const Icon(Icons.add),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: menu.categories.isEmpty
                ? const EmptyState(
                    icon: Icons.category_outlined,
                    title: 'No categories yet',
                    message: 'Add your first category above, e.g. "Burgers".')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: menu.categories.length,
                    itemBuilder: (context, i) {
                      final c = menu.categories[i];
                      final count = menu.items.where((it) => it.category == c.name).length;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          leading: const Icon(Icons.category_outlined, color: AppColors.gold),
                          title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('$count item${count == 1 ? '' : 's'}', style: const TextStyle(color: AppColors.muted)),
                          trailing: IconButton(
                            tooltip: 'Delete category',
                            icon: const Icon(Icons.delete_outline, color: AppColors.error),
                            onPressed: () async {
                              final ok = await confirmDialog(context,
                                  title: 'Delete ${c.name}?',
                                  message: 'Only empty categories can be deleted.',
                                  confirmLabel: 'Delete',
                                  danger: true);
                              if (!ok || !context.mounted) return;
                              final err = await context.read<MenuProvider>().deleteCategory(c);
                              if (!context.mounted) return;
                              showMessage(context, err ?? '${c.name} deleted', error: err != null);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
