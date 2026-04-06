import 'package:flutter/material.dart';

import '../../app/widgets/friendly_ui.dart';
import '../../core/models/menu_item_model.dart';
import '../../core/state/app_scope.dart';

class MenuFormScreen extends StatefulWidget {
  const MenuFormScreen({super.key, this.item});

  final MenuItemModel? item;

  @override
  State<MenuFormScreen> createState() => _MenuFormScreenState();
}

class _MenuFormScreenState extends State<MenuFormScreen> {
  late final TextEditingController _nameController;
  final _formKey = GlobalKey<FormState>();
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _selectedCategory = widget.item?.category ?? 'Khác';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = AppScope.of(context, listen: false);
    final name = _nameController.text;

    final navigator = Navigator.of(context);
    
    await controller.saveMenuItem(
      id: widget.item?.id,
      name: name,
      category: _selectedCategory,
    );

    if (mounted && controller.errorMessage.isEmpty) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to changes for error message and busy state
    final controller = AppScope.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Thêm món mới' : 'Sửa món'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: SoftCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusBanner(
                    message: controller.errorMessage,
                    error: controller.errorMessage.isNotEmpty,
                  ),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    autofocus: widget.item == null,
                    decoration: const InputDecoration(
                      labelText: 'Tên món',
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Nhập tên món giúp mình nhé.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: controller.categories.contains(_selectedCategory)
                        ? _selectedCategory
                        : 'Khác',
                    decoration: const InputDecoration(
                      labelText: 'Nhóm món',
                    ),
                    items: controller.categories.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedCategory = val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.isBusy ? null : _save,
                      child: Text(
                        controller.isBusy
                            ? 'Đang lưu...'
                            : widget.item == null
                            ? 'Lưu món mới'
                            : 'Cập nhật',
                      ),
                    ),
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
