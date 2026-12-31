import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../controller/categories_screen_controller.dart';

/// Visual 2-column tag board for managing mess expense categories.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CategoriesScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesTitle)),
      body: KhataConstrainedBody(
        child: Obx(() {
          final canManage = controller.canManageCategories;
          final categories = controller.categories;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (categories.isNotEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    KhataSpace.sm,
                    gutter,
                    KhataSpace.md,
                  ),
                  child: Text(
                    l10n.categoriesCountSubtitle(
                      KhataFormatters.formatInt(categories.length, locale),
                    ),
                    style: context.khataText.bodySmall?.copyWith(
                      color: khata.mutedForeground,
                    ),
                  ),
                ),
              Expanded(
                child: categories.isEmpty
                    ? KhataEmptyState(
                        icon: Icons.label_outline,
                        title: l10n.noCategoriesYetTitle,
                        message: l10n.noCategoriesYetMessage,
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final crossAxisCount = constraints.maxWidth >= 560
                              ? 3
                              : 2;
                          return GridView.builder(
                            padding: EdgeInsets.fromLTRB(
                              gutter,
                              0,
                              gutter,
                              KhataSpace.xl,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  mainAxisSpacing: KhataSpace.md,
                                  crossAxisSpacing: KhataSpace.md,
                                  childAspectRatio: 2.05,
                                ),
                            itemCount: categories.length,
                            itemBuilder: (_, int index) {
                              final rawName = categories[index];
                              final displayName = KhataL10nMapper.categoryLabel(
                                rawName,
                                l10n,
                              );
                              return _CategoryTagTile(
                                key: ValueKey('$index-$rawName'),
                                name: displayName,
                                canManage: canManage,
                                onDelete: () async {
                                  final confirmed =
                                      await showKhataConfirmDialog(
                                        context: context,
                                        title: l10n.deleteCategoryTitle,
                                        message: l10n.deleteCategoryMessage(
                                          displayName,
                                        ),
                                        confirmLabel: l10n.delete,
                                        isDestructive: true,
                                      );
                                  if (confirmed) {
                                    await controller.deleteCategoryAsync(index);
                                  }
                                },
                              );
                            },
                          );
                        },
                      ),
              ),
              if (canManage)
                KhataDockedActionBar(
                  child: KhataButton.primary(
                    label: l10n.addCategory,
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

class _CategoryTagTile extends StatelessWidget {
  final String name;
  final bool canManage;
  final VoidCallback onDelete;

  const _CategoryTagTile({
    super.key,
    required this.name,
    required this.canManage,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final l10n = context.l10n;

    return KhataCard(
      padding: const EdgeInsets.fromLTRB(
        KhataSpace.md,
        KhataSpace.sm,
        KhataSpace.xs,
        KhataSpace.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: khata.expenseBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ExcludeSemantics(
              child: Icon(
                Icons.local_offer_outlined,
                size: 17,
                color: khata.expense,
              ),
            ),
          ),
          const SizedBox(width: KhataSpace.sm),
          Expanded(
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.khataText.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (canManage)
            KhataIconButton(
              icon: Icons.close_rounded,
              tooltip: l10n.deleteNamedTooltip(name),
              iconSize: 18,
              color: khata.destructiveInk,
              onPressed: onDelete,
            ),
        ],
      ),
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
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.addCategory),
      content: TextField(
        controller: _textController,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: l10n.categoryNameLabel,
          hintText: l10n.categoryNameHint,
        ),
      ),
      actions: [
        Obx(
          () => TextButton(
            onPressed: widget.controller.isBusy.value
                ? null
                : () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
        ),
        Obx(
          () => KhataButton(
            label: l10n.add,
            isLoading: widget.controller.isBusy.value,
            onPressed: widget.controller.isBusy.value
                ? null
                : () async {
                    final trimmed = _textController.text.trim();
                    if (trimmed.isEmpty) {
                      AppEasyLoading.showError(
                        l10n.validationEnterCategoryName,
                      );
                      return;
                    }
                    final added = await widget.controller.addCategoryAsync(
                      trimmed,
                    );
                    if (added && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
          ),
        ),
      ],
    );
  }
}
