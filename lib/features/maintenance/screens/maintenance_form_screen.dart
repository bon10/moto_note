import '../../../core/utils/distance.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/maintenance_category.dart';
import '../../../models/maintenance_record.dart';
import '../../bikes/providers/bike_provider.dart';
import '../providers/maintenance_provider.dart';
import '../reminder_scheduler.dart';
import '../widgets/mileage_overdue_banner.dart';

/// メンテナンス記録の作成・編集画面。
/// [recordId] があれば編集、なければ新規作成（[bikeId] で対象バイクを初期選択する）
class MaintenanceFormScreen extends ConsumerStatefulWidget {
  final String? recordId;
  final String? bikeId;

  const MaintenanceFormScreen({super.key, this.recordId, this.bikeId});

  @override
  ConsumerState<MaintenanceFormScreen> createState() =>
      _MaintenanceFormScreenState();
}

class _MaintenanceFormScreenState extends ConsumerState<MaintenanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mileageController = TextEditingController();
  final _shopNameController = TextEditingController();
  final _costController = TextEditingController();
  final _partNameController = TextEditingController();
  final _commentController = TextEditingController();

  String? _bikeId;
  String? _categoryId;
  DateTime _date = DateTime.now();
  WorkType _workType = WorkType.shop;
  MaintenanceRecord? _original;
  bool _loading = false;
  bool _saving = false;

  bool get _isEditing => widget.recordId != null;

  @override
  void initState() {
    super.initState();
    _bikeId = widget.bikeId;
    if (_isEditing) {
      _loadRecord();
    } else if (_bikeId != null) {
      _prefillMileage(_bikeId!);
    }
  }

  @override
  void dispose() {
    _mileageController.dispose();
    _shopNameController.dispose();
    _costController.dispose();
    _partNameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadRecord() async {
    setState(() => _loading = true);
    final record =
        await ref.read(maintenanceRecordProvider(widget.recordId!).future);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (record == null) return;
      _original = record;
      _bikeId = record.bikeId;
      _categoryId = record.categoryId;
      _date = record.date;
      _workType = record.workType;
      final mileage = record.mileage;
      _mileageController.text =
          mileage == null ? '' : formatDistanceKmInput(mileage);
      _shopNameController.text = record.shopName ?? '';
      _costController.text = record.cost?.toString() ?? '';
      _partNameController.text = record.partName ?? '';
      _commentController.text = record.comment ?? '';
    });
  }

  /// 新規作成時は、実施時の走行距離の初期値としてバイクの現在の走行距離を入れておく
  Future<void> _prefillMileage(String bikeId) async {
    final bike = await ref.read(bikeRepositoryProvider).getBike(bikeId);
    if (!mounted || bike == null) return;
    setState(() =>
        _mileageController.text = formatDistanceKmInput(bike.currentMileage));
  }

  @override
  Widget build(BuildContext context) {
    final bikes = ref.watch(bikeListProvider).value ?? [];
    final categories = ref.watch(maintenanceCategoriesProvider).value ?? [];
    final category = _findCategory(categories, _categoryId);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '記録を編集' : 'メンテナンスを記録'),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(onPressed: _save, child: const Text('保存')),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                // iOS の数字キーボードと複数行の入力欄には閉じるキーが無いため、スクロールで閉じる。
                // 入力欄の外をタップして閉じる方式にしないのは、ボタンなどの押し間違いを避けるため
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _bikeId,
                    decoration: const InputDecoration(labelText: 'バイク *'),
                    items: [
                      for (final b in bikes)
                        DropdownMenuItem(value: b.id, child: Text(b.name)),
                    ],
                    // 編集中にバイクを変えると、両方のバイクの次回時期が変わり分かりにくいため固定する
                    onChanged: _isEditing
                        ? null
                        : (value) {
                            setState(() => _bikeId = value);
                            if (value != null) _prefillMileage(value);
                          },
                    validator: (v) => v == null ? 'バイクを選んでください' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: category?.id,
                    decoration: const InputDecoration(labelText: '項目 *'),
                    items: [
                      for (final c in categories)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (value) => setState(() => _categoryId = value),
                    validator: (v) => v == null ? '項目を選んでください' : null,
                  ),
                  if (category?.isCustomPart == true) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _partNameController,
                      decoration: const InputDecoration(
                        labelText: 'パーツ名 *',
                        hintText: '例：マフラー、ハンドル',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'パーツ名を入力してください'
                          : null,
                    ),
                  ],
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('日付'),
                    subtitle: Text(DateFormat('yyyy年MM月dd日').format(_date)),
                    onTap: _pickDate,
                  ),
                  TextFormField(
                    controller: _mileageController,
                    decoration: const InputDecoration(
                      labelText: '走行距離',
                      suffixText: 'km',
                      helperText: '次回の時期（距離）の計算に使います',
                    ),
                    keyboardType: distanceKmKeyboardType,
                    inputFormatters: [distanceKmInputFormatter],
                  ),
                  const SizedBox(height: 24),
                  SegmentedButton<WorkType>(
                    segments: const [
                      ButtonSegment(
                        value: WorkType.shop,
                        label: Text('ショップ'),
                        icon: Icon(Icons.store),
                      ),
                      ButtonSegment(
                        value: WorkType.self,
                        label: Text('セルフ'),
                        icon: Icon(Icons.handyman),
                      ),
                    ],
                    selected: {_workType},
                    onSelectionChanged: (s) =>
                        setState(() => _workType = s.first),
                  ),
                  if (_workType == WorkType.shop) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _shopNameController,
                      decoration: const InputDecoration(labelText: 'ショップ名'),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _costController,
                    decoration: InputDecoration(
                      labelText: _workType == WorkType.self ? '部品代など' : '費用',
                      prefixText: '¥ ',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _commentController,
                    decoration: const InputDecoration(
                      labelText: '感想',
                      helperText: 'バイクを譲るときに履歴を渡しても、感想は渡されません',
                      alignLabelWithHint: true,
                    ),
                    maxLines: 4,
                  ),
                ],
              ),
            ),
    );
  }

  MaintenanceCategory? _findCategory(
      List<MaintenanceCategory> categories, String? id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final bikeId = _bikeId!;
    final categories = ref.read(maintenanceCategoriesProvider).value ?? [];
    final category = _findCategory(categories, _categoryId);

    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final record = MaintenanceRecord(
        id: _original?.id ?? '',
        bikeId: bikeId,
        categoryId: _categoryId!,
        date: _date,
        mileage: double.tryParse(_mileageController.text),
        workType: _workType,
        shopName: _emptyToNull(_shopNameController.text),
        cost: int.tryParse(_costController.text),
        partName: category?.isCustomPart == true
            ? _emptyToNull(_partNameController.text)
            : null,
        comment: _emptyToNull(_commentController.text),
        createdAt: _original?.createdAt ?? now,
        updatedAt: now,
      );
      await ref.read(maintenanceRepositoryProvider).saveRecord(record);
      final newlyOverdue =
          await ref.read(reminderSchedulerProvider).refreshBike(bikeId);

      if (mounted) {
        context.pop();
        showSavedSnackBar(
          context,
          _isEditing ? '記録を更新しました' : '記録しました',
          newlyOverdue,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存に失敗しました: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _emptyToNull(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
