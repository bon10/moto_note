import '../../../core/utils/distance.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../models/fuel_record.dart';
import '../../bikes/providers/bike_provider.dart';
import '../../maintenance/reminder_scheduler.dart';
import '../../maintenance/widgets/mileage_overdue_banner.dart';
import '../fuel_economy.dart';
import '../fuel_format.dart';
import '../providers/fuel_input_mode_provider.dart';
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
  final _tripController = TextEditingController();
  final _litersController = TextEditingController();
  final _costController = TextEditingController();

  String? _bikeId;
  DateTime _date = DateTime.now();

  /// 給油した時刻。新規作成時は今の時刻を入れておく。
  /// 時刻が無い記録の編集では、利用者が時刻を選ぶまで null のままにする
  TimeOfDay? _time = TimeOfDay.now();
  bool _isFullTank = true;
  FuelInputMode _mode = FuelInputMode.mileage;
  FuelRecord? _original;

  /// 走行距離の推定に使う、同じバイクの他の給油記録とバイクの走行距離。
  /// 読み込みが終わるまでは null で、推定値を画面に出さない
  List<FuelRecord>? _otherRecords;
  double? _bikeMileage;
  bool _loading = false;
  bool _saving = false;

  bool get _isEditing => widget.recordId != null;

  @override
  void initState() {
    super.initState();
    _bikeId = widget.bikeId;
    if (_isEditing) {
      _loadRecord();
    } else {
      _loadInputMode();
      if (_bikeId != null) _loadBike(_bikeId!);
    }
    // 入力した距離に合わせて、走行距離の推定値の表示を更新する
    _tripController.addListener(_onTripChanged);
  }

  void _onTripChanged() => setState(() {});

  /// 新規作成時は、前回の保存で使った入力のしかたを最初に選んでおく
  Future<void> _loadInputMode() async {
    final mode = await ref.read(fuelInputModeProvider.future);
    if (mounted) setState(() => _mode = mode);
  }

  @override
  void dispose() {
    _mileageController.dispose();
    _tripController.dispose();
    _litersController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _loadRecord() async {
    setState(() => _loading = true);
    final record = await ref.read(fuelRecordProvider(widget.recordId!).future);
    if (!mounted) return;
    if (record != null) _loadEstimateSources(record.bikeId);
    setState(() {
      _loading = false;
      if (record == null) return;
      _original = record;
      _bikeId = record.bikeId;
      _date = record.date;
      final minuteOfDay = record.minuteOfDay;
      _time = minuteOfDay == null
          ? null
          : TimeOfDay(hour: minuteOfDay ~/ 60, minute: minuteOfDay % 60);
      _isFullTank = record.isFullTank;
      // 記録を入力したときの入力のしかたで開く
      _mode = record.isMileageEstimated
          ? FuelInputMode.tripDistance
          : FuelInputMode.mileage;
      _mileageController.text = formatDistanceKmInput(record.mileage);
      final trip = record.tripDistance;
      _tripController.text = trip == null ? '' : formatDistanceKmInput(trip);
      _litersController.text = formatLiters(record.liters);
      _costController.text = record.cost?.toString() ?? '';
    });
  }

  /// 新規作成時は、走行距離の初期値としてバイクの現在の走行距離を入れておく
  Future<void> _loadBike(String bikeId) async {
    _loadEstimateSources(bikeId);
    final bike = await ref.read(bikeRepositoryProvider).getBike(bikeId);
    if (!mounted || bike == null) return;
    setState(() =>
        _mileageController.text = formatDistanceKmInput(bike.currentMileage));
  }

  Future<void> _loadEstimateSources(String bikeId) async {
    setState(() {
      _otherRecords = null;
      _bikeMileage = null;
    });
    final bike = await ref.read(bikeRepositoryProvider).getBike(bikeId);
    final records = await ref.read(fuelRepositoryProvider).getRecords(bikeId);
    if (!mounted || bike == null || _bikeId != bikeId) return;
    setState(() {
      _bikeMileage = bike.currentMileage;
      _otherRecords = records.where((r) => r.id != widget.recordId).toList();
    });
  }

  /// 満タンからの距離で入力するときに記録へ入れる走行距離の推定値。
  /// 推定に使う記録の読み込み中と、満タンなのに距離が未入力のあいだは null。
  ///
  /// 推定値を持つ記録の編集では、推定し直さずに元の値を保つ。距離を直したときだけ、
  /// 直した差の分を動かす。編集のたびに今のバイクの走行距離で推定し直すと、
  /// 過去の記録の並び順が変わってしまうため
  double? _estimatedMileage() {
    final trip = _isFullTank ? double.tryParse(_tripController.text) : null;
    if (_isFullTank && trip == null) return null;

    final original = _original;
    if (original != null && original.isMileageEstimated) {
      final originalTrip = original.tripDistance;
      if (trip == null) return original.mileage;
      if (originalTrip != null) {
        return roundToTenthKm(original.mileage + (trip - originalTrip));
      }
      // 満タンでない記録を満タンに直したときは、元の値が距離を含まないので推定し直す
    }
    final others = _otherRecords;
    final bikeMileage = _bikeMileage;
    if (others == null || bikeMileage == null) return null;
    return estimateFuelMileage(
      others: others,
      bikeMileage: bikeMileage,
      date: _date,
      minuteOfDay: _minuteOfDay,
      tripDistance: trip,
    );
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
                    // 編集中にバイクを変えると、両方のバイクの燃費の区間が変わり分かりにくいため固定する
                    onChanged: _isEditing
                        ? null
                        : (value) {
                            setState(() => _bikeId = value);
                            if (value != null) _loadBike(value);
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
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule),
                    title: const Text('時刻'),
                    subtitle: Text(_time == null ? '未入力' : _formatTime(_time!)),
                    onTap: _pickTime,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<FuelInputMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: FuelInputMode.mileage,
                          label: Text('走行距離'),
                        ),
                        ButtonSegment(
                          value: FuelInputMode.tripDistance,
                          label: Text('満タンからの距離'),
                        ),
                      ],
                      selected: {_mode},
                      onSelectionChanged: (selected) =>
                          setState(() => _mode = selected.single),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_mode == FuelInputMode.mileage)
                    TextFormField(
                      key: const ValueKey('mileage'),
                      controller: _mileageController,
                      decoration: const InputDecoration(
                        labelText: '走行距離 *',
                        suffixText: 'km',
                        helperText: 'オドメーターの値。前回の給油との差を燃費の計算に使います',
                        helperMaxLines: 2,
                      ),
                      // オドメーターが 100 m の位まで表示する車両があるため、小数第 1 位まで受け付ける
                      keyboardType: distanceKmKeyboardType,
                      inputFormatters: [distanceKmInputFormatter],
                      validator: (v) => double.tryParse(v ?? '') == null
                          ? '走行距離を入力してください'
                          : null,
                    )
                  else if (_isFullTank)
                    TextFormField(
                      key: const ValueKey('tripDistance'),
                      controller: _tripController,
                      decoration: InputDecoration(
                        labelText: '満タンからの距離 *',
                        suffixText: 'km',
                        helperText: 'トリップメーターの値。前回の満タンで 0 に戻してから走った距離を、'
                            'そのまま燃費の計算に使います$_estimateNote',
                        helperMaxLines: 4,
                      ),
                      // トリップメーターは 100 m の位まで表示するため、小数第 1 位まで受け付ける
                      keyboardType: distanceKmKeyboardType,
                      inputFormatters: [distanceKmInputFormatter],
                      validator: (v) {
                        final trip = double.tryParse(v ?? '');
                        return (trip == null || trip <= 0)
                            ? '満タンからの距離を入力してください'
                            : null;
                      },
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        '満タンにしなかった給油では、距離は入力しません。'
                        'トリップメーターは 0 に戻さず、次に満タンにしたときの値を入力してください$_estimateNote',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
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

  /// 自動で入れる走行距離の説明。推定値がまだ求まらないあいだは空
  String get _estimateNote {
    final estimate = _estimatedMileage();
    if (estimate == null) return '';
    return '。走行距離は約 ${formatDistanceKm(estimate)}km として記録します';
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

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _time = picked);
  }

  int? get _minuteOfDay {
    final time = _time;
    return time == null ? null : time.hour * 60 + time.minute;
  }

  String _formatTime(TimeOfDay time) =>
      '${time.hour}:${time.minute.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final bikeId = _bikeId!;
    final isTripMode = _mode == FuelInputMode.tripDistance;
    final mileage = isTripMode
        ? _estimatedMileage()
        : double.parse(_mileageController.text);
    // 推定に使う記録の読み込みが終わる前に保存を押したとき。読み込みはすぐ終わるので、待たずに何もしない
    if (mileage == null) return;

    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      await ref.read(fuelRepositoryProvider).saveRecord(FuelRecord(
            id: _original?.id ?? '',
            bikeId: bikeId,
            date: _date,
            minuteOfDay: _minuteOfDay,
            mileage: mileage,
            tripDistance: isTripMode && _isFullTank
                ? double.parse(_tripController.text)
                : null,
            isMileageEstimated: isTripMode,
            liters: double.parse(_litersController.text),
            cost: int.tryParse(_costController.text),
            isFullTank: _isFullTank,
            createdAt: _original?.createdAt ?? now,
            updatedAt: now,
          ));
      if (!_isEditing) {
        await ref.read(fuelInputModeProvider.notifier).set(_mode);
      }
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
