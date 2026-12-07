import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/menu_item_model.dart';
import '../providers/menu_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class MenuItemFormScreen extends StatefulWidget {
  final MenuItemModel? item; // null = add new
  const MenuItemFormScreen({super.key, this.item});

  @override
  State<MenuItemFormScreen> createState() => _MenuItemFormScreenState();
}

class _MenuItemFormScreenState extends State<MenuItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _description;
  late final TextEditingController _image;
  String? _category;
  late bool _popular;
  late bool _available;
  bool _saving = false;

  bool get _isNew => widget.item == null;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _name = TextEditingController(text: i?.name ?? '');
    _price = TextEditingController(text: i == null ? '' : '${i.price}');
    _description = TextEditingController(text: i?.description ?? '');
    _image = TextEditingController(text: i?.imageUrl ?? '');
    _category = i?.category;
    _popular = i?.isPopular ?? false;
    _available = i?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _description.dispose();
    _image.dispose();
    super.dispose();
  }

  Future<void> _addCategory() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Desserts'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (name == null || name.isEmpty || !mounted) return;
    final err = await context.read<MenuProvider>().addCategory(name);
    if (!mounted) return;
    if (err != null) {
      showMessage(context, err, error: true);
    } else {
      setState(() => _category = name);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final old = widget.item;
    final item = MenuItemModel(
      id: old?.id ?? '',
      name: _name.text.trim(),
      category: _category!,
      price: int.parse(_price.text.trim()),
      description: _description.text.trim(),
      imageUrl: _image.text.trim(),
      isPopular: _popular,
      isAvailable: _available,
      sortOrder: old?.sortOrder ?? 0,
    );
    final err = await context.read<MenuProvider>().saveItem(item, isNew: _isNew);
    if (!mounted) return;
    if (err != null) {
      setState(() => _saving = false);
      showMessage(context, err, error: true);
    } else {
      showMessage(context, _isNew ? '${item.name} added' : '${item.name} updated');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final names = <String>{...menu.categories.map((c) => c.name), if (_category != null) _category!}.toList();

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(_isNew ? 'Add Item' : 'Edit Item')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Center(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _image,
                  builder: (_, v, __) => NetImage(url: v.text, size: 130, radius: 20),
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _name,
                enabled: !_saving,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Item name'),
                validator: (v) => (v == null || v.trim().length < 2) ? 'Enter the item name' : null,
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: names.contains(_category) ? _category : null,
                      isExpanded: true,
                      dropdownColor: AppColors.card,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: [for (final n in names) DropdownMenuItem(value: n, child: Text(n))],
                      onChanged: _saving ? null : (v) => setState(() => _category = v),
                      validator: (v) => v == null ? 'Choose a category' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: IconButton.filled(
                      tooltip: 'New category',
                      style: IconButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: Colors.black),
                      onPressed: _saving ? null : _addCategory,
                      icon: const Icon(Icons.add),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _price,
                enabled: !_saving,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                decoration: const InputDecoration(labelText: 'Price (Rs.)', prefixText: 'Rs. '),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n <= 0) return 'Enter a price greater than 0';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _description,
                enabled: !_saving,
                maxLines: 3,
                maxLength: 300,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _image,
                enabled: !_saving,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Image link (optional)',
                  hintText: 'https://...',
                  helperText: 'Paste a direct link to a photo. Leave empty to use a placeholder.',
                  helperMaxLines: 2,
                  prefixIcon: Icon(Icons.image_outlined, color: AppColors.gold),
                ),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return null;
                  final uri = Uri.tryParse(t);
                  if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) {
                    return 'Enter a valid link starting with https://';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              _switchTile('Available to customers', 'Turn off to hide it without deleting', _available,
                  (v) => setState(() => _available = v)),
              _switchTile('Show in Popular', 'Highlights the item on the customer home screen', _popular,
                  (v) => setState(() => _popular = v)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.black))
                    : Text(_isNew ? 'Add Item' : 'Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _switchTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) => Container(
        margin: const EdgeInsets.only(top: 8),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14)),
        child: SwitchListTile(
          value: value,
          onChanged: _saving ? null : onChanged,
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        ),
      );
}
