import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/fuel_record.dart';
import '../../bikes/providers/bike_provider.dart';
import '../../maintenance/reminder_scheduler.dart';
import '../../maintenance/widgets/mileage_overdue_banner.dart';
import '../fuel_format.dart';
import '../providers/fuel_provider.dart';

/// 給油記録の作成・編集画面。
/// [recordId] があれば編集、なければ [bikeId] のバイクに新規作成する
class FuelFormScreen extends ConsumerStatefulWidget {
  final String? recordId;
  final String? bikeId;

  const FuelFormScreen({super.key, this.recordId, this.bikeId});

  @override
  ConsumerState<FuelFormScreen> createState() => _FuelFormScreenState();
}

class _FuelFormScreenState extends ConsumerState<FuelFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mileageController = TextEditingController();
  final _litersController = TextEditingController();
  final _costController = TextEditingController();

  String? _bikeId;
  DateTime _date = DateTime.now();
  bool _isFullTank = true;
  FuelRecord? _original;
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
    _litersController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _loadRecord() async {
    setState(() => _loading = true);
    final record = await ref.read(fuelRecordProvider(widget.recordId!).future);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (record == null) return;
      _original = record;
      _bikeId = record.bikeId;
      _date = record.date;
      _isFullTank = record.isFullTank;
      _mileageController.text = record.mileage.toString();
      _litersController.text = formatLiters(record.liters);
      _costController.text = record.cost?.toString() ?? '';
    });
  }

  /// 新規作成時は、走行距離の初期値としてバイクの現在の走行距離を入れておく
  Future<void> _prefillMileage(String bikeId) async {
    final bike = await ref.read(bikeRepositoryProvider).getBike(bikeId);
    if (!mounted || bike == null) return;
    setState(() => _mileageController.text = bike.currentMileage.toString());
  }

  @override
  Widget build(BuildContext context) {
    final bikes = ref.watch(bikeListProvider).value ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '給油記録を編集' : '給油を記録'),
        actions: [
          if (_isEditing && !_saving)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: '削除',
              onPressed: _delete,
            ),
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
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _bikeId,
                    decoration: const InputDecoration(labelText: 'バイク *'),
                    items: [
                      for (final b in bikes)
                        DropdownMenuItem(value: b.id, child: Text(b.name)),
                    ],
                    // 編集中にバイクを変えると、両方のバイクの燃費の区間が変わり分かりにくいため固定する
                    onChanged: _isEditing
                        ? null
                        : (value) {
                            setState(() => _bikeId = value);
                            if (value != null) _prefillMileage(value);
                          },
                    validator: (v) => v == null ? 'バイクを選んでください' : null,
                  ),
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
                      labelText: '走行距離 *',
                      suffixText: 'km',
                      helperText: 'オドメーターの値。前回の給油との差を燃費の計算に使います',
                      helperMaxLines: 2,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) =>
                        int.tryParse(v ?? '') == null ? '走行距離を入力してください' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _litersController,
                    decoration: const InputDecoration(
                      labelText: '給油量 *',
                      suffixText: 'L',
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}')),
                    ],
                    validator: (v) {
                      final liters = double.tryParse(v ?? '');
                      return (liters == null || liters <= 0)
                          ? '給油量を入力してください'
                          : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _costController,
                    decoration: const InputDecoration(
                      labelText: '金額',
                      prefixText: '¥ ',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('満タン'),
                    subtitle: const Text('燃費は満タンから次の満タンまでで計算します。'
                        '満タンにしなかった給油は、次の満タンまでの給油量に足します'),
                    value: _isFullTank,
                    onChanged: (v) => setState(() => _isFullTank = v),
                  ),
                ],
              ),
            ),
    );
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

    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      await ref.read(fuelRepositoryProvider).saveRecord(FuelRecord(
            id: _original?.id ?? '',
            bikeId: bikeId,
            date: _date,
            mileage: int.parse(_mileageController.text),
            liters: double.parse(_litersController.text),
            cost: int.tryParse(_costController.text),
            isFullTank: _isFullTank,
            createdAt: _original?.createdAt ?? now,
            updatedAt: now,
          ));
      // 給油でバイクの走行距離が増えた場合に、距離で決まるメンテナンスの時期を判定し直す
      final newlyOverdue =
          await ref.read(reminderSchedulerProvider).refreshBike(bikeId);

      if (mounted) {
        context.pop();
        showSavedSnackBar(
          context,
          _isEditing ? '給油記録を更新しました' : '給油を記録しました',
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

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('給油記録を削除'),
        content: const Text('この給油記録を削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('削除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(fuelRepositoryProvider).deleteRecord(widget.recordId!);
    if (mounted) {
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('給油記録を削除しました')),
      );
    }
  }
}
