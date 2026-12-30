import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../controller/categories_screen_controller.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CategoriesScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: KhataConstrainedBody(
        child: Obx(() {
          final canManage = controller.canManageCategories;
          final categories = controller.categories;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: categories.isEmpty
                    ? const KhataEmptyState(
                        icon: Icons.label_outline,
                        title: 'No categories yet',
                        message:
                            'Create categories like Bazaar, Gas, or Rice to organize mess expenses.',
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          KhataSpace.sm,
                          gutter,
                          KhataSpace.xl,
                        ),
                        itemCount: categories.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: KhataSpace.sm),
                        itemBuilder: (_, int index) {
                          final name = categories[index];
                          final khata = context.khata;

                          return KhataCard(
                            key: ValueKey('$index-$name'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: KhataSpace.md,
                              vertical: KhataSpace.sm,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: khata.primarySoft,
                                    borderRadius: BorderRadius.circular(
                                      KhataRadius.control,
                                    ),
                                  ),
                                  child: ExcludeSemantics(
                                    child: Icon(
                                      Icons.label_outline,
                                      size: 18,
                                      color: khata.primaryInk,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: KhataSpace.md),
                                Expanded(
                                  child: Text(
                                    name,
                                    style: context.khataText.titleMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (canManage)
                                  KhataIconButton(
                                    icon: Icons.delete_outline,
                                    tooltip: 'Delete $name',
                                    iconSize: 20,
                                    color: khata.destructiveInk,
                                    onPressed: () async {
                                      final confirmed =
                                          await showKhataConfirmDialog(
                                            context: context,
                                            title: 'Delete category?',
                                            message:
                                                'Remove "$name" from expense categories?',
                                            confirmLabel: 'Delete',
                                            isDestructive: true,
                                          );
                                      if (confirmed) {
                                        controller.deleteCategory(index);
                                      }
                                    },
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              if (canManage)
                KhataDockedActionBar(
                  child: KhataButton.primary(
                    label: 'Add Category',
                    icon: Icons.add_rounded,
                    onPressed: () => _showAddDialog(context, controller),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _showAddDialog(
    BuildContext context,
    CategoriesScreenController controller,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _AddCategoryDialog(controller: controller),
    );
  }
}

class _AddCategoryDialog extends StatefulWidget {
  final CategoriesScreenController controller;

  const _AddCategoryDialog({required this.controller});

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Category'),
      content: TextField(
        controller: _textController,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Category Name',
          hintText: 'e.g. Daily Bazaar',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        KhataButton(
          label: 'Add',
          onPressed: () {
            final trimmed = _textController.text.trim();
            if (trimmed.isEmpty) {
              AppEasyLoading.showError('Please enter a category name.');
              return;
            }
            Navigator.pop(context);
            widget.controller.addCategory(trimmed);
            AppEasyLoading.showSuccess('Category added.');
          },
        ),
      ],
    );
  }
}
