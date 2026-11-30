import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/maintenance_category.dart';
import '../../maintenance/providers/maintenance_provider.dart';
import '../../maintenance/reminder_scheduler.dart';

/// メンテナンス項目と、次回の時期を知らせる間隔を設定する画面
class CategoryManagementScreen extends ConsumerWidget {
  const CategoryManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(maintenanceCategoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('メンテナンス項目')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, ref, null),
        tooltip: '項目を追加',
        child: const Icon(Icons.add),
      ),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('読み込みに失敗しました: $e')),
        data: (categories) => ListView(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                '間隔は一般的な目安として入れた初期値です。お使いのバイクの取扱説明書などに合わせて変更してください。',
              ),
            ),
            for (final c in categories)
              ListTile(
                title: Text(c.name),
                subtitle: Text(intervalLabel(c)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _edit(context, ref, c),
              ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    MaintenanceCategory? category,
  ) async {
    final result = await showDialog<_EditResult>(
      context: context,
      builder: (context) => _CategoryDialog(category: category),
    );
    if (result == null || !context.mounted) return;

    final repository = ref.read(maintenanceRepositoryProvider);
    try {
      if (result.delete) {
        await repository.deleteCategory(category!.id);
      } else if (category == null) {
        await repository.addCategory(
          name: result.name,
          intervalKm: result.intervalKm,
          intervalMonths: result.intervalMonths,
        );
      } else {
        await repository.updateCategory(MaintenanceCategory(
          id: category.id,
          name: result.name,
          intervalKm: result.intervalKm,
          intervalMonths: result.intervalMonths,
          isCustomPart: category.isCustomPart,
          sortOrder: category.sortOrder,
        ));
      }
      // 間隔が変わると全バイクの次回時期が変わるため、通知を予約し直す
      await ref.read(reminderSchedulerProvider).refreshAll();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }
}

/// 間隔の表示（例：「3,000km または 6か月ごと」）
String intervalLabel(MaintenanceCategory c) {
  final parts = <String>[
    if (c.intervalKm != null) '${_number(c.intervalKm!)}km',
    if (c.intervalMonths != null) '${c.intervalMonths}か月',
  ];
  if (parts.isEmpty) {
    return c.isCustomPart ? 'お知らせなし・パーツ名を入力する項目' : 'お知らせなし';
  }
  return '${parts.join(' または ')}ごと';
}

String _number(int n) => n.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]},',
    );

class _EditResult {
  final String name;
  final int? intervalKm;
  final int? intervalMonths;
  final bool delete;

  const _EditResult({
    this.name = '',
    this.intervalKm,
    this.intervalMonths,
    this.delete = false,
  });
}

class _CategoryDialog extends StatefulWidget {
  final MaintenanceCategory? category;

  const _CategoryDialog({this.category});

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name);
  late final _km =
      TextEditingController(text: widget.category?.intervalKm?.toString());
  late final _months =
      TextEditingController(text: widget.category?.intervalMonths?.toString());

  @override
  void dispose() {
    _name.dispose();
    _km.dispose();
    _months.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.category == null;
    return AlertDialog(
      title: Text(isNew ? '項目を追加' : '項目を編集'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: '名前'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '名前を入力してください' : null,
            ),
            TextFormField(
              controller: _km,
              decoration: const InputDecoration(
                labelText: '距離の間隔',
                suffixText: 'km',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            TextFormField(
              controller: _months,
              decoration: const InputDecoration(
                labelText: '期間の間隔',
                suffixText: 'か月',
                helperText: '空欄にした方はお知らせしません',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ],
        ),
      ),
      actions: [
        if (!isNew)
          TextButton(
            onPressed: () => Navigator.of(context).pop(const _EditResult(delete: true)),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('削除'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('キャンセル'),
        ),
        TextButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(_EditResult(
              name: _name.text.trim(),
              intervalKm: _positiveOrNull(_km.text),
              intervalMonths: _positiveOrNull(_months.text),
            ));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }

  int? _positiveOrNull(String text) {
    final value = int.tryParse(text);
    return (value == null || value <= 0) ? null : value;
  }
}
